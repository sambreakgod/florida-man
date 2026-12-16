shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 daylight = vec3(1.0);
varying vec3 park;

void vertex() {
	park = VERTEX;
	float light = max(dot(NORMAL, normalize(vec3(-0.55, 0.9, 0.42))), 0.0);
	COLOR.rgb *= (vec3(0.74, 0.79, 0.87) + light * vec3(0.33, 0.29, 0.21)) * daylight;
}

void fragment() {
	vec3 paint = COLOR.rgb;
	vec2 pos = park.xz;
	if (park.y < -4.5) {
		// A slow tide around the sandy rim of the park.
		vec2 edge = max(-pos, pos - vec2(780.0, 710.0));
		float beach = max(edge.x, edge.y) + sin(pos.x * 0.08 + pos.y * 0.09) * 3.0;
		float wave = sin(TIME * 1.55 + beach * 0.4);
		paint *= 1.0 + 0.27 * (1.0 - smoothstep(19.0, 59.0, beach));
		if (beach + wave * 1.7 < 23.0) {
			paint = mix(paint, vec3(1.0), 0.58);
		}
	} else if (park.y < -0.08 && park.y > -0.3) {
		// Mown stripes and shaded grass along the kerbs.
		float strip = step(0.5, fract((pos.x + pos.y * 0.42) / 36.0));
		float road = abs(mod(pos.y + 65.0, 170.0) - 85.0);
		paint *= (0.95 + strip * 0.05) * mix(0.74, 1.0, smoothstep(20.0, 26.0, road));
	}
	ALBEDO = paint;
}
