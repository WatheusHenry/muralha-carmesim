// Fundo animado: manchas orgânicas que se movem devagar (pixeladas).
shader_type canvas_item;

uniform vec4 bg_color : source_color = vec4(0.078, 0.039, 0.090, 1.0);
uniform vec4 blob_color : source_color = vec4(0.430, 0.090, 0.320, 1.0);
uniform vec4 blob_edge : source_color = vec4(0.250, 0.055, 0.200, 1.0);
uniform float scale = 0.014;
uniform float speed = 0.025;
uniform float pixel_size = 2.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			   mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 px = floor(FRAGCOORD.xy / pixel_size) * pixel_size;
	vec2 p = px * scale * vec2(0.8, 1.6) + vec2(TIME * speed, TIME * speed * 0.4);
	float n = fbm(p + fbm(p * 1.7 + TIME * 0.015));
	vec3 col = bg_color.rgb;
	if (n > 0.63) {
		col = blob_color.rgb;
	} else if (n > 0.585) {
		col = blob_edge.rgb;
	}
	COLOR = vec4(col, 1.0);
}
