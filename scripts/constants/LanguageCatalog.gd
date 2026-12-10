extends RefCounted
class_name LanguageCatalog
## Ngôn ngữ của game: mã locale -> tên bản ngữ (hiện trong popup chọn ngôn ngữ, đúng thứ tự danh sách).
## Bản dịch nằm ở data/translations/<mã>.json (khoá = câu tiếng Anh gốc dùng trong scene/code).

const SOURCE: String = "en"
const NAMES: Dictionary = {
	"en": "English",
	"vi": "Tiếng Việt",
	"ja": "日本語",
	"ko": "한국어",
	"zh_CN": "简体中文",
	"zh_TW": "繁體中文",
	"th": "ไทย",
	"id": "Bahasa Indonesia",
	"fil": "Filipino",
	"ms": "Bahasa Melayu",
	"fr": "Français",
	"de": "Deutsch",
	"es": "Español",
	"pt_BR": "Português (Brasil)",
	"it": "Italiano",
	"ru": "Русский",
	"uk": "Українська",
	"pl": "Polski",
	"nl": "Nederlands",
	"tr": "Türkçe",
	"ar": "العربية",
	"hi": "हिन्दी",
	"sv": "Svenska",
	"cs": "Čeština",
	"ro": "Română",
}
