extends Control
class_name CountdownRing
## Vòng đếm ngược: vòng nền mờ + cung màu còn lại. `progress` 1 = đầy, 0 = hết; cung bắt đầu ở 12 giờ và rút dần theo chiều kim đồng hồ.
##
## Scene contract
## Exports:  ring_color, track_color, line_width
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

const SEGMENTS: int = 64
const HALF: float = 0.5
const START_ANGLE: float = -PI / 2.0

@export var ring_color: Color = Color(1.0, 0.8235, 0.2471, 1.0)
@export var track_color: Color = Color(0.949, 0.851, 0.902, 1.0)
@export var line_width: float = 6.0

var progress: float = 1.0:
	set = set_progress

func set_progress(value: float) -> void:
	progress = clampf(value, 0.0, 1.0)
	queue_redraw()

# EXCEPTION(R5): vòng đếm ngược là dữ liệu động (cung thay đổi từng khung), không phải ảnh placeholder.
func _draw() -> void:
	var centre: Vector2 = size * HALF
	var radius: float = minf(size.x, size.y) * HALF - line_width * HALF
	draw_arc(centre, radius, 0.0, TAU, SEGMENTS, track_color, line_width, true)
	if progress > 0.0:
		draw_arc(centre, radius, START_ANGLE, START_ANGLE + TAU * progress, SEGMENTS, ring_color, line_width, true)
