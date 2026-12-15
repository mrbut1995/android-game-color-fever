extends Node
## Quảng cáo AdMob (addon AdmobPlugin): banner dưới đáy ở Main menu và màn chơi, quảng cáo xen kẽ khi Retry.
## Luật Retry nằm ở AdPolicy (5 lần Retry trong 8 giờ rồi hiện; cooldown 45 giây). Đã mua Remove Ads thì tắt hết.
## Chỉ chạy trên Android có plugin; trên PC/editor mọi hàm là no-op an toàn (is_available() = false).
## ID thật điền ở node Admob trong scenes/autoload/ad_manager.tscn (mặc định là ID thử nghiệm của Google).
##
## Scene contract (scenes/autoload/ad_manager.tscn)
## Exports:  (none)
## Emits:    interstitial_finished
## Handlers wired in scene: _on_admob_initialization_completed, _on_admob_banner_ad_loaded, _on_admob_banner_ad_failed_to_load, _on_admob_interstitial_ad_loaded, _on_admob_interstitial_ad_failed_to_load, _on_admob_interstitial_ad_dismissed, _on_admob_interstitial_ad_failed_to_show, _on_admob_consent_info_updated, _on_admob_consent_info_update_failed, _on_admob_consent_form_loaded, _on_admob_consent_form_dismissed, _on_admob_consent_form_failed_to_load, _on_interstitial_guard_timeout
## Subscribes in code (EventBus/Model): EventBus.scene_changed, Billing.purchase_succeeded

signal interstitial_finished

const ANDROID_OS: String = "Android"
const LOG_TAG: String = "ads"
## Banner chỉ hiện ở các màn còn chừa chỗ ở đáy (các màn khác có nút sát đáy nên ẩn).
const BANNER_SCENES: Array[StringName] = [SceneIds.MAIN_MENU, SceneIds.BLOCK_GAME]

@onready var _admob: Admob = %Admob
@onready var _guard: Timer = %InterstitialGuard

var _available: bool = false
var _sdk_ready: bool = false
var _banner_loaded: bool = false
var _scene_id: StringName = &""
var _waiting_interstitial: bool = false

func _ready() -> void:
	EventBus.scene_changed.connect(_on_scene_changed)  # code-connect: EventBus
	Billing.purchase_succeeded.connect(_on_purchase_succeeded)  # code-connect: model
	_available = OS.get_name() == ANDROID_OS and Engine.has_singleton(Admob.PLUGIN_SINGLETON_NAME)
	GameLog.info(LOG_TAG, "start available=%s ads_removed=%s os=%s" % [_available, Billing.is_ads_removed(), OS.get_name()])
	if _available and not Billing.is_ads_removed():
		_admob.update_consent_info()

func is_available() -> bool:
	return _available

## Quảng cáo đang bật (có plugin và chưa mua Remove Ads).
func is_active() -> bool:
	return _available and not Billing.is_ads_removed()

## Gọi mỗi khi người chơi bấm Retry/Play again/Restart: ghi nhận lần Retry và, nếu đủ điều kiện (AdPolicy),
## hiện quảng cáo xen kẽ rồi chờ nó đóng. Không có quảng cáo sẵn sàng thì bỏ qua, không chặn người chơi.
func maybe_show_on_retry() -> void:
	var now: float = PlayerStats.now_unix()
	var due: bool = AdPolicy.should_show(SaveManager.profile, now)
	AdPolicy.record_retry(SaveManager.profile, now)
	var loaded: bool = is_active() and _sdk_ready and _admob.is_interstitial_ad_loaded()
	GameLog.info(LOG_TAG, "retry recent=%d due=%s active=%s sdk_ready=%s loaded=%s cooldown_left=%.0fs" % [
		AdPolicy.recent_retries(SaveManager.profile, now), due, is_active(), _sdk_ready, loaded,
		maxf(0.0, AdPolicy.AD_COOLDOWN_SEC - (now - SaveManager.profile.last_ad_unix))])
	if due and loaded:
		GameLog.info(LOG_TAG, "show interstitial")
		AdPolicy.mark_ad_shown(SaveManager.profile, now)
		SaveManager.save_profile()
		_waiting_interstitial = true
		_guard.start()
		_admob.show_interstitial_ad()
		await interstitial_finished
		return
	SaveManager.save_profile()
	if due and not loaded:
		GameLog.warn(LOG_TAG, "đến lượt hiện quảng cáo nhưng interstitial chưa sẵn sàng -> bỏ qua")
	if is_active() and _sdk_ready and not _admob.is_interstitial_ad_loaded():
		GameLog.info(LOG_TAG, "load interstitial (chưa có sẵn)")
		_admob.load_interstitial_ad()

func _initialize_sdk() -> void:
	GameLog.info(LOG_TAG, "initialize SDK")
	_admob.initialize()

func _apply_banner_visibility() -> void:
	if not _banner_loaded:
		return
	if is_active() and BANNER_SCENES.has(_scene_id):
		_admob.show_banner_ad()
	else:
		_admob.hide_banner_ad()

func _finish_interstitial() -> void:
	if not _waiting_interstitial:
		return
	_waiting_interstitial = false
	GameLog.info(LOG_TAG, "interstitial finished")
	_guard.stop()
	_admob.load_interstitial_ad()
	interstitial_finished.emit()

func _on_scene_changed(scene_id: StringName) -> void:
	_scene_id = scene_id
	GameLog.info(LOG_TAG, "scene=%s banner_loaded=%s show=%s" % [scene_id, _banner_loaded, BANNER_SCENES.has(scene_id)])
	_apply_banner_visibility()

func _on_purchase_succeeded() -> void:
	GameLog.info(LOG_TAG, "Remove Ads đã mua -> gỡ banner")
	if _banner_loaded:
		_admob.remove_banner_ad()
		_banner_loaded = false

# --- Đồng ý quảng cáo (UMP) rồi mới khởi tạo SDK ---

func _on_admob_consent_info_updated() -> void:
	GameLog.info(LOG_TAG, "consent info updated form_available=%s" % _admob.is_consent_form_available())
	if _admob.is_consent_form_available():
		_admob.load_consent_form()
	else:
		_initialize_sdk()

func _on_admob_consent_info_update_failed(error_data: FormError) -> void:
	GameLog.warn(LOG_TAG, "consent update failed: %s" % error_data.get_message())
	_initialize_sdk()

func _on_admob_consent_form_loaded() -> void:
	GameLog.info(LOG_TAG, "consent form loaded -> show")
	_admob.show_consent_form()

func _on_admob_consent_form_dismissed(_error_data: FormError) -> void:
	GameLog.info(LOG_TAG, "consent form dismissed")
	_initialize_sdk()

func _on_admob_consent_form_failed_to_load(error_data: FormError) -> void:
	GameLog.warn(LOG_TAG, "consent form failed to load: %s" % error_data.get_message())
	_initialize_sdk()

# --- SDK, banner, interstitial ---

func _on_admob_initialization_completed(_status_data: InitializationStatus) -> void:
	_sdk_ready = true
	GameLog.info(LOG_TAG, "SDK ready active=%s" % is_active())
	if is_active():
		_admob.load_banner_ad()
		_admob.load_interstitial_ad()

func _on_admob_banner_ad_loaded(_ad_info: AdInfo, _response_info: ResponseInfo) -> void:
	_banner_loaded = true
	GameLog.info(LOG_TAG, "banner loaded scene=%s" % _scene_id)
	_apply_banner_visibility()

func _on_admob_banner_ad_failed_to_load(_ad_info: AdInfo, error_data: LoadAdError) -> void:
	GameLog.warn(LOG_TAG, "banner failed to load: %s" % _describe(error_data))

func _on_admob_interstitial_ad_failed_to_load(_ad_info: AdInfo, error_data: LoadAdError) -> void:
	GameLog.warn(LOG_TAG, "interstitial failed to load: %s" % _describe(error_data))

func _on_admob_interstitial_ad_loaded(_ad_info: AdInfo, _response_info: ResponseInfo) -> void:
	GameLog.info("ads", "interstitial loaded")

func _on_admob_interstitial_ad_dismissed(_ad_info: AdInfo) -> void:
	GameLog.info(LOG_TAG, "interstitial dismissed")
	_finish_interstitial()

func _on_admob_interstitial_ad_failed_to_show(_ad_info: AdInfo, error_data: AdError) -> void:
	GameLog.warn(LOG_TAG, "interstitial failed to show: code=%d %s" % [error_data.get_code(), error_data.get_message()])
	_finish_interstitial()

func _on_interstitial_guard_timeout() -> void:
	GameLog.warn(LOG_TAG, "interstitial không phản hồi sau 90s -> tiếp tục chơi")
	_finish_interstitial()

## LoadAdError kế thừa AdError (mã lỗi + thông điệp).
func _describe(error_data: LoadAdError) -> String:
	return "code=%d domain=%s %s" % [error_data.get_code(), error_data.get_domain(), error_data.get_message()]
