shader_type canvas_item;
// heroi pixel art: a moldura ja vem na imagem. Clarao, cinza, queima e contorno de realce
uniform vec4 cor : source_color = vec4(1.0);
uniform float flash = 0.0;
uniform float cinza = 0.0;
uniform float queima = 0.0;
uniform float brilho = 0.0;
uniform float escudo = 0.0;   // 0 a 1: o contorno azul sobe de baixo para cima e fica
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
varying float va;
void vertex(){ va=COLOR.a; }
void fragment(){
	vec2 px=TEXTURE_PIXEL_SIZE*6.0;     // um pixel da moldura (ArteHeroi.PASSO)
	vec4 t=texture(TEXTURE,UV);
	vec3 c=mix(t.rgb,vec3(dot(t.rgb,vec3(0.3,0.6,0.1)))*0.45,cinza);
	c=mix(c,vec3(1.0,0.96,0.9),flash*0.6);
	c+=cor.rgb*brilho*0.10;
	float viz=max(max(texture(TEXTURE,UV+vec2(px.x,0.0)).a,texture(TEXTURE,UV-vec2(px.x,0.0)).a),max(texture(TEXTURE,UV+vec2(0.0,px.y)).a,texture(TEXTURE,UV-vec2(0.0,px.y)).a));
	if(t.a<0.5 && viz>0.5){ c=cor.rgb*1.7; t.a=brilho; }
	if(escudo>0.0){
		vec2 q=floor(UV/px); float alto=1.0-UV.y;
		float sobe=step(alto,escudo*1.05);
		if(texture(TEXTURE,UV).a<0.5){
			float a1=0.0; float a2=0.0;
			for(int y=-2;y<=2;y++) for(int x=-2;x<=2;x++){ float s=texture(TEXTURE,UV+vec2(float(x),float(y))*px).a; int k=abs(x)+abs(y); if(k<=1) a1=max(a1,s); if(k<=3) a2=max(a2,s); }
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
	if(queima>0.0){ float r=h(floor(UV/px)); t.a*=step(queima*1.1,r); c+=cor.rgb*2.5*smoothstep(0.15,0.0,r-queima*1.1); }
	COLOR=vec4(c,t.a*va);   // COLOR.a ja traz a imagem: usar aqui apagaria os contornos
}
