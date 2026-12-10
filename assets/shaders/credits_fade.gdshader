shader_type canvas_item;
// Làm mờ dần hai đầu dải credits đang cuộn: alpha theo toạ độ Y trên canvas (màn 360x780), không phụ thuộc màu nền theme.
uniform float top_y = 236.0;
uniform float bottom_y = 706.0;
uniform float fade_len = 75.0;

varying float world_y;

void vertex() {
	world_y = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}

void fragment() {
	float fade_in = smoothstep(top_y, top_y + fade_len, world_y);
	float fade_out = 1.0 - smoothstep(bottom_y - fade_len, bottom_y, world_y);
	COLOR.a *= fade_in * fade_out;
}
