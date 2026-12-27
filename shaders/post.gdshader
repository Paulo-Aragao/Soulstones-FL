shader_type canvas_item;
uniform sampler2D tela : hint_screen_texture, filter_linear;
uniform float aberra = 0.0;
uniform float perigo = 0.0;
uniform float escuro = 0.0;
uniform vec2 onda_c = vec2(0.5);
uniform float onda = 1.0;
uniform float prop = 0.5625;   // largura / altura da tela
void fragment(){
	vec2 uv=SCREEN_UV; vec2 a=vec2(prop,1.0);
	vec2 d=(uv-onda_c)*a; float l=length(d);
	float w=smoothstep(0.07,0.0,abs(l-onda*0.9))*(1.0-onda);
	uv-=normalize(d+0.0001)/a*w*0.03;
	vec2 o=(uv-0.5)*aberra*0.035;
	vec3 c=vec3(texture(tela,uv+o).r,texture(tela,uv).g,texture(tela,uv-o).b);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// a versao web mistura as cores de outro jeito e sai lavada: devolve contraste e saturacao
	c=pow(max(c,vec3(0.0)),vec3(1.45));
	c=max(mix(vec3(dot(c,vec3(0.3,0.6,0.1))),c,1.12),vec3(0.0));
#endif
	float v=length((SCREEN_UV-0.5)*vec2(1.0,0.92));
	c*=1.0-smoothstep(0.35,0.85,v)*0.38;
	c+=vec3(0.75,0.02,0.05)*perigo*smoothstep(0.3,0.75,v)*(0.65+0.35*sin(TIME*4.5));
	c*=1.0-escuro;
	COLOR=vec4(c,1.0);
}
