shader_type canvas_item;
render_mode unshaded;
uniform vec2 plate_size;
void fragment() {
	// The two illustration plates share a white ground. Let paper show through.
	if (all(lessThan(abs(1.0 / TEXTURE_PIXEL_SIZE - plate_size), vec2(0.5)))) {
		vec3 sample_ink = texture(TEXTURE,UV).rgb;
		float paper = min(min(sample_ink.r,sample_ink.g),sample_ink.b);
		COLOR.a *= 1.0 - smoothstep(0.87,0.986,paper);
	}
}
