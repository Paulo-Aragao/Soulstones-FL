// Conexao direta entre dois navegadores (WebRTC), sem servidor do jogo.
// Para se acharem, os dois passam por um ponto de encontro publico usando um codigo de 5 letras.
// Se ele falhar, resta o modo manual: convite e resposta trocados por qualquer chat.
// Usado por scripts/canal_web.gd, que le os acontecimentos com tira().
(function () {
	if (window.soulRede) return;
	// Servem so para cada navegador descobrir o proprio endereco na internet. As jogadas nao passam por eles.
	const STUN = [{ urls: ['stun:stun.l.google.com:19302', 'stun:stun.cloudflare.com:3478'] }];
	const CONVITE = 'SSC', RESPOSTA = 'SSR', FIM = 'z';
	let pc = null, dc = null, fila = [], caixa = null, aberto = false, relogios = [], vez = 0;

	// Servicos MQTT publicos e gratuitos, usados juntos: basta um funcionar. So levam o recado inicial, criptografado.
	const PONTOS = ['wss://broker.emqx.io:8084/mqtt', 'wss://broker.hivemq.com:8884/mqtt', 'wss://test.mosquitto.org:8081/mqtt'];
	const LETRAS = 'ABCDEFGHJKLMNPQRSTUVWXYZ';      // sem I e O, que confundem com 1 e 0
	let ponto = null;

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
		dc.onopen = () => { if (eu !== vez) return; aberto = true; para(); desliga(); fecha_caixa(); avisa('aberto'); };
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

	// ---------- ponto de encontro ----------
	function desliga() { const x = ponto; ponto = null; if (x) x.fechar(); }

	const bytes = (s) => { const b = new TextEncoder().encode(s); return [b.length >> 8, b.length & 255, ...b]; };
	function pacote(tipo, corpo) {
		const t = [];
		let n = corpo.length;
		do { const x = n % 128; n >>= 7; t.push(n ? x | 128 : x); } while (n);
		return new Uint8Array([tipo, ...t, ...corpo]);
	}

	// O codigo vira um endereco de encontro e uma chave. A conta e lenta de proposito, contra quem tente adivinhar.
	async function chaves(codigo) {
		const base = await crypto.subtle.importKey('raw', new TextEncoder().encode(codigo), 'PBKDF2', false, ['deriveBits']);
		const b = new Uint8Array(await crypto.subtle.deriveBits({ name: 'PBKDF2', hash: 'SHA-256', salt: new TextEncoder().encode('sala-v1'), iterations: 300000 }, base, 512));
		return {
			lugar: 'p2p/' + [...b.slice(0, 16)].map((x) => x.toString(16).padStart(2, '0')).join(''),
			chave: await crypto.subtle.importKey('raw', b.slice(32), 'AES-GCM', false, ['encrypt', 'decrypt']),
		};
	}

	// Liga nos pontos de encontro. `ouve` recebe cada texto valido vindo do outro lado.
	async function encontra(codigo, dono, ouve) {
		desliga();
		const eu = { fechado: false, socks: new Set(), prontos: 0, fechar() { this.fechado = true; this.socks.forEach((w) => w.close()); clearInterval(this.ping); } };
		ponto = eu;
		const k = await chaves(codigo);
		if (eu.fechado) return null;
		const meu = k.lugar + (dono ? '/a' : '/b'), dele = k.lugar + (dono ? '/b' : '/a');
		const abre = (url) => {
			if (eu.fechado) return;
			let w, buf = [], pronto = false;
			try { w = new WebSocket(url, 'mqtt'); } catch (e) { return; }
			w.binaryType = 'arraybuffer';
			eu.socks.add(w);
			const id = 'c' + [...crypto.getRandomValues(new Uint8Array(8))].map((x) => x.toString(16)).join('');
			w.onopen = () => w.send(pacote(0x10, [...bytes('MQTT'), 4, 2, 0, 180, ...bytes(id)]));
			w.onclose = () => {
				eu.socks.delete(w);
				if (pronto) eu.prontos--;
				if (!eu.fechado) setTimeout(() => abre(url), 3000);      // o celular derruba ao trocar de aplicativo
			};
			w.onmessage = (m) => {
				if (buf.length > 65536) { w.close(); return; }
				buf.push(...new Uint8Array(m.data));
				for (;;) {
					let n = 0, p = 1, f = 1;
					while (p < buf.length && p < 5) { n += (buf[p] & 127) * f; f *= 128; if (!(buf[p++] & 128)) { f = 0; break; } }
					if (f || buf.length < p + n) return;
					const tipo = buf[0] >> 4, corpo = buf.slice(p, p + n);
					buf = buf.slice(p + n);
					if (tipo === 2) { if (corpo[1]) w.close(); else w.send(pacote(0x82, [0, 1, ...bytes(meu), 0])); }
					else if (tipo === 9) { pronto = true; w.pronto = true; eu.prontos++; if (eu.ao_ligar) eu.ao_ligar(); }
					else if (tipo === 3) le(new Uint8Array(corpo.slice(2 + corpo[0] * 256 + corpo[1])));
				}
			};
		};
		const le = async (d) => {
			if (d.length < 29 || d.length > 6000) return;
			try {
				const t = await crypto.subtle.decrypt({ name: 'AES-GCM', iv: d.slice(0, 12), additionalData: new TextEncoder().encode(meu) }, k.chave, d.slice(12));
				if (!eu.fechado) ouve(new TextDecoder().decode(t));
			} catch (e) { }      // recado de outra pessoa
		};
		eu.envia = async (texto) => {
			const iv = crypto.getRandomValues(new Uint8Array(12));
			const c = new Uint8Array(await crypto.subtle.encrypt({ name: 'AES-GCM', iv: iv, additionalData: new TextEncoder().encode(dele) }, k.chave, new TextEncoder().encode(texto)));
			const p = pacote(0x30, [...bytes(dele), ...iv, ...c]);
			eu.socks.forEach((w) => { if (w.pronto && w.readyState === 1) w.send(p); });
		};
		eu.ping = setInterval(() => eu.socks.forEach((w) => { if (w.pronto && w.readyState === 1) w.send(new Uint8Array([0xC0, 0])); }), 50000);
		PONTOS.forEach(abre);
		return eu;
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
#soul .cod{font:72px/1 SoulTitulo,system-ui,sans-serif;letter-spacing:.14em;margin:12px 0 12px .14em;color:#ffd257;user-select:text}
#soul input{display:block;width:100%;height:92px;box-sizing:border-box;background:#05060d;color:#ffd257;border:3px solid #555b78;font:64px/1 SoulTitulo,system-ui,sans-serif;letter-spacing:.14em;text-align:center;text-transform:uppercase}
#soul input:focus-visible{outline:3px solid #fff}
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

	const voltar = (p) => botao(p, 'VOLTAR', '#b9a06a', () => { desliga(); solta(); fecha_caixa(); avisa('cancelou'); });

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
			catch (e) {
				const t = campo_ || campo(p, 'Link', valor);
				t.focus(); t.select(); ok = document.execCommand('copy');
				if (!campo_ && ok) t.remove(); else campo_ = t;
			}
			b.textContent = ok ? 'COPIADO!' : 'COPIE O TEXTO';
			setTimeout(() => { b.textContent = txt; }, 1800);
		});
		if (navigator.share && navigator.maxTouchPoints > 0)
			botao(p, 'ENVIAR POR UM APP', '#3fe08a', () => navigator.share({ text: valor }).catch(() => { }));
	}

	function inicio() {
		const p = tela('DUELO COM AMIGO');
		botao(p, 'CRIAR SALA', '#ff8a3c', tela_sala);
		botao(p, 'ENTRAR COM CÓDIGO', '#6fc8ff', () => tela_codigo(''));
		voltar(p);
	}

	// So aparece quando o codigo nao funcionou.
	function manual() {
		desliga(); solta();
		const p = tela('LIGAR SEM CÓDIGO');
		el('p', 'Um manda o convite, o outro devolve a resposta.', p);
		botao(p, 'FAZER CONVITE', '#ff8a3c', tela_convite);
		botao(p, 'RECEBI UM CONVITE', '#6fc8ff', () => tela_entrar(''));
		voltar(p);
	}

	const SEM_PONTO = 'O serviço que junta os dois não respondeu. Confira a internet ou ligue sem código.';
	const SEM_REDE = 'Vocês se acharam, mas a rede de um dos dois bloqueia a ligação direta. Tentem outra rede.';

	async function tela_sala() {
		const p = tela('SUA SALA');
		const cod = [...crypto.getRandomValues(new Uint32Array(5))].map((x) => LETRAS[x % LETRAS.length]).join('');
		el('p', 'Passe este código para o seu amigo', p);
		const mostra = el('div', cod, p);
		mostra.className = 'cod';
		const link = location.href.split('#')[0] + '#SALA' + cod;
		copiar(p, 'COPIAR LINK DA SALA', null, link);
		const fala = mensagem(p);
		fala('Abrindo a sala...');
		el('small', 'Deixe esta página aberta enquanto espera.', p);
		voltar(p);
		const falha = (t) => { desliga(); solta(); fala(t, true); mostra.remove(); botao(p, 'CRIAR OUTRA SALA', '#ff8a3c', tela_sala); botao(p, 'LIGAR SEM CÓDIGO', '#6fc8ff', manual); };
		let convite = '', usado = false;
		try {
			const c = await convida();
			if (!c || !p.isConnected) return;
			const x = await encontra(cod, true, async (t) => {
				if (t === 'oi') { if (!usado) x.envia(convite); return; }
				if (usado) return;                 // so entra um
				usado = true;
				try { await conecta(t); } catch (e) { usado = false; return; }
				fala('Seu amigo chegou. Conectando...');
				relogios.push(setTimeout(() => { if (p.isConnected) falha(SEM_REDE); }, 40000));
			});
			if (!x || !p.isConnected) return;
			convite = c;
			x.ao_ligar = () => { if (!usado) fala('Esperando seu amigo entrar...'); };
			relogios.push(setTimeout(() => { if (p.isConnected && x.prontos === 0) falha(SEM_PONTO); }, 15000));
		} catch (e) { if (p.isConnected) falha('Este navegador não conseguiu abrir a sala.'); }
	}

	function tela_codigo(veio) {
		const p = tela('ENTRAR NA SALA');
		el('p', 'Digite o código do seu amigo', p);
		const c = el('input', '', p);
		c.maxLength = 5; c.setAttribute('aria-label', 'Código da sala'); c.autocomplete = 'off'; c.spellcheck = false;
		c.setAttribute('autocapitalize', 'characters');
		const fala = mensagem(p);
		let b = null, extra = null;
		const limpa = () => { c.value = c.value.toUpperCase().replace(/[^A-Z]/g, '').slice(0, 5); };
		const falha = (t, rede) => {
			desliga(); solta(); fala(t, true); b.disabled = false; c.readOnly = false;
			if (rede && !extra) { extra = botao(p, 'LIGAR SEM CÓDIGO', '#6fc8ff', manual); }
		};
		const entra = async () => {
			limpa();
			if (b.disabled) return;
			if (c.value.length !== 5) { fala('O código tem 5 letras.', true); return; }
			b.disabled = true; c.readOnly = true;
			fala('Procurando a sala...');
			let achou = false;
			try {
				const x = await encontra(c.value, false, async (t) => {
					if (achou || !decodifica(t, CONVITE)) return;
					achou = true;
					fala('Sala encontrada. Conectando...');
					try {
						const r = await responde(t);
						if (!r || !p.isConnected) return;
						x.envia(r);
						relogios.push(setInterval(() => x.envia(r), 2000));
						relogios.push(setTimeout(() => { if (p.isConnected) falha(SEM_REDE, true); }, 40000));
					} catch (e) { if (p.isConnected) falha('Não deu para entrar nesta sala. Peça um código novo.'); }
				});
				if (!x || !p.isConnected) return;
				x.ao_ligar = () => { if (!achou) x.envia('oi'); };
				if (x.prontos) x.ao_ligar();
				relogios.push(setInterval(() => { if (!achou) x.envia('oi'); }, 1500));
				relogios.push(setTimeout(() => {
					if (!p.isConnected || achou) return;
					if (x.prontos === 0) falha(SEM_PONTO, true);
					else falha('Ninguém está esperando nesta sala. Confira as letras e se seu amigo está com o jogo aberto.');
				}, 15000));
			} catch (e) { if (p.isConnected) falha('Este navegador não conseguiu entrar.', true); }
		};
		c.oninput = () => { limpa(); if (c.value.length === 5) entra(); };
		c.onkeydown = (e) => { if (e.key === 'Enter') entra(); };
		b = botao(p, 'ENTRAR', '#3fe08a', entra);
		voltar(p);
		if (veio) { c.value = veio; entra(); } else c.focus();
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

	window.addEventListener('pagehide', () => { desliga(); solta(); });

	window.soulRede = {
		abrir(convite) {
			const m = String(convite || '').match(/^SALA([A-Z]{5})$/i);
			if (m) tela_codigo(m[1].toUpperCase()); else if (convite) tela_entrar(convite); else inicio();
		},
		fonte(b64) {
			const f = new FontFace('SoulTitulo', Uint8Array.from(atob(b64), (c) => c.charCodeAt(0)));
			f.load().then(() => document.fonts.add(f)).catch(() => { });
		},
		enviar(t) { if (dc && dc.readyState === 'open') dc.send(t); },
		tira() { if (!fila.length) return ''; const t = JSON.stringify(fila); fila = []; return t; },
		fechar() { desliga(); solta(); fecha_caixa(); fila = []; },
		_pc: () => pc,
	};
})();
