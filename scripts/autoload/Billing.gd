extends Node
## Mua trong app: gói Remove Ads (một lần). Chưa gắn plugin Google Play Billing:
## bản debug giả lập mua thành công để thử luồng, bản release báo "store chưa sẵn sàng" cho tới khi gắn plugin.

signal purchase_succeeded
signal purchase_failed(reason: StringName)
signal restore_finished(found: bool)

const PRICE_TEXT: String = "$2.99"
const REASON_UNAVAILABLE: StringName = &"unavailable"

func is_ads_removed() -> bool:
	return SaveManager.profile.ads_removed

func request_remove_ads() -> void:
	if is_ads_removed():
		purchase_succeeded.emit()
		return
	if not OS.is_debug_build():
		purchase_failed.emit(REASON_UNAVAILABLE)
		return
	SaveManager.profile.ads_removed = true
	SaveManager.save_profile()
	purchase_succeeded.emit()

## Khôi phục các lần mua cũ (hiện chỉ đọc lại cờ đã lưu).
func restore() -> void:
	restore_finished.emit(is_ads_removed())
