extends RefCounted
class_name ActorCommand
## Lớp nền của mọi lệnh. Vòng đời: can_execute -> start -> update (lặp) -> kết thúc/cancel.
## Lệnh "tức thời" (is_instant) chỉ chạy start() rồi xong.
## Lệnh "kéo dài" giữ slot hiện tại của CommandHandler cho tới khi update() trả về != RUNNING.

enum Status { RUNNING, SUCCESS, FAILED, CANCELLED }
enum Priority { LOW = 0, NORMAL = 10, HIGH = 20, CRITICAL = 30 }

## Lệnh priority cao hơn sẽ ngắt lệnh đang chạy.
var priority: int = Priority.NORMAL
## false = chỉ lệnh priority CAO HƠN mới ngắt được (ví dụ choáng, đang cast).
var interruptible: bool = true
## true = nếu bị chặn do bận thì xếp hàng đợi thay vì bị bỏ.
var queueable: bool = false

## Định danh lệnh, dùng cho cooldown và log.
func get_id() -> StringName:
	return &"command"

func is_instant() -> bool:
	return true

## Thời gian hồi sau khi lệnh bắt đầu. 0 = không có cooldown.
func get_cooldown(_actor: Actor) -> float:
	return 0.0

## Điều kiện để lệnh được phép chạy. Handler gọi trước start().
func can_execute(_actor: Actor) -> bool:
	return true

func start(_actor: Actor) -> void:
	pass

func update(_actor: Actor, _delta: float) -> Status:
	return Status.SUCCESS

func cancel(_actor: Actor) -> void:
	pass
