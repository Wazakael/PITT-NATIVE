extends CanvasLayer
class_name UpdateChecker

# Lightweight non-blocking GitHub Releases OTA updater for P.I.T.T NATIVE.
# Queries https://api.github.com/repos/Wazakael/PITT-NATIVE/releases/latest once per session.
# On Android, downloads the signed APK directly in-app and launches Android's native installer!

const API_URL := "https://api.github.com/repos/Wazakael/PITT-NATIVE/releases/latest"
const FALLBACK_URL := "https://github.com/Wazakael/PITT-NATIVE/releases/latest"
const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")

const PATCH_DIR := "user://updates"
const PATCH_PCK_PATH := "user://updates/patch.pck"
const PATCH_TMP_PATH := "user://updates/patch.pck.tmp"
const PATCH_VER_PATH := "user://updates/patch_version.txt"

static var _checked_this_session: bool = false
static var _cached_latest_tag: String = ""
static var _cached_release_url: String = ""
static var _cached_apk_url: String = ""
static var _cached_pck_url: String = ""
static var _cached_pck_sha256: String = ""
static var _cached_native_required: bool = false
static var _dismissed: bool = false

var _http: HTTPRequest = null
var _pck_http: HTTPRequest = null
var _pck_downloading: bool = false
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
	var pck_url := ""
	var body_md := String(data.get("body", ""))
	var native_req := body_md.contains("[NATIVE_UPDATE_REQUIRED]")
	var min_apk_ver := _extract_min_apk_version(body_md)
	var base_apk_ver: String = String(ProjectSettings.get_setting("pitt/base_apk_version", ""))
	if base_apk_ver == "":
		base_apk_ver = String(ProjectSettings.get_setting("application/config/version", "1.2.2"))
	if min_apk_ver != "" and _is_newer_version(min_apk_ver, base_apk_ver):
		native_req = true
	var pck_sha := _extract_patch_sha256(body_md)
	var assets: Variant = data.get("assets", [])
	if assets is Array:
		for a in assets:
			if a is Dictionary:
				var aname := String(a.get("name", "")).to_lower()
				var durl := String(a.get("browser_download_url", "")).strip_edges()
				if aname.ends_with(".pck") and pck_url == "":
					pck_url = durl
				elif aname.ends_with(".apk") and apk_url == "":
					apk_url = durl
	var cur_ver: String = get_effective_version()
	if _is_newer_version(tag, cur_ver):
		_cached_latest_tag = tag
		_cached_release_url = url if url != "" else FALLBACK_URL
		_cached_apk_url = apk_url
		_cached_pck_url = pck_url
		_cached_pck_sha256 = pck_sha
		_cached_native_required = native_req
		_show_banner(_cached_latest_tag, _cached_release_url)
		if _manual_cb.is_valid():
			_manual_cb.call(true, tag)
			_manual_cb = Callable()
	elif _manual_cb.is_valid():
		_manual_cb.call(false, cur_ver)
		_manual_cb = Callable()


static func get_effective_version() -> String:
	var apk_ver: String = String(ProjectSettings.get_setting("application/config/version", "1.2.2"))
	if FileAccess.file_exists(PATCH_VER_PATH) and FileAccess.file_exists(PATCH_PCK_PATH):
		var pv := FileAccess.get_file_as_string(PATCH_VER_PATH).strip_edges()
		if _is_newer_version(pv, apk_ver):
			return pv
	return apk_ver


static func _extract_patch_sha256(md: String) -> String:
	var re := RegEx.new()
	re.compile("(?i)PATCH_SHA256[:\\s`]+([0-9a-f]{64})")
	var m := re.search(md)
	return m.get_string(1).to_lower() if m else ""


static func _extract_min_apk_version(md: String) -> String:
	var re := RegEx.new()
	re.compile("(?i)MIN_APK_VERSION[=:\\s`]+v?([0-9]+\\.[0-9]+\\.[0-9]+)")
	var m := re.search(md)
	return m.get_string(1) if m else ""


static func _parse_semver(v: String) -> Array[int]:
	var clean := v.strip_edges().to_lower()
	if clean.begins_with("v"):
		clean = clean.substr(1)
	var dash_idx := clean.find("-")
	if dash_idx >= 0:
		clean = clean.substr(0, dash_idx)
	var parts := clean.split(".")
	var nums: Array[int] = [0, 0, 0, 0]
	for i in range(mini(parts.size(), 4)):
		if parts[i].is_valid_int():
			nums[i] = parts[i].to_int()
	return nums


static func _is_newer_version(remote_tag: String, local_ver: String) -> bool:
	var r := _parse_semver(remote_tag)
	var l := _parse_semver(local_ver)
	for i in range(4):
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
	if _ota_polling or _pck_downloading:
		return
	# 1) PRIORITÉ AUX PATCHS .pck AUTOMATIQUES (zéro écran Android + redémarrage direct !)
	if _cached_pck_url != "" and not _cached_native_required:
		_start_pck_patch_download(_cached_pck_url)
		return
	# 2) SECOURS APK NATIF (uniquement si mise à jour moteur / plugin natif obligatoire)
	if OS.has_feature("android") and _cached_apk_url != "":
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
	# Fallback PC sans .pck : ouvrir GitHub Releases
	OS.shell_open(release_url)


func _start_pck_patch_download(pck_url: String) -> void :
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PATCH_DIR))
	if FileAccess.file_exists(PATCH_TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATCH_TMP_PATH))
	_pck_http = HTTPRequest.new()
	_pck_http.timeout = 90.0
	_pck_http.download_file = PATCH_TMP_PATH
	add_child(_pck_http)
	_pck_http.request_completed.connect(_on_pck_download_completed)
	var headers := PackedStringArray(["User-Agent: PITT-NATIVE-OTA"])
	if _pck_http.request(pck_url, headers) != OK:
		_cleanup_failed_pck("ERR_REQ")
		return
	_pck_downloading = true
	if _dl_btn:
		_dl_btn.disabled = true
		_dl_btn.text = "0%"
	if _label:
		_label.text = "Patch %s — 0%%" % _cached_latest_tag


func _on_pck_download_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void :
	_pck_downloading = false
	if _pck_http:
		_pck_http.queue_free()
		_pck_http = null
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		_cleanup_failed_pck("HTTP %d" % response_code)
		return
	if not FileAccess.file_exists(PATCH_TMP_PATH):
		_cleanup_failed_pck("NO_FILE")
		return
	# Vérification intégrité : taille + magic GDPC + SHA-256 (si fourni)
	var f := FileAccess.open(PATCH_TMP_PATH, FileAccess.READ)
	if f == null:
		_cleanup_failed_pck("READ_ERR")
		return
	var sz := f.get_length()
	var magic := f.get_buffer(4)
	f.close()
	if sz < 64 or magic.size() < 4 or magic[0] != 0x47 or magic[1] != 0x44 or magic[2] != 0x50 or magic[3] != 0x43:
		_cleanup_failed_pck("BAD_PCK")
		return
	if _cached_pck_sha256 != "":
		var actual_sha := FileAccess.get_sha256(PATCH_TMP_PATH).to_lower()
		if actual_sha != _cached_pck_sha256:
			_cleanup_failed_pck("BAD_SHA256")
			return
	# Installation atomique du patch.pck
	var abs_tmp := ProjectSettings.globalize_path(PATCH_TMP_PATH)
	var abs_dst := ProjectSettings.globalize_path(PATCH_PCK_PATH)
	if FileAccess.file_exists(PATCH_PCK_PATH):
		DirAccess.remove_absolute(abs_dst)
	if DirAccess.rename_absolute(abs_tmp, abs_dst) != OK:
		_cleanup_failed_pck("RENAME_ERR")
		return
	var vf := FileAccess.open(PATCH_VER_PATH, FileAccess.WRITE)
	if vf:
		vf.store_string(_cached_latest_tag)
		vf.close()
	# Montage immédiat + mise à jour version affichée + Redémarrage automatique propre du jeu !
	if _label:
		_label.text = "Patch %s OK — Redémarrage..." % _cached_latest_tag
	if String(ProjectSettings.get_setting("pitt/base_apk_version", "")) == "":
		ProjectSettings.set_setting("pitt/base_apk_version", String(ProjectSettings.get_setting("application/config/version", "1.3.0")))
	ProjectSettings.load_resource_pack(PATCH_PCK_PATH, true)
	ProjectSettings.set_setting("application/config/version", _cached_latest_tag.trim_prefix("v").trim_prefix("V"))
	# Force Godot ResourceLoader à remplacer immédiatement le cache RAM des scènes/scripts patchés
	# (sinon change_scene_to_file réutilise les anciens scripts en mémoire jusqu'au redémarrage à froid !)
	for hot_res in [
		"res://scripts/net/coop_menu.gd",
		"res://scripts/net/coop_players_panel.gd",
		"res://scripts/pause_menu.gd",
		"res://scripts/visuals_menu.gd",
		"res://scripts/touch_controls_hud.gd",
		"res://scripts/main_menu.gd",
		"res://scenes/pause_menu.tscn",
		"res://scenes/main_menu.tscn",
	]:
		if ResourceLoader.exists(hot_res):
			ResourceLoader.load(hot_res, "", ResourceLoader.CACHE_MODE_REPLACE_DEEP)
	_checked_this_session = false
	_cached_latest_tag = ""
	await get_tree().create_timer(0.35).timeout
	_restart_game_cleanly()


func _cleanup_failed_pck(reason: String) -> void :
	_pck_downloading = false
	if FileAccess.file_exists(PATCH_TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATCH_TMP_PATH))
	if _label:
		_label.text = "Patch Err: %s" % reason
	if _dl_btn:
		_dl_btn.disabled = false
		_dl_btn.text = LocalizationManager.tr_ui("UPDATE_BTN") if LocalizationManager else "Download"


func _restart_game_cleanly() -> void :
	if Net and Net.is_active():
		Net.leave("ota_patch")
	if MenuManager:
		MenuManager.game_paused = false
		MenuManager.current_menu = null
		MenuManager.menu_stack.clear()
	get_tree().paused = false
	# On Android, trigger a true clean process relaunch (same mechanism as LSFG Restart)
	# so 100% of patched scripts, scenes & caches reload fresh with zero manual restart needed!
	if OS.has_feature("android"):
		var f := FileAccess.open("user://pitt_zip_cmd.txt", FileAccess.WRITE)
		if f:
			f.store_string("RESTART_APP")
			f.close()
			return
	get_tree().change_scene_to_file("res://launcher/installer_boot.tscn")


func _process(delta: float) -> void :
	if _pck_downloading and _pck_http != null:
		var got := _pck_http.get_downloaded_bytes()
		var tot := _pck_http.get_body_size()
		if tot > 0:
			var pct := clampi(int(round(float(got) * 100.0 / float(tot))), 0, 100)
			if _dl_btn:
				_dl_btn.text = "%d%%" % pct
			if _label:
				_label.text = "Patch %s — %d%% (%.1f/%.1f MB)" % [_cached_latest_tag, pct, float(got) / 1048576.0, float(tot) / 1048576.0]
		return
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
