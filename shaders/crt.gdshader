// Filtro CRT: curvatura, aberração cromática, scanlines e vinheta.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float curvature = 0.03;
uniform float aberration = 0.0009;
uniform float scan_strength = 0.06;
uniform float vignette = 0.45;
uniform float flicker = 0.012;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 cc = uv - 0.5;
	float d = dot(cc, cc);
	vec2 cuv = uv + cc * d * curvature;
	if (cuv.x < 0.0 || cuv.x > 1.0 || cuv.y < 0.0 || cuv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		vec3 col;
		col.r = texture(screen_tex, cuv + vec2(aberration, 0.0)).r;
		col.g = texture(screen_tex, cuv).g;
		col.b = texture(screen_tex, cuv - vec2(aberration, 0.0)).b;
		float line = mod(floor(FRAGCOORD.y), 2.0);
		col *= 1.0 - scan_strength * line;
		col *= 1.0 - vignette * d;
		col *= 1.0 - flicker * (0.5 + 0.5 * sin(TIME * 50.0));
		COLOR = vec4(col, 1.0);
	}
}
