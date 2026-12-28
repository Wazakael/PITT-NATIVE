






















extends VBoxContainer

const TextSanitizer := preload("res://scripts/net/text_sanitizer.gd")

signal play_requested
signal sandbox_requested
signal back_requested

@export var click_sound: AudioStream
@export var hover_sound: AudioStream

@onready var _status: Label = %CoopStatus
@onready var _host: Button = %CoopHost
@onready var _invite: Button = %CoopInvite
@onready var _play: Button = %CoopPlay
@onready var _leave: Button = %CoopLeave
@onready var _back: Button = %CoopBack
@onready var _sandbox: Button = get_node_or_null("%CoopSandbox")
@onready var _rejoin: Button = get_node_or_null("%CoopRejoin")

var _lan_discovery: LanDiscovery = null
var _lan_nick_input: LineEdit = null
var _lan_ip_box: HBoxContainer = null
var _lan_ip_label: Label = null
var _lan_copy_btn: Button = null
var _lan_scan_label: Label = null
var _lan_games_box: VBoxContainer = null
var _lan_manual_box: HBoxContainer = null
var _lan_ip_input: LineEdit = null
var _lan_join_btn: Button = null

# --- Double mode En ligne (EOS) + Fenêtre Héberger + Joueurs bloqués ---
var _online_join_box: HBoxContainer = null
var _online_code_input: LineEdit = null
var _online_code_btn: Button = null
var _online_refresh_btn: Button = null
var _online_games_box: VBoxContainer = null
var _blocked_open_btn: Button = null
var _nick_err_label: Label = null

var _host_modal_layer: CanvasLayer = null
var _host_mode_lan_btn: Button = null
var _host_mode_eos_btn: Button = null
var _host_room_input: LineEdit = null
var _host_eos_opts_box: VBoxContainer = null
var _host_pass_input: LineEdit = null
var _host_err_label: Label = null
var _host_selected_mode: int = 0 # 0=LAN, 1=ONLINE_EOS

var _pass_modal_layer: CanvasLayer = null
var _pass_modal_title: Label = null
var _pass_modal_input: LineEdit = null
var _pass_modal_err: Label = null
var _pass_pending_lobby: Dictionary = {}
var _lock_icon_tex: ImageTexture = null

var _blocked_modal_layer: CanvasLayer = null
var _blocked_rows_box: VBoxContainer = null
var _browser_layer: CanvasLayer = null
var _browser_title_lbl: Label = null
var _browser_scroll: ScrollContainer = null
var _browser_drag_id: int = -1
var _browser_drag_accum: float = 0.0
var _online_poll_accum: float = 0.0
var _online_scan_label: Label = null
var _quick_rejoin_btn: Button = null
const LAST_COOP_PATH := "user://last_coop_session.cfg"
const REJOIN_LAST_I18N := {
	"en": "Rejoin Last Game: %s", "fr": "Rejoindre dernière partie : %s", "es": "Volver a última partida: %s",
	"de": "Letztes Spiel beitreten: %s", "pt-br": "Voltar à última partida: %s", "pl": "Wróć do gry: %s",
	"ru": "Вернуться в игру: %s", "cn": "重连上次游戏: %s", "jp": "前回の部屋に再参加: %s", "ko": "최근 게임 재접속: %s",
}


const NICK_HINT_I18N := {
	"en": "Your Nickname", "fr": "Votre Pseudo", "es": "Tu Apodo",
	"de": "Dein Spitzname", "pt-br": "Seu Apelido", "pl": "Twój Pseudonim",
	"ru": "Ваш никнейм", "cn": "你的昵称", "jp": "ニックネーム", "ko": "닉네임",
}

func _get_nick_hint() -> String:
	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	return String(NICK_HINT_I18N.get(loc, "Your Nickname"))

func _ready() -> void :
	visible = false
	_host.pressed.connect(_on_host_pressed)
	_invite.pressed.connect(_on_invite_pressed)
	_play.pressed.connect(_on_play_pressed)
	_leave.pressed.connect(_on_leave_pressed)
	_back.pressed.connect(_on_back_pressed)
	Net.lobby_state_changed.connect(_refresh)
	if EOSManager:
		if not EOSManager.online_lobbies_updated.is_connected(_on_online_lobbies_updated):
			EOSManager.online_lobbies_updated.connect(_on_online_lobbies_updated)
		if not EOSManager.blocked_list_changed.is_connected(_rebuild_blocked_rows):
			EOSManager.blocked_list_changed.connect(_rebuild_blocked_rows)
		if not EOSManager.kicked_or_blocked_notice.is_connected(_on_kicked_notice):
			EOSManager.kicked_or_blocked_notice.connect(_on_kicked_notice)
		if not EOSManager.eos_login_changed.is_connected(_on_eos_login_changed):
			EOSManager.eos_login_changed.connect(_on_eos_login_changed)
		if not EOSManager.password_prompt_requested.is_connected(_open_password_modal):
			EOSManager.password_prompt_requested.connect(_open_password_modal)

	if _sandbox:
		_sandbox.pressed.connect(_on_sandbox_pressed)

	if _rejoin:
		_rejoin.pressed.connect(_on_rejoin_pressed)

	for b in _buttons():
		b.mouse_entered.connect(_play_sound.bind(hover_sound))

	if LocalizationManager and not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	_setup_lan_ui()


func _setup_lan_ui() -> void :
	add_theme_constant_override("separation", 16)
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	var btn_theme: Theme = load("res://assets/main_menu.tres")

	_lan_discovery = LanDiscovery.new()
	_lan_discovery.name = "LanDiscovery"
	_lan_discovery.lobbies_updated.connect(_on_lan_lobbies_updated)
	add_child(_lan_discovery)

	_lan_nick_input = LineEdit.new()
	_lan_nick_input.placeholder_text = _get_nick_hint()
	_lan_nick_input.custom_minimum_size = Vector2(360, 52)
	_lan_nick_input.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_lan_nick_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lan_nick_input.max_length = 20
	if pixel_font:
		_lan_nick_input.add_theme_font_override("font", pixel_font)
	_lan_nick_input.add_theme_font_size_override("font_size", 22)
	if Net.transport and Net.transport.has_method("local_name"):
		_lan_nick_input.text = String(Net.transport.call("local_name"))
	_lan_nick_input.text_changed.connect(func(t: String):
		var res := TextSanitizer.validate(t, true)
		if _nick_err_label:
			_nick_err_label.visible = not bool(res["ok"])
		if bool(res["ok"]) and String(res["clean"]) != "":
			var clean_n := String(res["clean"])
			var cfg := ConfigFile.new()
			cfg.load("user://lan_profile.cfg")
			cfg.set_value("lan", "nickname", clean_n)
			cfg.save("user://lan_profile.cfg")
			if Net.transport and Net.transport.has_method("set_local_name"):
				Net.transport.call("set_local_name", clean_n))
	var _sync_nick_fn := func():
		var res := TextSanitizer.validate(_lan_nick_input.text, false)
		if bool(res["ok"]) and String(res["clean"]) != "":
			if EOSManager and EOSManager.eos_logged_in and EOSManager.has_method("sync_nickname_to_directory"):
				EOSManager.sync_nickname_to_directory(EOSManager.local_puid, String(res["clean"]))
	_lan_nick_input.text_submitted.connect(func(_t: String): _sync_nick_fn.call())
	_lan_nick_input.focus_exited.connect(_sync_nick_fn)
	add_child(_lan_nick_input)
	move_child(_lan_nick_input, _status.get_index() + 1)

	_nick_err_label = Label.new()
	_nick_err_label.text = "Pseudo invalide ou interdit (3-24 car.)."
	_nick_err_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_nick_err_label.add_theme_font_override("font", pixel_font)
	_nick_err_label.add_theme_font_size_override("font_size", 14)
	_nick_err_label.add_theme_color_override("font_color", Color(1.0, 0.30, 0.25, 1.0))
	_nick_err_label.visible = false
	add_child(_nick_err_label)
	move_child(_nick_err_label, _lan_nick_input.get_index() + 1)

	_lan_ip_box = HBoxContainer.new()
	_lan_ip_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_lan_ip_box.add_theme_constant_override("separation", 16)
	_lan_ip_box.visible = false

	_lan_ip_label = Label.new()
	_lan_ip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_lan_ip_label.add_theme_font_override("font", pixel_font)
	_lan_ip_label.add_theme_font_size_override("font_size", 24)
	_lan_ip_label.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 1.0))
	_lan_ip_box.add_child(_lan_ip_label)

	_lan_copy_btn = Button.new()
	_lan_copy_btn.text = LocalizationManager.tr_ui("LAN_COPY_IP") if LocalizationManager else "Copy IP"
	_lan_copy_btn.custom_minimum_size = Vector2(180, 50)
	if pixel_font:
		_lan_copy_btn.add_theme_font_override("font", pixel_font)
	if btn_theme:
		_lan_copy_btn.theme = btn_theme
	_lan_copy_btn.add_theme_font_size_override("font_size", 20)
	_lan_copy_btn.pressed.connect(func():
		var copy_txt := ""
		if EOSManager and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS and EOSManager.current_room_code != "":
			copy_txt = EOSManager.current_room_code
		else:
			copy_txt = "%s:24680" % Net.get_local_ip()
		DisplayServer.clipboard_set(copy_txt)
		_play_sound(click_sound)
		if _lan_copy_btn and LocalizationManager:
			_lan_copy_btn.text = LocalizationManager.tr_ui("LAN_IP_COPIED"))
	_lan_copy_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	_lan_ip_box.add_child(_lan_copy_btn)

	add_child(_lan_ip_box)
	move_child(_lan_ip_box, _status.get_index() + 1)

	# --- Panneau DÉDIÉ SUR LA DROITE pour toutes les parties disponibles (En ligne EOS + LAN) ---
	_browser_layer = CanvasLayer.new()
	_browser_layer.name = "CoopBrowserLayer"
	_browser_layer.layer = 60
	_browser_layer.visible = false
	add_child(_browser_layer)

	var b_panel := PanelContainer.new()
	b_panel.anchor_left = 0.56
	b_panel.anchor_right = 0.985
	b_panel.anchor_top = 0.08
	b_panel.anchor_bottom = 0.965
	b_panel.offset_left = 0.0
	b_panel.offset_right = 0.0
	b_panel.offset_top = 0.0
	b_panel.offset_bottom = 0.0
	b_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	b_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(0.06, 0.07, 0.09, 0.90)
	b_sb.border_color = Color(0.97, 0.73, 0.08, 0.92)
	b_sb.set_border_width_all(2)
	b_sb.set_corner_radius_all(6)
	b_sb.set_content_margin_all(16)
	b_panel.add_theme_stylebox_override("panel", b_sb)
	_browser_layer.add_child(b_panel)

	var b_root := VBoxContainer.new()
	b_root.add_theme_constant_override("separation", 12)
	b_panel.add_child(b_root)

	var b_title := Label.new()
	_browser_title_lbl = b_title
	b_title.text = LocalizationManager.tr_ui("EOS_BROWSER_TITLE") if LocalizationManager else "AVAILABLE GAMES"
	b_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		b_title.add_theme_font_override("font", pixel_font)
	b_title.add_theme_font_size_override("font_size", 22)
	b_title.add_theme_color_override("font_color", Color(0.97, 0.73, 0.08, 1.0))
	b_root.add_child(b_title)

	# Code salle EOS + bouton Actualiser en haut du panneau droit
	_online_join_box = HBoxContainer.new()
	_online_join_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_online_join_box.add_theme_constant_override("separation", 10)

	_online_code_input = LineEdit.new()
	_online_code_input.placeholder_text = LocalizationManager.tr_ui("EOS_CODE_HINT") if LocalizationManager else "Code EOS..."
	_online_code_input.custom_minimum_size = Vector2(200, 54)
	_online_code_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_online_code_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_online_code_input.max_length = 12
	if pixel_font:
		_online_code_input.add_theme_font_override("font", pixel_font)
	_online_code_input.add_theme_font_size_override("font_size", 18)
	_online_code_input.text_submitted.connect(func(_t: String): _on_join_code_pressed())
	_online_join_box.add_child(_online_code_input)

	_online_code_btn = Button.new()
	_online_code_btn.text = LocalizationManager.tr_ui("EOS_JOIN") if LocalizationManager else "Join"
	_online_code_btn.custom_minimum_size = Vector2(140, 54)
	if pixel_font:
		_online_code_btn.add_theme_font_override("font", pixel_font)
	if btn_theme:
		_online_code_btn.theme = btn_theme
	_online_code_btn.add_theme_font_size_override("font_size", 18)
	_online_code_btn.pressed.connect(_on_join_code_pressed)
	_online_code_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	_online_join_box.add_child(_online_code_btn)

	_online_refresh_btn = Button.new()
	_online_refresh_btn.text = LocalizationManager.tr_ui("EOS_REFRESH") if LocalizationManager else "Refresh"
	_online_refresh_btn.custom_minimum_size = Vector2(145, 54)
	if pixel_font:
		_online_refresh_btn.add_theme_font_override("font", pixel_font)
	if btn_theme:
		_online_refresh_btn.theme = btn_theme
	_online_refresh_btn.add_theme_font_size_override("font_size", 17)
	_online_refresh_btn.pressed.connect(func():
		_play_sound(click_sound)
		_online_refresh_btn.text = "..."
		Net.search_online_lobbies("", false))
	_online_refresh_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	_online_join_box.add_child(_online_refresh_btn)
	b_root.add_child(_online_join_box)

	# Zone scrollable tactile pour les listes EOS + LAN
	var b_scroll := ScrollContainer.new()
	b_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	b_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	b_scroll.follow_focus = true
	b_root.add_child(b_scroll)
	_browser_scroll = b_scroll

	var b_list := VBoxContainer.new()
	b_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_list.add_theme_constant_override("separation", 10)
	b_scroll.add_child(b_list)

	_online_scan_label = Label.new()
	_online_scan_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_online_scan_label.add_theme_font_override("font", pixel_font)
	_online_scan_label.add_theme_font_size_override("font_size", 17)
	_online_scan_label.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 0.92))
	_online_scan_label.text = LocalizationManager.tr_ui("EOS_SCANNING") if LocalizationManager else "Searching online lobbies..."
	b_list.add_child(_online_scan_label)

	_online_games_box = VBoxContainer.new()
	_online_games_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_online_games_box.add_theme_constant_override("separation", 12)
	b_list.add_child(_online_games_box)

	var sep := HSeparator.new()
	b_list.add_child(sep)

	_lan_scan_label = Label.new()
	_lan_scan_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_lan_scan_label.add_theme_font_override("font", pixel_font)
	_lan_scan_label.add_theme_font_size_override("font_size", 16)
	_lan_scan_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.22, 0.88))
	_lan_scan_label.text = LocalizationManager.tr_ui("LAN_SCANNING") if LocalizationManager else "LAN Wi-Fi..."
	b_list.add_child(_lan_scan_label)

	_lan_games_box = VBoxContainer.new()
	_lan_games_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lan_games_box.add_theme_constant_override("separation", 12)
	b_list.add_child(_lan_games_box)

	# Barre inférieure du panneau droit : "Rejoindre dernière partie" aligné en bas à gauche (LAN auto-détecté, plus besoin de saisie IP !)
	var bottom_row := HBoxContainer.new()
	bottom_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	bottom_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quick_rejoin_btn = Button.new()
	_quick_rejoin_btn.name = "QuickRejoinBtn"
	_quick_rejoin_btn.custom_minimum_size = Vector2(280, 52)
	_quick_rejoin_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	if pixel_font:
		_quick_rejoin_btn.add_theme_font_override("font", pixel_font)
	if btn_theme:
		_quick_rejoin_btn.theme = btn_theme
	_quick_rejoin_btn.add_theme_font_size_override("font_size", 17)
	_quick_rejoin_btn.add_theme_color_override("font_color", Color(0.28, 0.96, 0.55, 1.0))
	_quick_rejoin_btn.visible = false
	_quick_rejoin_btn.pressed.connect(_on_quick_rejoin_pressed)
	_quick_rejoin_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	bottom_row.add_child(_quick_rejoin_btn)
	b_root.add_child(bottom_row)

	# --- Bouton Joueurs Bloqués (Menu Coop) ---
	_blocked_open_btn = Button.new()
	_blocked_open_btn.text = "Joueurs bloqués (0)"
	_blocked_open_btn.custom_minimum_size = Vector2(320, 50)
	_blocked_open_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if pixel_font:
		_blocked_open_btn.add_theme_font_override("font", pixel_font)
	if btn_theme:
		_blocked_open_btn.theme = btn_theme
	_blocked_open_btn.add_theme_font_size_override("font_size", 18)
	_blocked_open_btn.pressed.connect(_open_blocked_modal)
	_blocked_open_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	add_child(_blocked_open_btn)
	move_child(_blocked_open_btn, _back.get_index())

	_build_host_modal(pixel_font, btn_theme)
	_build_blocked_modal(pixel_font, btn_theme)


func _on_manual_join_pressed() -> void :
	if _lan_ip_input == null:
		return
	var raw := _lan_ip_input.text.strip_edges()
	if raw == "":
		return
	var ip := raw
	var port := 24680
	if raw.contains(":"):
		var sp := raw.split(":")
		ip = sp[0].strip_edges()
		if sp.size() > 1 and sp[1].is_valid_int():
			port = sp[1].to_int()
	_play_sound(click_sound)
	_save_last_coop_session("lan", "", ip, port, ip)
	Net.join_lan(ip, port)


func _on_lan_lobbies_updated(lobbies: Array) -> void :
	if _lan_games_box == null:
		return
	for c in _lan_games_box.get_children():
		c.queue_free()

	if Net.is_active():
		if _lan_scan_label:
			_lan_scan_label.visible = false
		return

	if _lan_scan_label:
		_lan_scan_label.text = LocalizationManager.tr_ui("LAN_SCANNING") if LocalizationManager else "Scanning Wi-Fi for LAN games..."
		_lan_scan_label.visible = lobbies.is_empty() and visible

	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	var btn_theme: Theme = load("res://assets/main_menu.tres")
	var join_fmt: String = LocalizationManager.tr_ui("LAN_JOIN_GAME") if LocalizationManager else "Join LAN: %s (%d/%d) [%s]"
	for info in lobbies:
		var btn := Button.new()
		btn.text = join_fmt % [
			String(info.get("name", "HOST")),
			int(info.get("players", 1)),
			int(info.get("max_players", 4)),
			String(info.get("ip", ""))
		]
		btn.custom_minimum_size = Vector2(520, 56)
		if pixel_font:
			btn.add_theme_font_override("font", pixel_font)
		if btn_theme:
			btn.theme = btn_theme
		btn.add_theme_font_size_override("font_size", 22)
		var target_ip: String = String(info.get("ip", ""))
		var target_port: int = int(info.get("port", 24680))
		var target_name: String = String(info.get("name", target_ip))
		btn.pressed.connect( func():
			_play_sound(click_sound)
			_save_last_coop_session("lan", "", target_ip, target_port, target_name)
			Net.join_lan(target_ip, target_port))
		btn.mouse_entered.connect(_play_sound.bind(hover_sound))
		_lan_games_box.add_child(btn)






func open() -> void :
	visible = true
	_online_poll_accum = 0.0
	_refresh()
	# Lancer immédiatement la recherche des salons en ligne EOS dès l'ouverture du menu !
	if not Net.is_active() and EOSManager and EOSManager.is_eos_plugin_installed() and EOSManager.is_eos_configured():
		if _online_scan_label:
			_online_scan_label.text = LocalizationManager.tr_ui("EOS_SCANNING") if LocalizationManager else "Searching online lobbies (EOS)..."
			_online_scan_label.visible = true
		Net.search_online_lobbies("", false)

	if InputManager.using_gamepad:
		grab_default_focus.call_deferred()


func _input(event: InputEvent) -> void :
	if _browser_layer == null or not _browser_layer.visible or _browser_scroll == null:
		return
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			if _browser_drag_id == -1 and _browser_scroll.get_global_rect().has_point(ev.position):
				_browser_drag_id = ev.index
				_browser_drag_accum = 0.0
		elif ev.index == _browser_drag_id:
			_browser_drag_id = -1
			_browser_drag_accum = 0.0
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		if ev.index == _browser_drag_id:
			_browser_drag_accum += absf(ev.relative.y)
			if _browser_drag_accum > 10.0:
				_browser_scroll.scroll_vertical = maxi(0, _browser_scroll.scroll_vertical - int(round(ev.relative.y)))
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void :
	if not visible or Net.is_active():
		return
	if not EOSManager or not EOSManager.is_eos_plugin_installed() or not EOSManager.is_eos_configured():
		return
	_online_poll_accum += delta
	if _online_poll_accum >= 5.0:
		_online_poll_accum = 0.0
		Net.search_online_lobbies("", false)


func close() -> void :
	visible = false
	if _browser_layer:
		_browser_layer.visible = false
	if _lan_discovery and not Net.is_host():
		_lan_discovery.stop_listen()


func go_back() -> void :
	_on_back_pressed()


func grab_default_focus() -> void :
	for b in _focus_order():
		if b.visible and not b.disabled:
			b.grab_focus()
			return






func _refresh() -> void :
	if not is_node_ready():
		return

	var active: = Net.is_active()
	var host: = Net.is_host()

	_host.visible = not active
	_host.disabled = not Net.is_available()
	_invite.visible = host and Net.supports_invites()
	_invite.disabled = Net.lobby_id == 0 or Net.is_full()
	_play.visible = host
	_play.disabled = (Net.lobby_id == 0)

	if _sandbox:
		_sandbox.visible = host
		_sandbox.disabled = (Net.lobby_id == 0) or not SaveManager.is_game_completed()
	_leave.visible = active

	if _rejoin:
		_rejoin.visible = Net.can_rejoin()

	var status: = Net.status_text()

	if status == "":
		status = tr("COOP_STATUS_IDLE") if Net.is_available() else tr("COOP_ERR_UNAVAILABLE")
	if EOSManager and EOSManager.last_eos_error != "":
		status += " (%s)" % EOSManager.last_eos_error

	_status.text = status

	if _lan_nick_input:
		_lan_nick_input.placeholder_text = _get_nick_hint()
	if _lan_ip_box:
		_lan_ip_box.visible = host
	if _lan_ip_label and host:
		var rname := EOSManager.current_room_name if (EOSManager and EOSManager.current_room_name != "") else "Partie"
		if EOSManager and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS:
			var tag := "[MDP] [EN LIGNE]" if EOSManager.current_room_private else "[EN LIGNE]"
			_lan_ip_label.text = "%s %s | Code: %s" % [tag, rname, EOSManager.current_room_code]
		else:
			var ip_fmt: String = LocalizationManager.tr_ui("LAN_IP_LABEL") if LocalizationManager else "Wi-Fi LAN IP: %s:24680"
			_lan_ip_label.text = "[LAN] %s | %s" % [rname, ip_fmt % Net.get_local_ip()]
	if _lan_copy_btn:
		if EOSManager and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS:
			_lan_copy_btn.text = LocalizationManager.tr_ui("EOS_COPY_CODE") if LocalizationManager else "Copy Code"
		elif LocalizationManager:
			_lan_copy_btn.text = LocalizationManager.tr_ui("LAN_COPY_IP")
	if _browser_layer:
		_browser_layer.visible = visible and not active
	if active and EOSManager and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS and EOSManager.current_room_code != "":
		_save_last_coop_session("eos", EOSManager.current_room_code, "", 0, EOSManager.current_room_name if EOSManager.current_room_name != "" else EOSManager.current_room_code)
	_update_quick_rejoin_btn(active)
	if _online_join_box:
		_online_join_box.visible = not active
	if _online_scan_label:
		_online_scan_label.visible = (not active) and visible and (_online_games_box == null or _online_games_box.get_child_count() == 0)
	if _online_games_box:
		_online_games_box.visible = not active
	if _blocked_open_btn and EOSManager:
		var blk_fmt := LocalizationManager.tr_ui("EOS_BLOCKED_BTN") if LocalizationManager else "Blocked Players (%d)"
		_blocked_open_btn.text = blk_fmt % EOSManager.blocked_players.size()
	if _lan_ip_input and LocalizationManager:
		_lan_ip_input.placeholder_text = LocalizationManager.tr_ui("LAN_IP_HINT")
	if _lan_join_btn and LocalizationManager:
		_lan_join_btn.text = LocalizationManager.tr_ui("LAN_JOIN_IP")
	if _lan_scan_label:
		if LocalizationManager:
			_lan_scan_label.text = LocalizationManager.tr_ui("LAN_SCANNING")
		_lan_scan_label.visible = (not active) and visible and (_lan_discovery == null or _lan_discovery.get_lobbies().is_empty())
	if _lan_manual_box:
		_lan_manual_box.visible = not active
	if _lan_games_box:
		_lan_games_box.visible = not active

	if _lan_discovery:
		if not active and visible:
			_lan_discovery.start_listen()
		else:
			_lan_discovery.stop_all()

	_keep_focus.call_deferred()



func _keep_focus() -> void :
	if not InputManager.using_gamepad or not visible:
		return

	var focused: = get_viewport().gui_get_focus_owner()

	if focused == null or not focused.is_visible_in_tree() or (focused is BaseButton and focused.disabled):
		grab_default_focus()






func _on_host_pressed() -> void :
	_play_sound(click_sound)
	_open_host_modal()


# ==============================================================================
# FENÊTRE MODALE "HÉBERGER" : CHOIX LAN / EN LIGNE (EOS) + NOM DE PARTIE FILTRÉ
# ==============================================================================

func _build_host_modal(pixel_font: FontFile, btn_theme: Theme) -> void :
	_host_modal_layer = CanvasLayer.new()
	_host_modal_layer.layer = 120
	_host_modal_layer.visible = false
	add_child(_host_modal_layer)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.78)
	_host_modal_layer.add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -380
	panel.offset_right = 380
	panel.offset_top = -275
	panel.offset_bottom = 275
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.11, 0.97)
	sb.border_color = Color(0.97, 0.73, 0.08, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", sb)
	_host_modal_layer.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)

	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	var host_title_i18n := {"en": "HOST GAME", "fr": "HÉBERGER", "es": "CREAR PARTIDA", "de": "SPIEL HOSTEN", "pt-br": "CRIAR SALA", "pl": "ZAŁÓŻ GRĘ", "ru": "СОЗДАТЬ ИГРУ", "cn": "创建房间", "jp": "部屋を作成", "ko": "방 만들기"}
	var room_lbl_i18n := {"en": "Game Name", "fr": "Nom de la partie", "es": "Nombre de partida", "de": "Spielname", "pt-br": "Nome da sala", "pl": "Nazwa gry", "ru": "Название", "cn": "房间名", "jp": "部屋名", "ko": "방 이름"}
	var pass_lbl_i18n := {"en": "Password (optional)", "fr": "Mot de passe (optionnel)", "es": "Contraseña (opcional)", "de": "Passwort (optional)", "pt-br": "Senha (opcional)", "pl": "Hasło (opcjonalne)", "ru": "Пароль (необяз.)", "cn": "密码（可选）", "jp": "パスワード（任意）", "ko": "비밀번호 (선택)"}
	var open_hint_i18n := {"en": "Empty = Open", "fr": "Vide = Ouvert", "es": "Vacío = Abierta", "de": "Leer = Offen", "pt-br": "Vazio = Aberta", "pl": "Puste = Otwarta", "ru": "Пусто = Открыта", "cn": "留空=公开", "jp": "空欄=公開", "ko": "비움 = 공개"}
	var online_i18n := {"en": "ONLINE", "fr": "EN LIGNE", "es": "EN LÍNEA", "de": "ONLINE", "pt-br": "ONLINE", "pl": "ONLINE", "ru": "ОНЛАЙН", "cn": "在线", "jp": "オンライン", "ko": "온라인"}

	var title := Label.new()
	title.text = String(host_title_i18n.get(loc, "HOST GAME"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: title.add_theme_font_override("font", pixel_font)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.97, 0.73, 0.08, 1.0))
	vb.add_child(title)

	var mode_hb := HBoxContainer.new()
	mode_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_hb.add_theme_constant_override("separation", 18)
	vb.add_child(mode_hb)

	_host_mode_eos_btn = Button.new()
	_host_mode_eos_btn.text = String(online_i18n.get(loc, "ONLINE"))
	_host_mode_eos_btn.custom_minimum_size = Vector2(260, 58)
	if pixel_font: _host_mode_eos_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: _host_mode_eos_btn.theme = btn_theme
	_host_mode_eos_btn.add_theme_font_size_override("font_size", 20)
	_host_mode_eos_btn.pressed.connect(func():
		_play_sound(click_sound)
		_select_host_mode(EOSManager.NetMode.ONLINE_EOS))
	mode_hb.add_child(_host_mode_eos_btn)

	_host_mode_lan_btn = Button.new()
	_host_mode_lan_btn.text = "LAN (Wi-Fi)"
	_host_mode_lan_btn.custom_minimum_size = Vector2(260, 58)
	if pixel_font: _host_mode_lan_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: _host_mode_lan_btn.theme = btn_theme
	_host_mode_lan_btn.add_theme_font_size_override("font_size", 20)
	_host_mode_lan_btn.pressed.connect(func():
		_play_sound(click_sound)
		_select_host_mode(EOSManager.NetMode.LAN))
	mode_hb.add_child(_host_mode_lan_btn)

	var r_lbl := Label.new()
	r_lbl.text = String(room_lbl_i18n.get(loc, "Game Name"))
	r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: r_lbl.add_theme_font_override("font", pixel_font)
	r_lbl.add_theme_font_size_override("font_size", 18)
	vb.add_child(r_lbl)

	_host_room_input = LineEdit.new()
	_host_room_input.placeholder_text = "Auto"
	_host_room_input.max_length = TextSanitizer.MAX_LEN
	_host_room_input.custom_minimum_size = Vector2(540, 58)
	_host_room_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: _host_room_input.add_theme_font_override("font", pixel_font)
	_host_room_input.add_theme_font_size_override("font_size", 22)
	_host_room_input.text_submitted.connect(func(_t: String): _on_confirm_host_pressed())
	_host_room_input.text_changed.connect(func(_t: String):
		if _host_err_label: _host_err_label.visible = false)
	vb.add_child(_host_room_input)

	# Mot de passe optionnel (En ligne EOS uniquement : affiche un cadenas dans la liste)
	_host_eos_opts_box = VBoxContainer.new()
	_host_eos_opts_box.add_theme_constant_override("separation", 10)
	vb.add_child(_host_eos_opts_box)

	var p_lbl := Label.new()
	p_lbl.text = String(pass_lbl_i18n.get(loc, "Password (optional)"))
	p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: p_lbl.add_theme_font_override("font", pixel_font)
	p_lbl.add_theme_font_size_override("font_size", 18)
	p_lbl.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 0.95))
	_host_eos_opts_box.add_child(p_lbl)

	_host_pass_input = LineEdit.new()
	_host_pass_input.placeholder_text = String(open_hint_i18n.get(loc, "Empty = Open"))
	_host_pass_input.max_length = 12
	_host_pass_input.custom_minimum_size = Vector2(540, 56)
	_host_pass_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: _host_pass_input.add_theme_font_override("font", pixel_font)
	_host_pass_input.add_theme_font_size_override("font_size", 20)
	_host_pass_input.text_submitted.connect(func(_t: String): _on_confirm_host_pressed())
	_host_pass_input.text_changed.connect(func(_t: String):
		if _host_err_label: _host_err_label.visible = false)
	_host_eos_opts_box.add_child(_host_pass_input)

	_build_password_modal(pixel_font, btn_theme)

	_host_err_label = Label.new()
	_host_err_label.text = "Nom de partie invalide ou interdit."
	_host_err_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: _host_err_label.add_theme_font_override("font", pixel_font)
	_host_err_label.add_theme_font_size_override("font_size", 16)
	_host_err_label.add_theme_color_override("font_color", Color(1.0, 0.28, 0.24, 1.0))
	_host_err_label.visible = false
	vb.add_child(_host_err_label)

	var act_hb := HBoxContainer.new()
	act_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	act_hb.add_theme_constant_override("separation", 22)
	vb.add_child(act_hb)

	var create_btn := Button.new()
	create_btn.text = LocalizationManager.tr_ui("EOS_CREATE_BTN") if LocalizationManager else "CREATE"
	create_btn.custom_minimum_size = Vector2(260, 60)
	if pixel_font: create_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: create_btn.theme = btn_theme
	create_btn.add_theme_font_size_override("font_size", 20)
	create_btn.add_theme_color_override("font_color", Color(0.20, 0.96, 0.48, 1.0))
	create_btn.pressed.connect(_on_confirm_host_pressed)
	act_hb.add_child(create_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = LocalizationManager.tr_ui("EOS_CANCEL_BTN") if LocalizationManager else "CANCEL"
	cancel_btn.custom_minimum_size = Vector2(190, 60)
	if pixel_font: cancel_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: cancel_btn.theme = btn_theme
	cancel_btn.add_theme_font_size_override("font_size", 20)
	cancel_btn.pressed.connect(func():
		_play_sound(click_sound)
		_host_modal_layer.visible = false)
	act_hb.add_child(cancel_btn)


func _open_host_modal() -> void :
	if _host_modal_layer == null:
		Net.host_lobby()
		return
	var default_mode := EOSManager.NetMode.ONLINE_EOS if (EOSManager and EOSManager.is_eos_plugin_installed() and EOSManager.is_eos_configured()) else EOSManager.NetMode.LAN
	_select_host_mode(default_mode)
	if _host_pass_input:
		_host_pass_input.text = ""
	if _host_err_label:
		_host_err_label.visible = false
	_host_modal_layer.visible = true


func _select_host_mode(mode: int) -> void :
	_host_selected_mode = mode
	var on_col := Color(0.97, 0.73, 0.08, 1.0)
	var off_col := Color(0.75, 0.78, 0.82, 0.85)
	if _host_mode_eos_btn:
		_host_mode_eos_btn.add_theme_color_override("font_color", on_col if mode == EOSManager.NetMode.ONLINE_EOS else off_col)
	if _host_mode_lan_btn:
		_host_mode_lan_btn.add_theme_color_override("font_color", on_col if mode == EOSManager.NetMode.LAN else off_col)
	if _host_eos_opts_box:
		_host_eos_opts_box.visible = (mode == EOSManager.NetMode.ONLINE_EOS)


func _on_confirm_host_pressed() -> void :
	_play_sound(click_sound)
	var raw_room := _host_room_input.text.strip_edges() if _host_room_input else ""
	var final_room := ""
	if raw_room == "":
		var nick: String = String(Net.transport.local_name()) if (Net.transport and Net.transport.has_method("local_name")) else "Worker"
		final_room = TextSanitizer.sanitize_fallback("Partie de " + nick, "Partie Coop")
	else:
		var res := TextSanitizer.validate(raw_room, false)
		if not bool(res["ok"]):
			if _host_err_label:
				_host_err_label.text = "Nom de partie invalide ou interdit."
				_host_err_label.visible = true
			return
		final_room = String(res["clean"])

	if _host_selected_mode == EOSManager.NetMode.ONLINE_EOS:
		if not EOSManager or not EOSManager.is_eos_plugin_installed() or not EOSManager.is_eos_configured():
			if _host_err_label:
				_host_err_label.text = "EOSG non configuré — utilisez LAN ou ajoutez vos clés Epic."
				_host_err_label.visible = true
			return
		var raw_pass := _host_pass_input.text.strip_edges() if _host_pass_input else ""
		if raw_pass != "":
			if raw_pass.length() < 4 or raw_pass.length() > 12:
				if _host_err_label:
					_host_err_label.text = "Mot de passe : 4 à 12 caractères."
					_host_err_label.visible = true
				return
		_host_modal_layer.visible = false
		Net.host_online(final_room, raw_pass)
	else:
		_host_modal_layer.visible = false
		Net.host_lan_named(final_room)


func _on_join_code_pressed() -> void :
	_play_sound(click_sound)
	var code := _online_code_input.text.strip_edges().to_upper() if _online_code_input else ""
	if code.length() < 4:
		return
	if _online_scan_label:
		_online_scan_label.text = "Connexion au salon [%s]..." % code
		_online_scan_label.visible = true
	_save_last_coop_session("eos", code, "", 0, code)
	Net.search_online_lobbies(code, true)


func _save_last_coop_session(mode: String, code: String, ip: String, port: int, room_name: String) -> void :
	var cfg := ConfigFile.new()
	cfg.set_value("last", "mode", mode)
	cfg.set_value("last", "code", code)
	cfg.set_value("last", "ip", ip)
	cfg.set_value("last", "port", port)
	cfg.set_value("last", "name", room_name)
	cfg.set_value("last", "ts", int(Time.get_unix_time_from_system()))
	cfg.save(LAST_COOP_PATH)


func _load_last_coop_session() -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(LAST_COOP_PATH) != OK:
		return {}
	var ts := int(cfg.get_value("last", "ts", 0))
	if int(Time.get_unix_time_from_system()) - ts > 21600:
		return {}
	var mode := String(cfg.get_value("last", "mode", ""))
	if mode != "eos" and mode != "lan":
		return {}
	return {
		"mode": mode,
		"code": String(cfg.get_value("last", "code", "")),
		"ip": String(cfg.get_value("last", "ip", "")),
		"port": int(cfg.get_value("last", "port", 7777)),
		"name": String(cfg.get_value("last", "name", "")),
	}


func _update_quick_rejoin_btn(active: bool) -> void :
	if _quick_rejoin_btn == null:
		return
	if active:
		_quick_rejoin_btn.visible = false
		return
	var info := _load_last_coop_session()
	if info.is_empty():
		_quick_rejoin_btn.visible = false
		return
	var label_name := String(info.get("name", ""))
	if label_name == "":
		label_name = String(info.get("code", "")) if String(info.get("mode", "")) == "eos" else String(info.get("ip", ""))
	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	var fmt := String(REJOIN_LAST_I18N.get(loc, "Rejoin Last Game: %s"))
	_quick_rejoin_btn.text = fmt % label_name
	_quick_rejoin_btn.visible = true


func _on_quick_rejoin_pressed() -> void :
	_play_sound(click_sound)
	var info := _load_last_coop_session()
	if info.is_empty():
		return
	if String(info.get("mode", "")) == "eos":
		var code := String(info.get("code", "")).strip_edges().to_upper()
		if code != "":
			if _online_scan_label:
				_online_scan_label.text = "Connexion au salon [%s]..." % code
				_online_scan_label.visible = true
			Net.search_online_lobbies(code, true)
	elif String(info.get("mode", "")) == "lan":
		var ip := String(info.get("ip", "")).strip_edges()
		if ip != "":
			Net.join_lan(ip, int(info.get("port", 7777)))


func _on_online_lobbies_updated(lobbies: Array) -> void :
	if _online_refresh_btn:
		_online_refresh_btn.text = LocalizationManager.tr_ui("EOS_REFRESH") if LocalizationManager else "Refresh"
	if _browser_title_lbl:
		var base_t := LocalizationManager.tr_ui("EOS_BROWSER_TITLE") if LocalizationManager else "AVAILABLE GAMES (ONLINE & LAN)"
		var lan_cnt: int = _lan_discovery.get_lobbies().size() if _lan_discovery else 0
		var tot_cnt: int = lobbies.size() + lan_cnt
		_browser_title_lbl.text = "%s (%d)" % [base_t, tot_cnt] if tot_cnt > 0 else base_t
	if _online_games_box == null:
		return
	for c in _online_games_box.get_children():
		c.queue_free()
	if Net.is_active():
		if _online_scan_label:
			_online_scan_label.visible = false
		return
	if _online_scan_label:
		if lobbies.is_empty():
			_online_scan_label.text = LocalizationManager.tr_ui("EOS_NO_LOBBIES") if LocalizationManager else "No active online lobbies right now."
			_online_scan_label.visible = visible
		else:
			_online_scan_label.visible = false
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	var btn_theme: Theme = load("res://assets/main_menu.tres")
	if _lock_icon_tex == null:
		_lock_icon_tex = _make_lock_icon()
	var lbl_ingame := LocalizationManager.tr_ui("EOS_STATUS_INGAME") if LocalizationManager else "IN GAME"
	var lbl_lobby := LocalizationManager.tr_ui("EOS_STATUS_LOBBY") if LocalizationManager else "WAITING"
	for info in lobbies:
		var is_locked: bool = bool(info.get("locked", false))
		var in_game: bool = bool(info.get("in_game", false))
		var st_tag := lbl_ingame if in_game else lbl_lobby
		var r_name := String(info.get("name", "Co-op"))
		var p_cnt := int(info.get("players", 1))
		var p_max := int(info.get("max_players", 4))
		var btn := Button.new()
		btn.text = "%s   •   %d/%d   •   %s" % [r_name, p_cnt, p_max, st_tag]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 66)
		if is_locked and _lock_icon_tex != null:
			btn.icon = _lock_icon_tex
			btn.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28, 1.0))
		else:
			btn.add_theme_color_override("font_color", Color(0.95, 0.96, 0.98, 1.0))
		if pixel_font: btn.add_theme_font_override("font", pixel_font)
		btn.add_theme_font_size_override("font_size", 20)
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(0.11, 0.125, 0.16, 0.94)
		card_sb.border_color = Color(1.0, 0.82, 0.18, 0.85) if is_locked else Color(0.32, 0.86, 1.0, 0.72)
		card_sb.set_border_width_all(2)
		card_sb.set_corner_radius_all(5)
		card_sb.content_margin_left = 16.0
		card_sb.content_margin_right = 16.0
		card_sb.content_margin_top = 10.0
		card_sb.content_margin_bottom = 10.0
		var card_h := card_sb.duplicate() as StyleBoxFlat
		card_h.bg_color = Color(0.17, 0.19, 0.25, 0.98)
		card_h.border_color = Color(0.97, 0.73, 0.08, 1.0)
		btn.add_theme_stylebox_override("normal", card_sb)
		btn.add_theme_stylebox_override("hover", card_h)
		btn.add_theme_stylebox_override("pressed", card_h)
		btn.add_theme_stylebox_override("focus", card_h)
		var info_copy: Dictionary = info.duplicate(true)
		var lid := String(info.get("lobby_id", ""))
		btn.pressed.connect(func():
			_play_sound(click_sound)
			if is_locked:
				_open_password_modal(info_copy)
			else:
				btn.disabled = true
				btn.text = "..."
				Net.join_online_lobby(lid)
				get_tree().create_timer(2.2).timeout.connect(func():
					if is_instance_valid(btn):
						btn.disabled = false))
		btn.mouse_entered.connect(_play_sound.bind(hover_sound))
		_online_games_box.add_child(btn)


func _make_lock_icon() -> ImageTexture:
	# Icône cadenas pixel-art 16x16 (jaune/or P.I.T.T.)
	var rows := [
		"................",
		".....XXXXXX.....",
		"....XX....XX....",
		"...XX......XX...",
		"...XX......XX...",
		"...XX......XX...",
		"..XXXXXXXXXXXX..",
		"..XXXXXXXXXXXX..",
		"..XXXXX..XXXXX..",
		"..XXXX....XXXX..",
		"..XXXXX..XXXXX..",
		"..XXXXX..XXXXX..",
		"..XXXXXXXXXXXX..",
		"..XXXXXXXXXXXX..",
		"...XXXXXXXXXX...",
		"................",
	]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var col := Color(1.0, 0.82, 0.16, 1.0)
	for y in range(16):
		var line: String = rows[y]
		for x in range(16):
			if line[x] == "X":
				img.set_pixel(x, y, col)
	img.resize(28, 28, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


func _build_password_modal(pixel_font: FontFile, btn_theme: Theme) -> void :
	_pass_modal_layer = CanvasLayer.new()
	_pass_modal_layer.layer = 124
	_pass_modal_layer.visible = false
	add_child(_pass_modal_layer)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.80)
	_pass_modal_layer.add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -340
	panel.offset_right = 340
	panel.offset_top = -170
	panel.offset_bottom = 170
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.11, 0.98)
	sb.border_color = Color(1.0, 0.82, 0.16, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", sb)
	_pass_modal_layer.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)

	_pass_modal_title = Label.new()
	_pass_modal_title.text = "PARTIE PROTÉGÉE PAR MOT DE PASSE"
	_pass_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: _pass_modal_title.add_theme_font_override("font", pixel_font)
	_pass_modal_title.add_theme_font_size_override("font_size", 18)
	_pass_modal_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.16, 1.0))
	vb.add_child(_pass_modal_title)

	_pass_modal_input = LineEdit.new()
	_pass_modal_input.placeholder_text = LocalizationManager.tr_ui("EOS_PASS_HINT") if LocalizationManager else "Enter password..."
	_pass_modal_input.secret = true
	_pass_modal_input.max_length = 12
	_pass_modal_input.custom_minimum_size = Vector2(460, 52)
	_pass_modal_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: _pass_modal_input.add_theme_font_override("font", pixel_font)
	_pass_modal_input.add_theme_font_size_override("font_size", 22)
	_pass_modal_input.text_changed.connect(func(_t: String):
		if _pass_modal_err: _pass_modal_err.visible = false)
	_pass_modal_input.text_submitted.connect(func(_t: String): _on_confirm_password_pressed())
	vb.add_child(_pass_modal_input)

	_pass_modal_err = Label.new()
	_pass_modal_err.text = "Mot de passe incorrect !"
	_pass_modal_err.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: _pass_modal_err.add_theme_font_override("font", pixel_font)
	_pass_modal_err.add_theme_font_size_override("font_size", 15)
	_pass_modal_err.add_theme_color_override("font_color", Color(1.0, 0.28, 0.24, 1.0))
	_pass_modal_err.visible = false
	vb.add_child(_pass_modal_err)

	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 20)
	vb.add_child(hb)

	var ok_btn := Button.new()
	ok_btn.text = LocalizationManager.tr_ui("EOS_JOIN") if LocalizationManager else "Join"
	ok_btn.custom_minimum_size = Vector2(210, 52)
	if pixel_font: ok_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: ok_btn.theme = btn_theme
	ok_btn.add_theme_font_size_override("font_size", 17)
	ok_btn.add_theme_color_override("font_color", Color(0.20, 0.96, 0.48, 1.0))
	ok_btn.pressed.connect(_on_confirm_password_pressed)
	hb.add_child(ok_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = LocalizationManager.tr_ui("EOS_CANCEL_BTN") if LocalizationManager else "CANCEL"
	cancel_btn.custom_minimum_size = Vector2(180, 52)
	if pixel_font: cancel_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: cancel_btn.theme = btn_theme
	cancel_btn.add_theme_font_size_override("font_size", 17)
	cancel_btn.pressed.connect(func():
		_play_sound(click_sound)
		_pass_modal_layer.visible = false)
	hb.add_child(cancel_btn)


func _open_password_modal(info: Dictionary) -> void :
	_pass_pending_lobby = info
	if _pass_modal_title:
		_pass_modal_title.text = "MOT DE PASSE : %s" % String(info.get("name", "Partie EOS"))
	if _pass_modal_input:
		_pass_modal_input.text = ""
	if _pass_modal_err:
		_pass_modal_err.visible = false
	if _pass_modal_layer:
		_pass_modal_layer.visible = true
	if _pass_modal_input:
		_pass_modal_input.grab_focus.call_deferred()


func _on_confirm_password_pressed() -> void :
	_play_sound(click_sound)
	var entered := _pass_modal_input.text.strip_edges() if _pass_modal_input else ""
	var expected_hash := String(_pass_pending_lobby.get("pass_hash", ""))
	var entered_hash := ("PITT_PW:" + entered).sha256_text()
	if entered == "" or entered_hash != expected_hash:
		if _pass_modal_err:
			_pass_modal_err.text = LocalizationManager.tr_ui("EOS_PASS_WRONG") if LocalizationManager else "Wrong password!"
			_pass_modal_err.visible = true
		return
	var lid := String(_pass_pending_lobby.get("lobby_id", ""))
	_pass_modal_layer.visible = false
	if lid != "":
		Net.join_online_lobby(lid)


# ==============================================================================
# PANNEAU "JOUEURS BLOQUÉS" (user://blocked_players.json)
# ==============================================================================

func _build_blocked_modal(pixel_font: FontFile, btn_theme: Theme) -> void :
	_blocked_modal_layer = CanvasLayer.new()
	_blocked_modal_layer.layer = 122
	_blocked_modal_layer.visible = false
	add_child(_blocked_modal_layer)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.78)
	_blocked_modal_layer.add_child(bg)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -360
	panel.offset_right = 360
	panel.offset_top = -240
	panel.offset_bottom = 240
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.11, 0.97)
	sb.border_color = Color(0.97, 0.73, 0.08, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", sb)
	_blocked_modal_layer.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var title := Label.new()
	title.text = LocalizationManager.tr_ui("EOS_BLOCKED_TITLE") if LocalizationManager else "BLOCKED PLAYERS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font: title.add_theme_font_override("font", pixel_font)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.42, 0.30, 1.0))
	vb.add_child(title)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(0, 290)
	vb.add_child(sc)

	_blocked_rows_box = VBoxContainer.new()
	_blocked_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_blocked_rows_box.add_theme_constant_override("separation", 10)
	sc.add_child(_blocked_rows_box)

	var close_btn := Button.new()
	close_btn.text = LocalizationManager.tr_ui("EOS_CLOSE_BTN") if LocalizationManager else "CLOSE"
	close_btn.custom_minimum_size = Vector2(200, 50)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if pixel_font: close_btn.add_theme_font_override("font", pixel_font)
	if btn_theme: close_btn.theme = btn_theme
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(func():
		_play_sound(click_sound)
		_blocked_modal_layer.visible = false)
	vb.add_child(close_btn)


func _open_blocked_modal() -> void :
	_play_sound(click_sound)
	_rebuild_blocked_rows()
	if _blocked_modal_layer:
		_blocked_modal_layer.visible = true


func _rebuild_blocked_rows() -> void :
	if _blocked_rows_box == null or not EOSManager:
		return
	for c in _blocked_rows_box.get_children():
		c.queue_free()
	var pixel_font: FontFile = load("res://assets/PublicPixel-rv0pA.ttf")
	if EOSManager.blocked_players.is_empty():
		var empty := Label.new()
		empty.text = LocalizationManager.tr_ui("EOS_BLOCKED_EMPTY") if LocalizationManager else "No blocked players."
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if pixel_font: empty.add_theme_font_override("font", pixel_font)
		empty.add_theme_font_size_override("font_size", 16)
		_blocked_rows_box.add_child(empty)
	else:
		for entry in EOSManager.blocked_players:
			var hb := HBoxContainer.new()
			hb.add_theme_constant_override("separation", 12)
			var lbl := Label.new()
			lbl.text = "%s (%s)" % [String(entry.get("name", "Player")), String(entry.get("date", ""))]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if pixel_font: lbl.add_theme_font_override("font", pixel_font)
			lbl.add_theme_font_size_override("font_size", 15)
			hb.add_child(lbl)

			var unb := Button.new()
			unb.text = LocalizationManager.tr_ui("EOS_UNBLOCK") if LocalizationManager else "Unblock"
			unb.custom_minimum_size = Vector2(150, 42)
			if pixel_font: unb.add_theme_font_override("font", pixel_font)
			unb.add_theme_font_size_override("font_size", 14)
			var uid := String(entry.get("uid", ""))
			unb.pressed.connect(func():
				_play_sound(click_sound)
				EOSManager.unblock_player(uid))
			hb.add_child(unb)
			_blocked_rows_box.add_child(hb)
	if _blocked_open_btn:
		_blocked_open_btn.text = "Joueurs bloqués (%d)" % EOSManager.blocked_players.size()


func _on_locale_changed(_loc: String) -> void :
	if _browser_title_lbl:
		_browser_title_lbl.text = LocalizationManager.tr_ui("EOS_BROWSER_TITLE") if LocalizationManager else "AVAILABLE GAMES (ONLINE & LAN)"
	if _online_code_input:
		_online_code_input.placeholder_text = LocalizationManager.tr_ui("EOS_CODE_HINT") if LocalizationManager else "EOS Code (e.g. A7K9P2)"
	if _online_code_btn:
		_online_code_btn.text = LocalizationManager.tr_ui("EOS_JOIN") if LocalizationManager else "Join"
	if _online_refresh_btn:
		_online_refresh_btn.text = LocalizationManager.tr_ui("EOS_REFRESH") if LocalizationManager else "Refresh"
	_refresh()


func _on_kicked_notice(msg: String) -> void :
	if _status:
		_status.text = msg


func _on_eos_login_changed(logged_in: bool, status_msg: String) -> void :
	if not logged_in and _online_scan_label:
		_online_scan_label.text = status_msg
		_online_scan_label.visible = visible and not Net.is_active()
	_refresh()


func _on_invite_pressed() -> void :
	_play_sound(click_sound)
	Net.invite_friend()



func _on_play_pressed() -> void :
	play_requested.emit()



func _on_sandbox_pressed() -> void :
	sandbox_requested.emit()


func _buttons() -> Array[Button]:
	var out: Array[Button] = [_host, _invite, _play, _leave, _back]

	if _sandbox:
		out.append(_sandbox)

	if _rejoin:
		out.append(_rejoin)

	return out


func _focus_order() -> Array[Button]:
	var out: Array[Button] = []

	if _rejoin:
		out.append(_rejoin)

	out.append_array([_host, _play])

	if _sandbox:
		out.append(_sandbox)

	out.append_array([_invite, _leave, _back])
	return out


func _on_rejoin_pressed() -> void :
	_play_sound(click_sound)
	Net.rejoin()


func _on_leave_pressed() -> void :
	_play_sound(click_sound)
	Net.leave("left")


func _on_back_pressed() -> void :
	_play_sound(click_sound)
	back_requested.emit()


func _play_sound(stream: AudioStream) -> void :
	if stream:
		MenuManager.play_ui_sound(stream, 0.05)
