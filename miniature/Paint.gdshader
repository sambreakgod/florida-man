shader_type spatial;
render_mode unshaded, cull_back;

uniform vec3 daylight = vec3(1.0);

void vertex() {
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float sun = dot(n, normalize(vec3(-0.55, 0.9, 0.42)));
	float sky = n.y * 0.5 + 0.5;
	vec3 fill = mix(vec3(0.53, 0.46, 0.58), vec3(0.78, 0.83, 0.93), sky);
	vec3 light = fill + vec3(0.35, 0.31, 0.21) * max(sun, 0.0);
	COLOR.rgb *= light * daylight;
}

void fragment() {
	ALBEDO = COLOR.rgb;
}
