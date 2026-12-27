shader_type canvas_item;
uniform vec4 cor_a : source_color = vec4(0.7,0.2,0.3,1.0);
uniform vec4 cor_b : source_color = vec4(0.2,0.5,1.0,1.0);
uniform float lado = 0.0;
uniform bool deitada = false;   // deitada: rival a direita, jogador a esquerda
void fragment(){
	vec3 c=texture(TEXTURE,(UV-0.5)*0.95+0.5).rgb*0.62;
	vec2 g=deitada?vec2(320.0,180.0):vec2(180.0,320.0);
	vec2 U=(floor(UV*g)+0.5)/g;   // luzes em quadradinhos
	float raio=smoothstep(0.75,1.0,sin((U.x+U.y*0.35)*9.0+TIME*0.15)*0.5+0.5);
	c+=vec3(0.5,0.65,0.6)*raio*(1.0-U.y)*0.05;
	vec2 P=deitada?vec2(U.y,1.0-U.x):U;   // P.y: 0 no rival, 1 no jogador
	float m=P.y-(deitada?0.5:0.425);
	c+=cor_a.rgb*smoothstep(0.42,0.0,P.y)*mix(0.07,0.16,lado);
	c+=cor_b.rgb*smoothstep(0.5,1.0,P.y)*mix(0.16,0.07,lado);
	float li=0.0016/(abs(m+sin(P.x*9.0+TIME*0.8)*0.0025)+0.0016);
	c+=mix(cor_b.rgb,cor_a.rgb,lado)*li*(0.5+0.2*sin(TIME*2.0+P.x*12.0))*smoothstep(0.0,0.25,P.x)*smoothstep(1.0,0.75,P.x);
	c*=1.0-smoothstep(0.78,1.0,U.y)*0.4;
	COLOR=vec4(c,1.0);
}
