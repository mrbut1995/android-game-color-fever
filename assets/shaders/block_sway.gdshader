shader_type canvas_item;
// Đung đưa phần trên của block: đáy đứng yên, đỉnh lệch ngang `lean` * `span` px (cắt xiên tuyến tính theo UV.y).
uniform float lean = 0.0;
uniform float span = 44.0;

void vertex() {
	VERTEX.x += (1.0 - UV.y) * lean * span;
}
