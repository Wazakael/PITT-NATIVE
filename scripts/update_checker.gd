extends CanvasLayer
class_name UpdateChecker

# Lightweight non-blocking GitHub Releases update checker for P.I.T.T NATIVE.
# Queries https://api.github.com/repos/Wazakael/PITT-NATIVE/releases/latest once per session.
# Shows a discreet industrial banner on MainMenu only when a newer semver release exists.

const API_URL := "https://api.github.com/repos/Wazakael/PITT-NATIVE/releases/latest"
const FALLBACK_URL := "https://github.com/Wazakael/PITT-NATIVE/releases/latest"
const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")

static var _checked_this_session: bool = false
static var _cached_latest_tag: String = ""
static var _cached_release_url: String = ""
static var _dismissed: bool = false

var _http: HTTPRequest = null
var _panel: PanelContainer = null
var _label: Label = null
var _dl_btn: Button = null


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
	var cur_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.1.0"))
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
	var cur_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.1.0"))
	if _is_newer_version(tag, cur_ver):
		_cached_latest_tag = tag
		_cached_release_url = url if url != "" else FALLBACK_URL
		_show_banner(_cached_latest_tag, _cached_release_url)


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
	_panel.offset_left = -560.0
	_panel.offset_right = -20.0
	_panel.offset_top = 16.0
	_panel.offset_bottom = 74.0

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
	_dl_btn.custom_minimum_size = Vector2(130, 36)
	if PIXEL_FONT:
		_dl_btn.add_theme_font_override("font", PIXEL_FONT)
	_dl_btn.add_theme_font_size_override("font_size", 13)
	_dl_btn.add_theme_color_override("font_color", Color(0.16, 0.96, 0.48, 1.0))
	_dl_btn.pressed.connect(func(): OS.shell_open(url))
	hbox.add_child(_dl_btn)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(36, 36)
	if PIXEL_FONT:
		close_btn.add_theme_font_override("font", PIXEL_FONT)
	close_btn.add_theme_font_size_override("font_size", 13)
	close_btn.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85, 0.9))
	close_btn.pressed.connect(func():
		_dismissed = true
		if _panel:
			_panel.visible = false)
	hbox.add_child(close_btn)

	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)


func _on_locale_changed(_loc: String) -> void :
	if _label and _cached_latest_tag != "" and LocalizationManager:
		_label.text = LocalizationManager.tr_ui("UPDATE_AVAIL") % _cached_latest_tag
	if _dl_btn and LocalizationManager:
		_dl_btn.text = LocalizationManager.tr_ui("UPDATE_BTN")
