shader_type canvas_item;
uniform vec4 cor_a : source_color = vec4(0.7,0.2,0.3,1.0);
uniform vec4 cor_b : source_color = vec4(0.2,0.5,1.0,1.0);
uniform float lado = 0.0;
void fragment(){
	vec2 uv=UV; uv.x+=sin(TIME*0.35+uv.y*5.0)*0.004; uv.y+=cos(TIME*0.28+uv.x*6.0)*0.003;
	vec3 c=texture(TEXTURE,(uv-0.5)*0.95+0.5).rgb*0.62;
	float raio=smoothstep(0.75,1.0,sin((UV.x+UV.y*0.35)*9.0+TIME*0.15)*0.5+0.5);
	c+=vec3(0.5,0.65,0.6)*raio*(1.0-UV.y)*0.05;
	float m=UV.y-0.425; 
	c+=cor_a.rgb*smoothstep(0.42,0.0,UV.y)*mix(0.07,0.16,lado);
	c+=cor_b.rgb*smoothstep(0.5,1.0,UV.y)*mix(0.16,0.07,lado);
	float li=0.0016/(abs(m+sin(UV.x*9.0+TIME*0.8)*0.0025)+0.0016);
	c+=mix(cor_b.rgb,cor_a.rgb,lado)*li*(0.5+0.2*sin(TIME*2.0+UV.x*12.0))*smoothstep(0.0,0.25,UV.x)*smoothstep(1.0,0.75,UV.x);
	c*=1.0-smoothstep(0.78,1.0,UV.y)*0.4;
	COLOR=vec4(c,1.0);
}
