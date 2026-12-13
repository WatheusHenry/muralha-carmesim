// Mesa de feltro com "tinta" girando devagar, em faixas de cor (visual pixel art).
shader_type spatial;
render_mode unshaded;

uniform vec3 deep : source_color = vec3(0.055, 0.145, 0.150);
uniform vec3 mid : source_color = vec3(0.085, 0.230, 0.215);
uniform vec3 light : source_color = vec3(0.120, 0.310, 0.275);
uniform vec3 accent : source_color = vec3(0.420, 0.090, 0.160);
uniform float scale = 7.0;
uniform float speed = 0.06;

void fragment() {
	vec2 uv = (UV - 0.5) * scale;
	float t = TIME * speed;
	float r = length(uv);
	float a = atan(uv.y, uv.x) + t + 1.2 * sin(r * 0.9 - t * 3.0);
	vec2 p = vec2(cos(a), sin(a)) * r;
	float n = sin(p.x * 1.9 + t * 4.0) + sin(p.y * 2.3 - t * 3.0) + 0.7 * sin((p.x + p.y) * 1.1 + t);
	vec3 col = deep;
	if (n > -0.9) col = mid;
	if (n > 0.9) col = light;
	if (n > 2.05) col = accent;
	// escurece as bordas da mesa
	col *= 1.0 - smoothstep(2.5, 5.5, r) * 0.55;
	ALBEDO = col;
}
