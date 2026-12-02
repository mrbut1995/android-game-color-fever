extends Node
## Ghi log ra file văn bản để gửi lại khi gặp lỗi. Mỗi lần chạy một file: user://logs/colorfever_<ngày>_<giờ>.log
## (Windows: %APPDATA%\Godot\app_userdata\Color Fever\logs\). Mỗi dòng ghi xong là flush ngay nên crash vẫn còn log.
## F9 trong game: ghi ảnh chụp trạng thái (mọi Slot/ô) vào log. Output của Godot (push_warning/lỗi) cũng được Godot tự lưu vào godot.log cùng thư mục.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

const LOG_DIR: String = "user://logs"
const FILE_PREFIX: String = "colorfever_"
const FILE_SUFFIX: String = ".log"
## Số file log giữ lại (cũ hơn bị xoá).
const KEEP_FILES: int = 15
const MSEC_PER_SEC: float = 1000.0
const DUMP_KEY: Key = KEY_F9

var _file: FileAccess
var _path: String = ""
var _dumps: Array[Callable] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(LOG_DIR)
	_prune_old_files()
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	_path = "%s/%s%s%s" % [LOG_DIR, FILE_PREFIX, stamp, FILE_SUFFIX]
	_file = FileAccess.open(_path, FileAccess.WRITE)
	if _file == null:
		push_warning("GameLog: không mở được %s (lỗi %d)" % [_path, FileAccess.get_open_error()])
		return
	info("log", "bắt đầu | file=%s" % get_log_path())
	info("log", "godot=%s os=%s debug=%s viewport=%s" % [Engine.get_version_info().get("string", "?"), OS.get_name(), str(OS.is_debug_build()), str(get_viewport().get_visible_rect().size)])
	info("log", "gpu=%s" % RenderingServer.get_video_adapter_name())

## Đường dẫn thật trên máy (để in ra / copy).
func get_log_path() -> String:
	return ProjectSettings.globalize_path(_path)

func info(tag: String, message: String) -> void:
	_write("INFO", tag, message)

func warn(tag: String, message: String) -> void:
	_write("WARN", tag, message)

## Đăng ký hàm chụp trạng thái (gọi khi bấm F9 hoặc dump()); hàm ghi vào log qua info().
func register_dump(dump_callable: Callable) -> void:
	if not _dumps.has(dump_callable):
		_dumps.append(dump_callable)

func unregister_dump(dump_callable: Callable) -> void:
	_dumps.erase(dump_callable)

## Ghi ảnh chụp trạng thái của mọi nơi đã đăng ký.
func dump(reason: String) -> void:
	info("dump", "===== %s =====" % reason)
	for entry in _dumps.duplicate():
		if entry.is_valid():
			entry.call()
	info("dump", "===== hết =====")

func _unhandled_key_input(event: InputEvent) -> void:
	var key_event: InputEventKey = event as InputEventKey
	if key_event != null and key_event.pressed and not key_event.echo and key_event.keycode == DUMP_KEY:
		dump("F9")

func _write(level: String, tag: String, message: String) -> void:
	var seconds: float = float(Time.get_ticks_msec()) / MSEC_PER_SEC
	var line: String = "%9.3f f%-6d %-4s [%s] %s" % [seconds, Engine.get_process_frames(), level, tag, message]
	if _file != null:
		_file.store_line(line)
		_file.flush()
	if OS.is_debug_build():
		print(line)

func _prune_old_files() -> void:
	var names: PackedStringArray = []
	for file_name in DirAccess.get_files_at(LOG_DIR):
		if file_name.begins_with(FILE_PREFIX) and file_name.ends_with(FILE_SUFFIX):
			names.append(file_name)
	names.sort()
	var excess: int = names.size() - (KEEP_FILES - 1)
	for i in range(maxi(excess, 0)):
		DirAccess.remove_absolute("%s/%s" % [LOG_DIR, names[i]])

func _exit_tree() -> void:
	if _file != null:
		info("log", "kết thúc")
		_file.close()
		_file = null
