shader_type canvas_item;
// Mở/thu vòng tròn từ một điểm (mockup SB: popup Pause mở ra từ nút Pause). Tọa độ tính bằng px của node.

uniform vec2 center_px = vec2(42.0, 44.0);
uniform float radius_px : hint_range(0.0, 2000.0) = 2000.0;
uniform vec2 size_px = vec2(360.0, 780.0);
uniform float edge_px = 1.5;

void fragment() {
	float d = distance(UV * size_px, center_px);
	COLOR.a *= 1.0 - smoothstep(radius_px - edge_px, radius_px, d);
}
