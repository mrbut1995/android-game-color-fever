shader_type canvas_item;
// Đèn pha đếm ngược (mockup CC): màn phủ màu veil_color, khoét một lỗ tròn trong suốt. Tọa độ tính bằng px của node.

uniform vec2 center_px = vec2(180.0, 380.0);
uniform float radius_px : hint_range(0.0, 2000.0) = 118.0;
uniform vec2 size_px = vec2(360.0, 780.0);
uniform float edge_px = 6.0;
uniform vec4 veil_color : source_color = vec4(1.0, 0.8863, 0.9333, 0.88);

void fragment() {
	float d = distance(UV * size_px, center_px);
	COLOR = vec4(veil_color.rgb, veil_color.a * smoothstep(radius_px - edge_px, radius_px, d));
}
