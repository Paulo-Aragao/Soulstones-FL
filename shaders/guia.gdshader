shader_type canvas_item;

// Escurece a tela e deixa "buracos" claros nos pontos que a aula destaca.
// Os buracos vem em pixels da tela base (uniform tam), no formato x, y, largura, altura.
uniform vec4 buracos[4];
uniform vec2 tam = vec2(1080.0, 1920.0);
uniform int quantos = 0;
uniform float escuro : hint_range(0.0, 1.0) = 0.74;
uniform vec4 cor_anel : source_color = vec4(1.0, 0.82, 0.42, 1.0);

float caixa(vec2 p, vec4 r, float raio) {
	vec2 centro = r.xy + r.zw * 0.5;
	vec2 meia = r.zw * 0.5 - vec2(raio);
	vec2 q = abs(p - centro) - meia;
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - raio;
}

void fragment() {
	vec2 p = UV * tam;
	float d = 100000.0;
	for (int i = 0; i < 4; i++) {
		if (i < quantos) {
			d = min(d, caixa(p, buracos[i], 34.0));
		}
	}
	// fora do buraco: 1; dentro: 0, com borda suave
	float fora = smoothstep(-2.0, 10.0, d);
	float sombra = fora * escuro;
	// anel dourado que pulsa em volta de cada buraco
	float anel = exp(-pow((abs(d) - 3.0) / 6.0, 2.0)) * (0.7 + 0.3 * sin(TIME * 5.0));
	float a = clamp(sombra + anel * cor_anel.a, 0.0, 1.0);
	vec3 cor = (vec3(0.02, 0.02, 0.06) * sombra + cor_anel.rgb * anel * cor_anel.a) / max(a, 0.0001);
	COLOR = vec4(cor, a);
}
