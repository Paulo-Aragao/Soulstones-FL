// Conexao direta entre dois navegadores (WebRTC), sem servidor do jogo.
// O convite e a resposta sao textos que os jogadores trocam por qualquer chat.
// Usado por scripts/canal_web.gd, que le os acontecimentos com tira().
(function () {
	if (window.soulRede) return;
	// Servem so para cada navegador descobrir o proprio endereco na internet. As jogadas nao passam por eles.
	const STUN = [{ urls: ['stun:stun.l.google.com:19302', 'stun:stun.cloudflare.com:3478'] }];
	const CONVITE = 'SSC', RESPOSTA = 'SSR', FIM = 'z';
	let pc = null, dc = null, fila = [], caixa = null, aberto = false, relogios = [], vez = 0;

	const avisa = (e, d) => fila.push({ e: e, d: d || '' });

	// ---------- codigo curto no lugar do SDP inteiro ----------
	function codifica(tipo, extra) {
		const s = pc.localDescription.sdp;
		const pega = (r) => (s.match(r) || [])[1];
		const cand = [];
		for (const m of s.matchAll(/^a=candidate:\S+ 1 udp (\d+) (\S+) (\d+) typ (host|srflx)/gim))
			if (cand.length < 10) cand.push([m[2], +m[3], m[4] === 'host' ? 0 : 1, +m[1]]);
		const dados = [pega(/^a=ice-ufrag:(\S+)/m), pega(/^a=ice-pwd:(\S+)/m), pega(/^a=fingerprint:sha-256 (\S+)/im).replace(/:/g, ''), cand, extra || ''];
		return tipo + btoa(JSON.stringify(dados)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '') + FIM;
	}

	// Tudo aqui veio de outra pessoa: cada campo e conferido antes de entrar na conexao.
	function decodifica(texto, tipo) {
		const t = String(texto).replace(/\s/g, '');
		const m = t.match(new RegExp(tipo + '([A-Za-z0-9_-]{40,4000})' + FIM + '$'));
		if (!m) return null;
		try {
			const d = JSON.parse(atob(m[1].replace(/-/g, '+').replace(/_/g, '/')));
			const ice = /^[A-Za-z0-9+\/]{4,256}$/;
			if (!ice.test(d[0]) || !ice.test(d[1]) || !/^[0-9A-Fa-f]{64}$/.test(d[2]) || !Array.isArray(d[3])) return null;
			const cand = d[3].slice(0, 10).filter((c) => /^([0-9A-Fa-f:.]{3,45}|[0-9a-f-]{8,64}\.local)$/.test(c[0])
				&& Number.isInteger(c[1]) && c[1] > 0 && c[1] < 65536 && Number.isInteger(c[3]) && c[3] > 0);
			return { ufrag: d[0], pwd: d[1], fp: d[2].match(/../g).join(':').toUpperCase(), cand: cand, de: String(d[4]) };
		} catch (e) { return null; }
	}

	// `volta` muda o numero de identificacao: endereco com o mesmo numero o navegador ignora.
	const linhas = (d, volta) => d.cand.map((c, i) => 'candidate:' + ((volta || 0) * 10 + i + 1) + ' 1 udp ' + Math.max(1, c[3] - (volta || 0)) + ' ' + c[0] + ' ' + c[1]
		+ ' typ ' + (c[2] ? 'srflx raddr 0.0.0.0 rport 0' : 'host'));

	function sdp(d, papel) {
		return ['v=0', 'o=- 1 1 IN IP4 127.0.0.1', 's=-', 't=0 0', 'a=group:BUNDLE 0',
			'm=application 9 UDP/DTLS/SCTP webrtc-datachannel', 'c=IN IP4 0.0.0.0', 'a=ice-ufrag:' + d.ufrag, 'a=ice-pwd:' + d.pwd,
			'a=ice-options:trickle', 'a=fingerprint:sha-256 ' + d.fp, 'a=setup:' + papel, 'a=mid:0', 'a=sctp-port:5000',
			'a=max-message-size:65536', ''].join('\r\n');
	}

	// ---------- conexao ----------
	function nova() {
		solta();
		const eu = ++vez;
		pc = new RTCPeerConnection({ iceServers: STUN });
		dc = pc.createDataChannel('jogo', { negotiated: true, id: 0 });
		dc.onopen = () => { if (eu !== vez) return; aberto = true; para(); fecha_caixa(); avisa('aberto'); };
		dc.onmessage = (m) => { if (eu === vez && typeof m.data === 'string' && m.data.length < 4096) avisa('msg', m.data); };
		dc.onclose = () => { if (eu === vez && aberto) { aberto = false; avisa('caiu', 'saiu'); } };
		pc.onconnectionstatechange = () => {
			if (eu !== vez || !aberto) return;
			const c = pc.connectionState;
			if (c === 'disconnected') avisa('instavel');
			else if (c === 'connected') avisa('voltou');
			else if (c === 'failed') { aberto = false; avisa('caiu', 'conexao'); }
		};
		return eu;
	}

	const para = () => { relogios.forEach(clearInterval); relogios = []; };

	function solta() {
		para();
		vez++; aberto = false;
		const p = pc, d = dc;
		pc = dc = null;
		if (d) try { d.close(); } catch (e) { }
		if (p) setTimeout(() => p.close(), 600);      // tempo para a ultima jogada sair
	}

	const enderecos = (p) => new Promise((ok) => {
		if (p.iceGatheringState === 'complete') return ok();
		p.addEventListener('icegatheringstatechange', () => { if (p.iceGatheringState === 'complete') ok(); });
		setTimeout(ok, 4000);
	});

	async function convida() {
		const eu = nova();
		await pc.setLocalDescription(await pc.createOffer());
		if (eu !== vez) return null;
		await enderecos(pc);
		return eu === vez ? codifica(CONVITE) : null;
	}

	async function responde(texto) {
		const d = decodifica(texto, CONVITE);
		if (!d) throw new Error('convite');
		const eu = nova(), p = pc;
		await p.setRemoteDescription({ type: 'offer', sdp: sdp(d, 'actpass') });
		await p.setLocalDescription(await p.createAnswer());
		await enderecos(p);
		if (eu !== vez) return null;
		// O outro lado so comeca quando colar a resposta, e o navegador desiste em segundos.
		// Repetir os enderecos mantem a tentativa viva ate la.
		let volta = 0;
		const tenta = () => linhas(d, volta++).forEach((c) => p.addIceCandidate({ candidate: c, sdpMid: '0', sdpMLineIndex: 0 }).catch(() => { }));
		tenta();
		relogios.push(setInterval(tenta, 4000));
		return codifica(RESPOSTA, d.ufrag);
	}

	async function conecta(texto) {
		const d = decodifica(texto, RESPOSTA);
		if (!d) throw new Error('resposta');
		if (pc.localDescription.sdp.indexOf('a=ice-ufrag:' + d.de + '\r\n') < 0) throw new Error('outro');
		await pc.setRemoteDescription({ type: 'answer', sdp: sdp(d, 'active') });
		for (const c of linhas(d)) pc.addIceCandidate({ candidate: c, sdpMid: '0', sdpMLineIndex: 0 }).catch(() => { });
	}

	// ---------- janela (HTML, para copiar e colar funcionar tambem no celular) ----------
	const CSS = `
#soul{position:fixed;inset:0;z-index:10;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.78);touch-action:auto;overflow:auto;padding:12px;box-sizing:border-box}
#soul .p{width:min(520px,100%);margin:auto;box-sizing:border-box;padding:22px;background:#0d0f1c;border:4px solid #d9b36b;color:#fff;font:17px/1.4 system-ui,sans-serif;text-align:center}
#soul h2{font:34px/1 SoulTitulo,system-ui,sans-serif;color:#ffe2b0;margin:0 0 14px}
#soul p{margin:14px 0 8px}
#soul button{display:block;width:100%;min-height:52px;margin:10px 0;border:3px solid var(--c);background:color-mix(in srgb,var(--c) 45%,#000);color:#fff;font:26px/1 SoulTitulo,system-ui,sans-serif;cursor:pointer}
#soul button:disabled{opacity:.5;cursor:default}
#soul button:focus-visible,#soul textarea:focus-visible{outline:3px solid #fff}
#soul textarea{display:block;width:100%;height:74px;box-sizing:border-box;background:#05060d;color:#c9cede;border:2px solid #555b78;font:16px monospace;resize:none;word-break:break-all}
#soul .m{min-height:24px;color:#ffd257;margin:8px 0}
#soul .e{color:#ff9a8a}
#soul small{color:#a5abc4}`;

	function el(tag, txt, pai) { const e = document.createElement(tag); if (txt) e.textContent = txt; if (pai) pai.appendChild(e); return e; }

	function fecha_caixa() {
		if (!caixa) return;
		caixa.remove(); caixa = null;
		const c = document.getElementById('canvas');
		if (c) c.focus();
	}

	function tela(titulo) {
		fecha_caixa();
		if (!document.getElementById('soul-css')) { const s = el('style', CSS, document.head); s.id = 'soul-css'; }
		caixa = el('div', '', document.body);
		caixa.id = 'soul';
		const p = el('div', '', caixa);
		p.className = 'p'; p.setAttribute('role', 'dialog'); p.setAttribute('aria-label', titulo);
		el('h2', titulo, p);
		return p;
	}

	function botao(p, txt, cor, f) {
		const b = el('button', txt, p);
		b.style.setProperty('--c', cor);
		b.onclick = () => f(b);
		return b;
	}

	const voltar = (p) => botao(p, 'VOLTAR', '#b9a06a', () => { solta(); fecha_caixa(); avisa('cancelou'); });

	function mensagem(p) { const m = el('div', '', p); m.className = 'm'; m.setAttribute('role', 'status'); return (t, erro) => { m.textContent = t; m.classList.toggle('e', !!erro); }; }

	function campo(p, nome, valor) {
		const t = el('textarea', '', p);
		t.setAttribute('aria-label', nome); t.spellcheck = false; t.autocapitalize = 'off';
		if (valor) { t.value = valor; t.readOnly = true; t.onfocus = () => t.select(); }
		return t;
	}

	function copiar(p, txt, campo_, valor) {
		botao(p, txt, '#ff8a3c', async (b) => {
			let ok = false;
			try { await navigator.clipboard.writeText(valor); ok = true; }
			catch (e) { campo_.focus(); campo_.select(); ok = document.execCommand('copy'); }
			b.textContent = ok ? 'COPIADO!' : 'COPIE O TEXTO ACIMA';
			setTimeout(() => { b.textContent = txt; }, 1800);
		});
		if (navigator.share && navigator.maxTouchPoints > 0)
			botao(p, 'ENVIAR POR UM APP', '#3fe08a', () => navigator.share({ text: valor }).catch(() => { }));
	}

	function inicio() {
		const p = tela('DUELO COM AMIGO');
		el('p', 'Os dois jogos se ligam direto um no outro.', p);
		botao(p, 'CHAMAR UM AMIGO', '#ff8a3c', tela_convite);
		botao(p, 'RECEBI UM CONVITE', '#6fc8ff', () => tela_entrar(''));
		voltar(p);
	}

	async function tela_convite() {
		const p = tela('CHAMAR UM AMIGO');
		const diz = mensagem(p);
		diz('Criando o convite...');
		const v = voltar(p);
		let cod;
		try { cod = await convida(); } catch (e) { diz('Este navegador não conseguiu criar o convite.', true); return; }
		if (!cod || !p.isConnected) return;
		v.remove(); diz('');
		const link = location.href.split('#')[0] + '#' + cod;
		el('p', '1. Mande este link para o seu amigo', p);
		copiar(p, 'COPIAR CONVITE', campo(p, 'Convite', link), link);
		el('p', '2. Ele vai mandar uma resposta. Cole aqui', p);
		const c = campo(p, 'Resposta do amigo');
		const fala = mensagem(p);
		botao(p, 'CONECTAR', '#3fe08a', async (b) => {
			try { await conecta(c.value); }
			catch (e) {
				fala(e.message === 'outro' ? 'Essa resposta é de outro convite. Peça para ele abrir o link mais novo.'
					: 'Essa resposta não está completa. Copie o texto inteiro.', true);
				return;
			}
			b.disabled = true; c.readOnly = true;
			fala('Conectando...');
			relogios.push(setTimeout(() => {
				solta();
				if (!p.isConnected) return;
				fala('Não conectou. O amigo pode ter fechado a página, ou a rede de um dos dois bloqueia a ligação direta. Tentem outra rede.', true);
				b.remove();
				botao(p, 'FAZER OUTRO CONVITE', '#ff8a3c', tela_convite);
			}, 40000));
		});
		el('small', 'Deixe esta página aberta enquanto espera.', p);
		voltar(p);
	}

	function tela_entrar(convite) {
		if (convite) return tela_resposta(convite);
		const p = tela('RECEBI UM CONVITE');
		el('p', 'Cole aqui o convite do seu amigo', p);
		const c = campo(p, 'Convite do amigo');
		const fala = mensagem(p);
		botao(p, 'CONTINUAR', '#3fe08a', () => {
			if (decodifica(c.value, CONVITE)) tela_resposta(c.value);
			else fala('Esse convite não está completo. Copie o link inteiro.', true);
		});
		voltar(p);
	}

	async function tela_resposta(convite) {
		const p = tela('VOCÊ FOI CHAMADO!');
		const diz = mensagem(p);
		diz('Preparando a resposta...');
		const v = voltar(p);
		let cod;
		try { cod = await responde(convite); } catch (e) { diz('Esse convite não serve. Peça um novo ao seu amigo.', true); return; }
		if (!cod || !p.isConnected) return;
		v.remove(); diz('');
		el('p', 'Mande esta resposta para quem chamou você', p);
		copiar(p, 'COPIAR RESPOSTA', campo(p, 'Resposta', cod), cod);
		mensagem(p)('O duelo abre sozinho quando ele colar a resposta.');
		el('small', 'Deixe esta página aberta enquanto espera.', p);
		voltar(p);
	}

	window.addEventListener('pagehide', solta);

	window.soulRede = {
		abrir(convite) { if (convite) tela_entrar(convite); else inicio(); },
		fonte(b64) {
			const f = new FontFace('SoulTitulo', Uint8Array.from(atob(b64), (c) => c.charCodeAt(0)));
			f.load().then(() => document.fonts.add(f)).catch(() => { });
		},
		enviar(t) { if (dc && dc.readyState === 'open') dc.send(t); },
		tira() { if (!fila.length) return ''; const t = JSON.stringify(fila); fila = []; return t; },
		fechar() { solta(); fecha_caixa(); fila = []; },
		_pc: () => pc,
	};
})();
