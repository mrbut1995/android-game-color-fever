extends Node
## Công cụ debug. Chỉ hoạt động ở debug build. F3 bật/tắt FPS. Overlay nằm trong debug_manager.tscn.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

var enabled: bool = OS.is_debug_build()

@onready var _overlay: CanvasLayer = %Overlay
@onready var _label: Label = %FpsLabel

func _ready() -> void:
	if not enabled:
		_overlay.queue_free()
		set_process(false)
		set_process_unhandled_input(false)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.TOGGLE_DEBUG):
		_label.visible = not _label.visible

func _process(_delta: float) -> void:
	if _label.visible:
		_label.text = "FPS: %d" % Engine.get_frames_per_second()

func log_msg(message: String) -> void:
	if enabled:
		print("[DEBUG] ", message)
