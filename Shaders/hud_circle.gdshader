shader_type canvas_item;

void fragment() {
	// CanvasItem already includes the sampled texture in fragment COLOR.
	vec4 tex = COLOR;
	float edge = length(UV - vec2(0.5));
	tex.a *= 1.0 - smoothstep(0.488, 0.5, edge);
	COLOR = tex;
}
