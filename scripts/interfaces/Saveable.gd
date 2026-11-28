extends RefCounted
class_name Saveable
## Hợp đồng (duck-typing): object cần lưu thì có to_dict() và from_dict().

static func is_saveable(obj: Object) -> bool:
	return obj != null and obj.has_method(&"to_dict") and obj.has_method(&"from_dict")
