shader_type canvas_item;
// heroi pixel art: a moldura ja vem na imagem. Clarao, cinza, queima e contorno de realce
uniform vec4 cor : source_color = vec4(1.0);
uniform float flash = 0.0;
uniform float cinza = 0.0;
uniform float queima = 0.0;
uniform float brilho = 0.0;
uniform float escudo = 0.0;   // 0 a 1: o contorno azul sobe de baixo para cima e fica
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
// ---- 3D: cada camada fica em uma profundidade e a carta gira de verdade (ver HeroView.ESTILOS)
uniform bool tri = false;
uniform mat3 giro = mat3(1.0);        // rotacao da carta
uniform float longe = 1000.0;         // distancia da camera, em pontos. HeroView.LONGE
uniform sampler2D t_fundo : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D t_heroi : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D t_moldura : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D t_janela : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 r_fundo = vec4(0.0,0.0,1.0,1.0);
uniform vec4 r_heroi = vec4(0.0,0.0,1.0,1.0);
uniform vec4 cor_base : source_color = vec4(0.0,0.0,0.0,1.0);
uniform float z_fundo = 0.0;          // negativo = para dentro da carta
uniform float z_heroi = 0.0;
uniform float sombra = 0.0;
uniform float reflexo = 0.0;
uniform float grosso = 0.0;           // espessura da carta
uniform float salta = 0.0;            // 1: o heroi passa por cima da moldura, ate a faixa do nome
uniform float espelho = 1.0;          // -1: vira a arte
// ---- animacao do personagem (PoseHeroi): so a camada dele anda. Para a frente do heroi = x positivo
uniform vec2 m_pos = vec2(0.0);
uniform vec2 m_esc = vec2(1.0);
uniform float m_giro = 0.0;
uniform vec2 m_rastro = vec2(0.0);    // de onde ele veio
uniform float m_rastro_f = 0.0;
uniform float m_luz = 0.0;            // silhueta branca
uniform float m_dor = 0.0;            // vermelho
uniform float m_raios = 0.0;          // raios de vitoria no cenario
uniform float m_veloz = 0.0;          // linhas de velocidade no cenario
varying vec3 olho;
varying vec3 raio;
varying vec2 tam;
varying float va;
void vertex(){
	va=COLOR.a;
	tam=1.0/TEXTURE_PIXEL_SIZE;
	if(tri){                          // folga: a ponta que vem para perto cresce
		float folga=1.14+0.26*salta;  // armas largas passam da moldura
		VERTEX*=folga; UV=(UV-0.5)*folga+0.5;
		olho=vec3(0.0,0.0,longe)*giro;      // vetor * matriz = rotacao inversa
		raio=vec3((UV-0.5)*tam,-longe)*giro;
	}
}
// Ponto da camada z que aparece neste pixel. Com a carta reta, e o mesmo ponto em todas.
vec2 plano(vec3 o, vec3 d, float z){ vec2 q=o.xy+d.xy*((z-o.z)/d.z); return q*vec2(espelho,1.0)*longe/(longe-z); }
// Pixel de borda nitida em qualquer angulo e tamanho, sem serrilhado que treme.
vec4 le(sampler2D s, vec2 q, vec4 r){
	vec2 n=vec2(textureSize(s,0)); vec2 p=(q-r.xy)/r.zw*n;
	vec2 dx=dFdx(p); vec2 dy=dFdy(p);
	vec2 m=floor(p+0.5); vec2 w=max(abs(dx)+abs(dy),vec2(0.0001));
	return textureGrad(s,(m+clamp((p-m)/w,-0.5,0.5))/n,dx/n,dy/n);
}
vec4 le_fora(sampler2D s, vec2 q, vec4 r){   // fora da imagem, nada
	vec4 c=le(s,q,r); vec2 u=(q-r.xy)/r.zw;
	return c*step(0.0,u.x)*step(u.x,1.0)*step(0.0,u.y)*step(u.y,1.0);
}
vec4 heroi(vec2 q){
	vec2 pe=vec2(r_heroi.x+r_heroi.z*0.5,150.0);      // gira e estica a partir do quadril
	q-=pe+m_pos; float a=cos(m_giro); float b=sin(m_giro);
	return le_fora(t_heroi,vec2(a*q.x+b*q.y,a*q.y-b*q.x)/m_esc+pe,r_heroi);
}
void fragment(){
	vec2 px=TEXTURE_PIXEL_SIZE*6.0;     // um pixel da moldura (ArteHeroi.PASSO)
	vec2 uv=UV;
	vec4 t;
	if(tri){
		vec4 rc=vec4(-tam*0.5,tam);
		vec2 q=plano(olho,raio,0.0); uv=q/tam+0.5;
		vec2 qf=plano(olho,raio,z_fundo); vec2 qh=plano(olho,raio,z_heroi);
		vec4 mo=le_fora(t_moldura,q,rc); float ja=le_fora(t_janela,q,rc).a;
		vec4 he=heroi(qh);
		he.rgb=mix(he.rgb,vec3(dot(he.rgb,vec3(0.4,0.4,0.2)))*vec3(1.5,0.35,0.30)+he.a*vec3(0.12,0.0,0.0),m_dor*0.7);
		he.rgb=min(he.rgb*(1.0+2.5*m_luz)+vec3(1.0,0.95,0.85)*m_luz*m_luz*he.a,vec3(he.a));   // estoura para o branco sem passar por cinza
		if(m_rastro_f>0.0) for(int k=1;k<=3;k++){       // copias na cor do heroi, por tras dele
			vec4 g=heroi(qh-m_rastro*float(k)/3.0); float f=m_rastro_f*(1.0-float(k)*0.25)*g.a;
			he+=vec4(cor.rgb*1.3*f,f)*(1.0-he.a);
		}
		vec4 fu=le(t_fundo,qf,r_fundo);
		vec3 d=fu.rgb+cor_base.rgb*(1.0-fu.a);
		if(m_raios>0.0){
			vec2 g=floor(qf/6.0)*6.0+vec2(0.0,60.0); float an=atan(g.y,g.x)/6.2832*12.0+floor(TIME*10.0)*0.035;
			d=mix(d,mix(cor.rgb*0.35,vec3(1.0,0.86,0.45),step(0.5,fract(an))),m_raios*0.62*smoothstep(20.0,150.0,length(g)));
		}
		if(m_veloz>0.0){
			vec2 g=floor(qf/6.0); float li=floor(g.y/2.0);
			float corre=fract(h(vec2(li,3.0))+g.x/90.0+TIME*(2.0+2.0*h(vec2(li,7.0))));
			d=mix(d*(1.0-0.45*m_veloz),cor.rgb*0.35+vec3(0.75),m_veloz*step(0.45,h(vec2(li,1.0)))*step(0.55,corre));
		}
		if(sombra>0.0){                      // do heroi no cenario, e da moldura para dentro
			d*=1.0-0.45*sombra*heroi(qf-vec2(16.0*espelho,20.0)).a;
			d*=1.0-0.50*sombra*(1.0-le_fora(t_janela,qf-vec2(14.0*espelho,18.0),rc).a);
		}
		d=he.rgb+d*(1.0-he.a);
		t=vec4(d*ja,ja);
		t=mo+t*(1.0-mo.a);
		if(salta>0.0){ float s=salta*(1.0-smoothstep(117.0,121.0,q.y)); t=he*s+t*(1.0-he.a*s); }
		if(reflexo>0.0){                     // faixa de luz que corre quando a carta inclina
			vec2 k=(floor(uv/px)*px-0.5)*vec2(espelho,1.0);
			float f=k.x*0.8+k.y*0.55-(giro[2].x*4.0+giro[2].y*4.0)-0.8;
			t.rgb*=1.0+reflexo*smoothstep(0.16,0.0,abs(f))*(0.35+0.9*mo.a);   // multiplica: o ouro brilha, o preto nao
		}
		if(t.a>0.0) t.rgb/=t.a;
	} else t=texture(TEXTURE,UV);
	vec3 c=mix(t.rgb,vec3(dot(t.rgb,vec3(0.3,0.6,0.1)))*0.45,cinza);
	c=mix(c,vec3(1.0,0.96,0.9),flash*0.6);
	c+=cor.rgb*brilho*0.10;
	float viz=max(max(texture(TEXTURE,uv+vec2(px.x,0.0)).a,texture(TEXTURE,uv-vec2(px.x,0.0)).a),max(texture(TEXTURE,uv+vec2(0.0,px.y)).a,texture(TEXTURE,uv-vec2(0.0,px.y)).a));
	if(t.a<0.5 && viz>0.5){ c=cor.rgb*1.7; t.a=brilho; }
	if(escudo>0.0){
		vec2 q=floor(uv/px); float alto=1.0-uv.y;
		float sobe=step(alto,escudo*1.05);
		if(texture(TEXTURE,uv).a<0.5){
			float a1=0.0; float a2=0.0;
			for(int y=-2;y<=2;y++) for(int x=-2;x<=2;x++){ float s=texture(TEXTURE,uv+vec2(float(x),float(y))*px).a; int k=abs(x)+abs(y); if(k<=1) a1=max(a1,s); if(k<=3) a2=max(a2,s); }
			float corre=step(0.82,fract((q.x+q.y)/64.0-TIME*0.55));      // brilho que anda pelo contorno
			if(a1>0.5){ c=mix(vec3(0.45,0.85,1.0),vec3(1.0),corre); t.a=sobe; }
			else if(a2>0.5){ c=vec3(0.10,0.38,0.95); t.a=sobe; }
		} else {
			float faixa=fract((q.x+q.y*0.6)/150.0-TIME*0.28);             // reflexo diagonal, como em vidro
			float grade=mod(q.x+q.y,2.0);
			c+=vec3(0.07,0.18,0.30)*sobe*(step(0.90,faixa)*(faixa<0.96?1.0:grade));
			c=mix(c,vec3(0.55,0.9,1.0),0.75*step(abs(alto-escudo*1.05),0.02)*step(escudo,0.99));
		}
	}
	if(tri && grosso>0.0 && t.a<0.99){       // lateral da carta, por tras de tudo
		float l=0.0;
		for(int k=1;k<=4;k++){ float z=-grosso*float(k)*0.25; l=max(l,texture(TEXTURE,plano(olho,raio,z)*(longe-z)/longe/tam+0.5).a); }
		l=step(0.5,l);
		c=mix(cor.rgb*0.16+vec3(0.03,0.02,0.02),c,t.a); t.a=max(t.a,l);
	}
	if(queima>0.0){ float r=h(floor(uv/px)); t.a*=step(queima*1.1,r); c+=cor.rgb*2.5*smoothstep(0.15,0.0,r-queima*1.1); }
	COLOR=vec4(c,t.a*va);   // COLOR.a ja traz a imagem: usar aqui apagaria os contornos
}
