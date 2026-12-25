shader_type canvas_item;
uniform vec4 cor : source_color = vec4(1.0);
uniform vec2 tam = vec2(400.0, 560.0);
uniform float flash = 0.0;
uniform float cinza = 0.0;
uniform float queima = 0.0;
uniform float brilho = 0.0;
uniform float foil = 1.0;
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void fragment(){
	vec2 p=(UV-0.5)*tam; vec2 q=abs(p)-tam*0.5+34.0;
	float d=length(max(q,0.0))+min(max(q.x,q.y),0.0)-34.0;
	float aa=1.5;
	float m=1.0-smoothstep(-aa,0.0,d);
	vec3 c=texture(TEXTURE,(UV-0.5)*0.97+0.5).rgb;
	c*=1.08*mix(1.0,0.3,smoothstep(0.62,1.0,UV.y));
	float s=fract((UV.x+UV.y*0.5)*0.5-TIME*0.13);
	c+=cor.rgb*smoothstep(0.06,0.0,abs(s-0.5))*0.16*foil;
	float b=smoothstep(-13.0,-11.5,d);
	vec3 bc=mix(vec3(0.95,0.8,0.5),cor.rgb,0.55)*(0.55+0.5*(1.0-UV.y));
	bc*=0.8+0.5*smoothstep(3.0,0.0,abs(d+6.0));
	c=mix(c,bc,b);
	c=mix(c,vec3(0.02),smoothstep(3.0,0.0,abs(d+13.0))*0.8);
	c+=cor.rgb*brilho*(b*1.6+smoothstep(-70.0,0.0,d)*0.55);
	float g=dot(c,vec3(0.3,0.6,0.1));
	c=mix(c,vec3(g)*0.45,cinza);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	c=mix(c,vec3(1.3),flash*0.7);
#else
	c=mix(c,vec3(1.6),flash);
#endif
	float r=n(UV*vec2(9.0,13.0))*0.65+n(UV*34.0)*0.35;
	if(queima>0.0){ float k=queima*1.15; m*=step(k,r+0.02); c+=mix(vec3(3.0,1.1,0.2),cor.rgb*3.0,0.5)*smoothstep(0.10,0.0,r-k); }
	COLOR=vec4(c,m)*vec4(1.0,1.0,1.0,COLOR.a);
}
