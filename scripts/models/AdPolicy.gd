extends RefCounted
class_name AdPolicy
## Luật hiện quảng cáo xen kẽ (interstitial) khi người chơi Retry:
## - Đã Retry từ RETRIES_BEFORE_AD lần trở lên trong RETRY_WINDOW_SEC gần nhất, thì lần Retry kế tiếp hiện quảng cáo.
## - Sau mỗi lần quảng cáo hiện, trong AD_COOLDOWN_SEC giây kế tiếp mọi lần Retry đều KHÔNG hiện quảng cáo.
## Hàm thuần trên PlayerProfile (retry_times, last_ad_unix) để dễ test; không đụng tới plugin quảng cáo.

const RETRY_WINDOW_SEC: float = 8.0 * 3600.0
const RETRIES_BEFORE_AD: int = 5
const AD_COOLDOWN_SEC: float = 45.0

## Số lần Retry trước đó còn nằm trong cửa sổ 8 giờ tính tới `now`.
static func recent_retries(profile: PlayerProfile, now: float) -> int:
	var count: int = 0
	for t in profile.retry_times:
		if now - float(t) < RETRY_WINDOW_SEC:
			count += 1
	return count

## Gọi TRƯỚC khi ghi nhận lần Retry hiện tại.
static func should_show(profile: PlayerProfile, now: float) -> bool:
	if recent_retries(profile, now) < RETRIES_BEFORE_AD:
		return false
	return now - profile.last_ad_unix >= AD_COOLDOWN_SEC

## Ghi nhận một lần Retry và bỏ các mốc đã quá cửa sổ.
static func record_retry(profile: PlayerProfile, now: float) -> void:
	var kept: Array = []
	for t in profile.retry_times:
		if now - float(t) < RETRY_WINDOW_SEC:
			kept.append(float(t))
	kept.append(now)
	profile.retry_times = kept

## Ghi nhận quảng cáo vừa hiện (bắt đầu đếm cooldown từ lúc này).
static func mark_ad_shown(profile: PlayerProfile, now: float) -> void:
	profile.last_ad_unix = now
