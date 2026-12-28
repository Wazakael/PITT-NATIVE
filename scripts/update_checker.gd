extends CanvasLayer
class_name UpdateChecker

# Lightweight non-blocking GitHub Releases OTA updater for P.I.T.T NATIVE.
# Queries https://api.github.com/repos/Wazakael/PITT-NATIVE/releases/latest once per session.
# On Android, downloads the signed APK directly in-app and launches Android's native installer!

const API_URL := "https://api.github.com/repos/Wazakael/PITT-NATIVE/releases/latest"
const FALLBACK_URL := "https://github.com/Wazakael/PITT-NATIVE/releases/latest"
const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")

static var _checked_this_session: bool = false
static var _cached_latest_tag: String = ""
static var _cached_release_url: String = ""
static var _cached_apk_url: String = ""
static var _dismissed: bool = false

var _http: HTTPRequest = null
var _panel: PanelContainer = null
var _label: Label = null
var _dl_btn: Button = null
var _close_btn: Button = null
var _ota_polling: bool = false
var _ota_poll_accum: float = 0.0
var _manual_cb: Callable = Callable()


func check_now(cb: Callable = Callable()) -> void :
	_manual_cb = cb
	_dismissed = false
	if _http != null:
		return
	_http = HTTPRequest.new()
	_http.timeout = 6.0
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)
	var cur_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.2.0"))
	var headers := PackedStringArray([
		"User-Agent: PITT-NATIVE/" + cur_ver,
		"Accept: application/vnd.github+json",
	])
	if _http.request(API_URL, headers) != OK:
		_http.queue_free()
		_http = null
		if _manual_cb.is_valid():
			_manual_cb.call(false, cur_ver)
			_manual_cb = Callable()


func _ready() -> void :
	name = "UpdateCheckerBanner"
	layer = 95
	if _dismissed:
		return
	if _checked_this_session:
		if _cached_latest_tag != "":
			_show_banner(_cached_latest_tag, _cached_release_url)
		return
	_checked_this_session = true
	_http = HTTPRequest.new()
	_http.timeout = 6.0
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)
	var cur_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.1.2"))
	var headers := PackedStringArray([
		"User-Agent: PITT-NATIVE/" + cur_ver,
		"Accept: application/vnd.github+json",
	])
	var err := _http.request(API_URL, headers)
	if err != OK:
		_http.queue_free()
		_http = null


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void :
	if _http:
		_http.queue_free()
		_http = null
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	if bool(data.get("draft", false)) or bool(data.get("prerelease", false)):
		return
	var tag := String(data.get("tag_name", "")).strip_edges()
	var url := String(data.get("html_url", FALLBACK_URL)).strip_edges()
	if tag == "":
		return
	var apk_url := ""
	var assets: Variant = data.get("assets", [])
	if assets is Array:
		for a in assets:
			if a is Dictionary:
				var aname := String(a.get("name", "")).to_lower()
				if aname.ends_with(".apk"):
					apk_url = String(a.get("browser_download_url", "")).strip_edges()
					break
	var cur_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.2.0"))
	if _is_newer_version(tag, cur_ver):
		_cached_latest_tag = tag
		_cached_release_url = url if url != "" else FALLBACK_URL
		_cached_apk_url = apk_url
		_show_banner(_cached_latest_tag, _cached_release_url)
		if _manual_cb.is_valid():
			_manual_cb.call(true, tag)
			_manual_cb = Callable()
	elif _manual_cb.is_valid():
		_manual_cb.call(false, cur_ver)
		_manual_cb = Callable()


static func _parse_semver(v: String) -> Array[int]:
	var clean := v.strip_edges().to_lower()
	if clean.begins_with("v"):
		clean = clean.substr(1)
	var dash_idx := clean.find("-")
	if dash_idx >= 0:
		clean = clean.substr(0, dash_idx)
	var parts := clean.split(".")
	var nums: Array[int] = [0, 0, 0]
	for i in range(mini(parts.size(), 3)):
		if parts[i].is_valid_int():
			nums[i] = parts[i].to_int()
	return nums


static func _is_newer_version(remote_tag: String, local_ver: String) -> bool:
	var r := _parse_semver(remote_tag)
	var l := _parse_semver(local_ver)
	for i in range(3):
		if r[i] > l[i]:
			return true
		if r[i] < l[i]:
			return false
	return false


func _show_banner(tag: String, url: String) -> void :
	if _dismissed or _panel != null:
		return
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -620.0
	_panel.offset_right = -20.0
	_panel.offset_top = 16.0
	_panel.offset_bottom = 78.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.085, 0.105, 0.94)
	sb.border_color = Color(0.9686, 0.7294, 0.0784, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 14
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 12)
	_panel.add_child(hbox)

	_label = Label.new()
	var fmt: String = LocalizationManager.tr_ui("UPDATE_AVAIL") if LocalizationManager else "Update available: %s"
	_label.text = fmt % tag
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if PIXEL_FONT:
		_label.add_theme_font_override("font", PIXEL_FONT)
	_label.add_theme_font_size_override("font_size", 14)
	_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.20, 1.0))
	hbox.add_child(_label)

	_dl_btn = Button.new()
	_dl_btn.text = LocalizationManager.tr_ui("UPDATE_BTN") if LocalizationManager else "Download"
	_dl_btn.custom_minimum_size = Vector2(145, 38)
	if PIXEL_FONT:
		_dl_btn.add_theme_font_override("font", PIXEL_FONT)
	_dl_btn.add_theme_font_size_override("font_size", 13)
	_dl_btn.add_theme_color_override("font_color", Color(0.16, 0.96, 0.48, 1.0))
	_dl_btn.pressed.connect(_on_download_pressed.bind(url))
	hbox.add_child(_dl_btn)

	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(36, 38)
	if PIXEL_FONT:
		_close_btn.add_theme_font_override("font", PIXEL_FONT)
	_close_btn.add_theme_font_size_override("font_size", 13)
	_close_btn.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85, 0.9))
	_close_btn.pressed.connect(func():
		_dismissed = true
		_ota_polling = false
		if _panel:
			_panel.visible = false)
	hbox.add_child(_close_btn)

	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)


func _on_download_pressed(release_url: String) -> void :
	# On Android with a direct .apk asset URL, download & install directly in-app!
	if OS.has_feature("android") and _cached_apk_url != "":
		if _ota_polling:
			return
		var f := FileAccess.open("user://pitt_zip_cmd.txt", FileAccess.WRITE)
		if f:
			f.store_string("OTA_UPDATE|" + _cached_apk_url)
			f.close()
			_ota_polling = true
			_ota_poll_accum = 0.0
			if _dl_btn:
				_dl_btn.disabled = true
				_dl_btn.text = "0%"
			if _label:
				_label.text = "%s — 0%%" % _cached_latest_tag
			return
	# Fallback (PC or no APK asset): open GitHub Releases page
	OS.shell_open(release_url)


func _process(delta: float) -> void :
	if not _ota_polling:
		return
	_ota_poll_accum += delta
	if _ota_poll_accum < 0.2:
		return
	_ota_poll_accum = 0.0
	if not FileAccess.file_exists("user://pitt_ota_status.txt"):
		return
	var f := FileAccess.open("user://pitt_ota_status.txt", FileAccess.READ)
	if f == null:
		return
	var txt := f.get_as_text()
	f.close()
	var kv := {}
	for line in txt.split("\n"):
		var eq := line.find("=")
		if eq > 0:
			kv[line.substr(0, eq).strip_edges()] = line.substr(eq + 1).strip_edges()
	var st: String = String(kv.get("state", ""))
	var pct: int = int(String(kv.get("pct", "0")))
	var mb_d: int = int(String(kv.get("mb_done", "0")))
	var mb_t: int = int(String(kv.get("mb_total", "0")))
	if st == "DOWNLOADING":
		if _dl_btn:
			_dl_btn.text = "%d%%" % pct
		if _label:
			if mb_t > 0:
				_label.text = "%s — %d%% (%d/%d MB)" % [_cached_latest_tag, pct, mb_d, mb_t]
			else:
				_label.text = "%s — %d%%" % [_cached_latest_tag, pct]
	elif st == "NEED_PERM":
		if _label:
			_label.text = "Autorisez l'installation puis retour" if (LocalizationManager and LocalizationManager.get_locale() == "fr") else "Allow install permission & return"
		if _dl_btn:
			_dl_btn.text = "..."
	elif st == "INSTALLING":
		_ota_polling = false
		if _label:
			_label.text = "Installation %s..." % _cached_latest_tag
		if _dl_btn:
			_dl_btn.disabled = false
			_dl_btn.text = LocalizationManager.tr_ui("UPDATE_BTN") if LocalizationManager else "Download"
	elif st == "ERROR":
		_ota_polling = false
		if _label:
			var err_msg: String = String(kv.get("detail", "ERR"))
			_label.text = "OTA Err: %s" % err_msg.substr(0, 26)
		if _dl_btn:
			_dl_btn.disabled = false
			_dl_btn.text = "GitHub"
			if _dl_btn.pressed.is_connected(_on_download_pressed):
				_dl_btn.pressed.disconnect(_on_download_pressed)
			_dl_btn.pressed.connect(func(): OS.shell_open(_cached_release_url))


func _on_locale_changed(_loc: String) -> void :
	if _ota_polling:
		return
	if _label and _cached_latest_tag != "" and LocalizationManager:
		_label.text = LocalizationManager.tr_ui("UPDATE_AVAIL") % _cached_latest_tag
	if _dl_btn and LocalizationManager:
		_dl_btn.text = LocalizationManager.tr_ui("UPDATE_BTN")
