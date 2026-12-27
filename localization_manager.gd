
extends Node

signal locale_changed(locale: String)

const SUPPORTED_LOCALES: = ["en", "fr", "cn", "es", "pl", "ru", "de", "pt-br", "jp", "ko"]
const LOCALE_DISPLAY_NAMES: = ["English", "Français", "中文", "Español", "Polski", "Русский", "Deutsch", "Português", "日本語", "한국어"]
const SETTINGS_PATH: = "user://locale.cfg"

const CUSTOM_STRINGS := {
	"fr": {
		"LANGUAGE": "Langue",
		"PERF_HUD": "HUD Monitoring (FPS / CPU / Bat)",
		"TOUCH_CONTROLS": "Contrôles Tactiles",
		"TOUCH_AUTO": "Auto (Sans manette)",
		"FILL_SCREEN": "Remplir l'écran",
		"ANTIALIASING": "Anticrénelage",
		"FXAA_FAST": "FXAA (Rapide)",
		"MSAA_4X_HEAVY": "MSAA 4x (Lourd)",
		"RETRO_RES": "Résolution Rétro",
		"RETRO_360": "360p (PS1 Original)",
		"RETRO_540": "540p (Équilibré)",
		"RETRO_720": "720p (HD Rétro)",
		"RETRO_SCALE": "Échelle de rendu",
		"UPSCALING": "Netteté / Upscaling",
		"UPSCALE_OFF": "Désactivé (Bilinéaire)",
		"UPSCALE_FSR1": "FSR 1.0 (Rapide)",
		"UPSCALE_FSR2": "FSR 2.2 (Temporel)",
		"UPSCALE_SGSR1": "Qualcomm SGSR v1",
		"UPSCALE_SGSR2": "Qualcomm SGSR v2 (Temporel)",
		"UPSCALE_NEAREST": "Nearest (Pixels)",
		"UPSCALE_MODE": "Mode Upscaling",
		"RENDER_SCALE": "Échelle de rendu",
		"Q_ULTRA_QUALITY": "Ultra Qualité",
		"Q_QUALITY": "Qualité",
		"Q_BALANCED": "Équilibré",
		"Q_PERFORMANCE": "Performance",
		"Q_ULTRA_PERF": "Ultra Performance",
		"Q_CUSTOM": "Personnalisé",
		"FRAME_GEN": "Frame Generation (LSFG)",
		"FG_X2": "x2 (LSFG 3.1)",
		"FG_X3": "x3 (LSFG 3.1)",
		"FG_X4": "x4 (LSFG 3.1)",
		"FG_NOTE_ON": "LSFG x%d enregistré — redémarrez le jeu pour activer",
		"FG_NOTE_OFF": "LSFG désactivé — redémarrez le jeu",
		"ANISO": "Filtrage Anisotrope",
		"BTN_JUMP": "SAUT",
		"BTN_USE": "USE",
		"BTN_SPRINT": "SPRINT",
		"BTN_CROUCH": "BAS",
		"BTN_ROT": "ROT",
		"BTN_RESET": "RESET",
		"BTN_DIST": "DIST",
	},
	"en": {
		"LANGUAGE": "Language",
		"PERF_HUD": "Perf HUD (FPS / CPU / Bat)",
		"TOUCH_CONTROLS": "Touch Controls",
		"TOUCH_AUTO": "Auto (No Gamepad)",
		"FILL_SCREEN": "Fill Screen",
		"ANTIALIASING": "Antialiasing",
		"FXAA_FAST": "FXAA (Fast)",
		"MSAA_4X_HEAVY": "MSAA 4x (Heavy)",
		"RETRO_RES": "Retro Resolution",
		"RETRO_360": "360p (PS1 Original)",
		"RETRO_540": "540p (Balanced)",
		"RETRO_720": "720p (HD Retro)",
		"RETRO_SCALE": "Render Scale",
		"UPSCALING": "Sharpness / Upscaling",
		"UPSCALE_OFF": "Off (Bilinear)",
		"UPSCALE_FSR1": "FSR 1.0 (Fast)",
		"UPSCALE_FSR2": "FSR 2.2 (Temporal)",
		"UPSCALE_SGSR1": "Qualcomm SGSR v1",
		"UPSCALE_SGSR2": "Qualcomm SGSR v2 (Temporal)",
		"UPSCALE_NEAREST": "Nearest (Pixels)",
		"UPSCALE_MODE": "Upscaling Mode",
		"RENDER_SCALE": "Render Scale",
		"Q_ULTRA_QUALITY": "Ultra Quality",
		"Q_QUALITY": "Quality",
		"Q_BALANCED": "Balanced",
		"Q_PERFORMANCE": "Performance",
		"Q_ULTRA_PERF": "Ultra Performance",
		"Q_CUSTOM": "Custom",
		"FRAME_GEN": "Frame Generation (LSFG)",
		"FG_X2": "x2 (LSFG 3.1)",
		"FG_X3": "x3 (LSFG 3.1)",
		"FG_X4": "x4 (LSFG 3.1)",
		"FG_NOTE_ON": "LSFG x%d saved — restart game to apply",
		"FG_NOTE_OFF": "LSFG disabled — restart game to apply",
		"ANISO": "Anisotropic Filtering",
		"BTN_JUMP": "JUMP",
		"BTN_USE": "USE",
		"BTN_SPRINT": "SPRINT",
		"BTN_CROUCH": "DUCK",
		"BTN_ROT": "ROT",
		"BTN_RESET": "RESET",
		"BTN_DIST": "DIST",
	}
}


const MULTILANG_STRINGS := {
	"fr": {
		"FG_CHOOSE_DLL": "Choisir le fichier (.dll)",
		"FG_DLL_IMPORTING": "Importation de Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll prêt — choisissez x2/x3/x4",
		"FG_DLL_INVALID": "Fichier invalide (Lossless.dll requis)",
		"FG_CHANGE_DLL": "Changer Lossless.dll",
		"FG_RESTART_BTN": "Redémarrer maintenant",
	},
	"en": {
		"FG_CHOOSE_DLL": "Choose file (.dll)",
		"FG_DLL_IMPORTING": "Importing Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll ready — select x2/x3/x4",
		"FG_DLL_INVALID": "Invalid file (Lossless.dll required)",
		"FG_CHANGE_DLL": "Change Lossless.dll",
		"FG_RESTART_BTN": "Restart Now",
	},
	"es": {
		"FG_CHOOSE_DLL": "Elegir archivo (.dll)",
		"FG_DLL_IMPORTING": "Importando Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll listo — elige x2/x3/x4",
		"FG_DLL_INVALID": "Archivo inválido (se requiere Lossless.dll)",
		"FG_CHANGE_DLL": "Cambiar Lossless.dll",
		"FG_RESTART_BTN": "Reiniciar ahora",
	},
	"de": {
		"FG_CHOOSE_DLL": "Datei wählen (.dll)",
		"FG_DLL_IMPORTING": "Lossless.dll wird importiert...",
		"FG_DLL_OK": "Lossless.dll bereit — x2/x3/x4 wählen",
		"FG_DLL_INVALID": "Ungültige Datei (Lossless.dll erforderlich)",
		"FG_CHANGE_DLL": "Lossless.dll ändern",
		"FG_RESTART_BTN": "Jetzt neu starten",
	},
	"pt-br": {
		"FG_CHOOSE_DLL": "Escolher arquivo (.dll)",
		"FG_DLL_IMPORTING": "Importando Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll pronto — escolha x2/x3/x4",
		"FG_DLL_INVALID": "Arquivo inválido (Lossless.dll necessário)",
		"FG_CHANGE_DLL": "Trocar Lossless.dll",
		"FG_RESTART_BTN": "Reiniciar agora",
	},
	"pl": {
		"FG_CHOOSE_DLL": "Wybierz plik (.dll)",
		"FG_DLL_IMPORTING": "Importowanie Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll gotowy — wybierz x2/x3/x4",
		"FG_DLL_INVALID": "Nieprawidłowy plik (wymagany Lossless.dll)",
		"FG_CHANGE_DLL": "Zmień Lossless.dll",
		"FG_RESTART_BTN": "Uruchom ponownie",
	},
	"ru": {
		"FG_CHOOSE_DLL": "Выбрать файл (.dll)",
		"FG_DLL_IMPORTING": "Импорт Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll готов — выберите x2/x3/x4",
		"FG_DLL_INVALID": "Неверный файл (требуется Lossless.dll)",
		"FG_CHANGE_DLL": "Заменить Lossless.dll",
		"FG_RESTART_BTN": "Перезапустить сейчас",
	},
	"cn": {
		"FG_CHOOSE_DLL": "选择文件 (.dll)",
		"FG_DLL_IMPORTING": "正在导入 Lossless.dll...",
		"FG_DLL_OK": "Lossless.dll 已就绪 — 请选择 x2/x3/x4",
		"FG_DLL_INVALID": "无效文件（需要 Lossless.dll）",
		"FG_CHANGE_DLL": "更换 Lossless.dll",
		"FG_RESTART_BTN": "立即重启",
	},
	"jp": {
		"FG_CHOOSE_DLL": "ファイルを選択 (.dll)",
		"FG_DLL_IMPORTING": "Lossless.dll をインポート中...",
		"FG_DLL_OK": "Lossless.dll 準備完了 — x2/x3/x4を選択",
		"FG_DLL_INVALID": "無効なファイル（Lossless.dll が必要）",
		"FG_CHANGE_DLL": "Lossless.dll を変更",
		"FG_RESTART_BTN": "今すぐ再起動",
	},
	"ko": {
		"FG_CHOOSE_DLL": "파일 선택 (.dll)",
		"FG_DLL_IMPORTING": "Lossless.dll 가져오는 중...",
		"FG_DLL_OK": "Lossless.dll 준비 완료 — x2/x3/x4 선택",
		"FG_DLL_INVALID": "잘못된 파일 (Lossless.dll 필요)",
		"FG_CHANGE_DLL": "Lossless.dll 변경",
		"FG_RESTART_BTN": "지금 재시작",
	},
}


func tr_ui(key: String) -> String:
	var loc := get_locale()
	if MULTILANG_STRINGS.has(loc):
		var ml_table: Dictionary = MULTILANG_STRINGS[loc]
		if ml_table.has(key):
			return String(ml_table[key])
	if MULTILANG_STRINGS["en"].has(key):
		return String(MULTILANG_STRINGS["en"][key])
	var lang := "fr" if loc == "fr" else "en"
	var table: Dictionary = CUSTOM_STRINGS.get(lang, CUSTOM_STRINGS["en"])
	return String(table.get(key, CUSTOM_STRINGS["en"].get(key, key)))


func _ready():
	load_locale()


func set_locale(locale: String):
	if locale in SUPPORTED_LOCALES:
		TranslationServer.set_locale(locale)
		save_locale(locale)
		locale_changed.emit(locale)


func get_locale() -> String:
	var loc := TranslationServer.get_locale().to_lower()
	if loc.begins_with("pt"):
		return "pt-br"
	return loc.substr(0, 2)


func save_locale(locale: String):
	var config = ConfigFile.new()
	config.set_value("settings", "locale", locale)
	config.save(SETTINGS_PATH)


func load_locale():
	var config = ConfigFile.new()

	if config.load(SETTINGS_PATH) == OK:
		var locale = config.get_value("settings", "locale", "en")
		TranslationServer.set_locale(locale)
	else:
		var os_locale = OS.get_locale_language()

		if os_locale == "zh":
			os_locale = "cn"

		if os_locale in SUPPORTED_LOCALES:
			TranslationServer.set_locale(os_locale)


func has_saved_locale() -> bool:
	var config = ConfigFile.new()

	if config.load(SETTINGS_PATH) != OK:
		return false

	return config.get_value("settings", "locale", "") != ""
