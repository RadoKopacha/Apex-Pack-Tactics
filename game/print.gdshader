shader_type canvas_item;
render_mode unshaded;
uniform vec2 plate_size;
void fragment() {
	// The specimen and egg illustrations share a white ground. Let paper show through.
	vec2 pixels = 1.0 / TEXTURE_PIXEL_SIZE;
	if (distance(pixels,plate_size)<0.5 || distance(pixels,vec2(1122.0,1402.0))<0.5) {
		vec3 sample_ink = texture(TEXTURE,UV).rgb;
		float paper = min(min(sample_ink.r,sample_ink.g),sample_ink.b);
		COLOR.a *= 1.0 - smoothstep(0.87,0.986,paper);
	}
}
