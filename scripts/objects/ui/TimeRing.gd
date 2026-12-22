extends Control
class_name TimeRing
## View: vòng đếm ngược (mockup T1): vòng nền + cung còn lại, bắt đầu từ đỉnh và cạn dần theo chiều kim đồng hồ.
##
## Scene contract
## Exports:  track_color, ring_color, urgent_ring_color, line_width, inset, arc_points
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

## Điểm giữa theo tỉ lệ kích thước.
const HALF: float = 0.5

@export var track_color: Color = Color(0.929, 0.902, 0.98, 1.0)
@export var ring_color: Color = Color(0.486, 0.361, 0.878, 1.0)
@export var urgent_ring_color: Color = Color(0.898, 0.337, 0.416, 1.0)
## Độ dày nét vòng (px).
@export var line_width: float = 7.0
## Khoảng lùi vào trong từ mép (px).
@export var inset: float = 3.0
@export_range(8, 128) var arc_points: int = 48

## Phần thời gian còn lại, 0..1.
var ratio: float = 1.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()
var urgent: bool = false:
	set(value):
		urgent = value
		queue_redraw()

# EXCEPTION(R5): vòng đếm ngược là hình học thuần, vẽ bằng draw_arc để cạn mượt theo tỉ lệ (không có art tương đương)
func _draw() -> void:
	var center: Vector2 = size * HALF
	var radius: float = minf(size.x, size.y) * HALF - line_width * HALF - inset
	draw_arc(center, radius, 0.0, TAU, arc_points, track_color, line_width, true)
	if ratio <= 0.0:
		return
	var color: Color = urgent_ring_color if urgent else ring_color
	var start: float = -PI * HALF
	var finish: float = start + TAU * ratio
	draw_arc(center, radius, start, finish, arc_points, color, line_width, true)
	draw_circle(center + Vector2.from_angle(start) * radius, line_width * HALF, color)
	draw_circle(center + Vector2.from_angle(finish) * radius, line_width * HALF, color)
