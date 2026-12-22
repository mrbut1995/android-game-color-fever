shader_type canvas_item;
// Đung đưa phần trên của block: đáy đứng yên, đỉnh lệch ngang `lean` * `span` px (cắt xiên tuyến tính theo UV.y).
uniform float lean = 0.0;
uniform float span = 44.0;
// Xám hoá màu (0 = nguyên màu, 1 = xám hẳn): board "đứng hình" khi hết giờ.
uniform float gray = 0.0;

void vertex() {
	VERTEX.x += (1.0 - UV.y) * lean * span;
}

void fragment() {
	float luma = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(COLOR.rgb, vec3(luma * 0.95), gray);
}
