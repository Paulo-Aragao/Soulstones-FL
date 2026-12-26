shader_type canvas_item;
render_mode blend_add;
// efeitos do visual pixel art numa grade de n quadradinhos: 0 explosao, 1 corte. t vai de 0 a 1
uniform int tipo = 0;
uniform float t = 0.0;
uniform float n = 64.0;
uniform float ang = 0.0;
uniform float sem = 0.0;
uniform vec4 cor : source_color = vec4(1.0);
float grao(vec2 c){ vec2 a=mod(c,2.0); vec2 b=mod(floor(c/2.0),2.0); return (4.0*mod(a.x*2.0+a.y*3.0,4.0)+mod(b.x*2.0+b.y*3.0,4.0)+0.5)/16.0; }
void fragment(){
	vec2 c=floor(UV*n);
	vec2 p=(c+0.5)/n*2.0-1.0;
	float g=grao(c); float a=0.0; vec3 k=cor.rgb;
	if(tipo==0){
		float r=length(p); float an=atan(p.y,p.x+0.0001);
		float abre=1.0-pow(1.0-t,3.0);
		float fora=mix(0.18,1.0,abre)*(0.66+0.22*pow(abs(cos(an*4.0+sem)),4.0)+0.12*sin(an*7.0+sem*3.0));
		float oco=fora*smoothstep(0.12,0.9,t);
		if(r<fora && r>=oco){
			float f=(r-oco)/max(fora-oco,0.001);
			k=f<0.3?mix(cor.rgb,vec3(1.0),0.55):(f<0.68?cor.rgb:cor.rgb*0.5);
			a=step(g,1.55-t*1.55)*(f<0.68?0.45:0.7);
		}
	} else {
		float s=sin(ang); float o=cos(ang); vec2 q=vec2(p.x*o+p.y*s,-p.x*s+p.y*o);
		q.y+=0.10*(1.0-q.x*q.x);
		float corre=min(t*4.0,1.0); float some=clamp((t-0.25)/0.75,0.0,1.0);
		float larg=(1.0-q.x*q.x)*0.115*(1.0-some);
		if(abs(q.x)<1.0 && q.x<corre*2.0-1.0 && abs(q.y)<larg){
			k=abs(q.y)<larg*0.5?vec3(1.7):cor.rgb*1.5+0.15; a=1.0;
		}
	}
	COLOR=vec4(k,a);
}
