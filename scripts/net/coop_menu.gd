






















extends VBoxContainer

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


func _ready() -> void :
	visible = false
	_host.pressed.connect(_on_host_pressed)
	_invite.pressed.connect(_on_invite_pressed)
	_play.pressed.connect(_on_play_pressed)
	_leave.pressed.connect(_on_leave_pressed)
	_back.pressed.connect(_on_back_pressed)
	Net.lobby_state_changed.connect(_refresh)

	if _sandbox:
		_sandbox.pressed.connect(_on_sandbox_pressed)

	if _rejoin:
		_rejoin.pressed.connect(_on_rejoin_pressed)

	for b in _buttons():
		b.mouse_entered.connect(_play_sound.bind(hover_sound))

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
	_lan_nick_input.placeholder_text = LocalizationManager.tr_ui("LAN_NICK_HINT") if LocalizationManager else "Your LAN Nickname"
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
		if Net.transport and Net.transport.has_method("set_local_name"):
			Net.transport.call("set_local_name", t))
	add_child(_lan_nick_input)
	move_child(_lan_nick_input, _status.get_index() + 1)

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
		var ip_txt := "%s:24680" % Net.get_local_ip()
		DisplayServer.clipboard_set(ip_txt)
		_play_sound(click_sound)
		if _lan_copy_btn and LocalizationManager:
			_lan_copy_btn.text = LocalizationManager.tr_ui("LAN_IP_COPIED"))
	_lan_copy_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	_lan_ip_box.add_child(_lan_copy_btn)

	add_child(_lan_ip_box)
	move_child(_lan_ip_box, _status.get_index() + 1)

	_lan_scan_label = Label.new()
	_lan_scan_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_lan_scan_label.add_theme_font_override("font", pixel_font)
	_lan_scan_label.add_theme_font_size_override("font_size", 20)
	_lan_scan_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.22, 0.90))
	_lan_scan_label.text = LocalizationManager.tr_ui("LAN_SCANNING") if LocalizationManager else "Scanning Wi-Fi for LAN games..."
	_lan_scan_label.visible = false
	add_child(_lan_scan_label)
	move_child(_lan_scan_label, _host.get_index() + 1)

	_lan_games_box = VBoxContainer.new()
	_lan_games_box.add_theme_constant_override("separation", 12)
	add_child(_lan_games_box)
	move_child(_lan_games_box, _lan_scan_label.get_index() + 1)

	_lan_manual_box = HBoxContainer.new()
	_lan_manual_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_lan_manual_box.add_theme_constant_override("separation", 14)

	_lan_ip_input = LineEdit.new()
	_lan_ip_input.placeholder_text = LocalizationManager.tr_ui("LAN_IP_HINT") if LocalizationManager else "Wi-Fi IP (e.g. 192.168.1.42)"
	_lan_ip_input.custom_minimum_size = Vector2(360, 56)
	_lan_ip_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if pixel_font:
		_lan_ip_input.add_theme_font_override("font", pixel_font)
	_lan_ip_input.add_theme_font_size_override("font_size", 22)
	_lan_ip_input.text_submitted.connect( func(_t: String): _on_manual_join_pressed())
	_lan_manual_box.add_child(_lan_ip_input)

	_lan_join_btn = Button.new()
	_lan_join_btn.text = LocalizationManager.tr_ui("LAN_JOIN_IP") if LocalizationManager else "Join IP"
	_lan_join_btn.custom_minimum_size = Vector2(220, 56)
	if pixel_font:
		_lan_join_btn.add_theme_font_override("font", pixel_font)
	if btn_theme:
		_lan_join_btn.theme = btn_theme
	_lan_join_btn.add_theme_font_size_override("font_size", 22)
	_lan_join_btn.pressed.connect(_on_manual_join_pressed)
	_lan_join_btn.mouse_entered.connect(_play_sound.bind(hover_sound))
	_lan_manual_box.add_child(_lan_join_btn)

	add_child(_lan_manual_box)
	move_child(_lan_manual_box, _lan_games_box.get_index() + 1)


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
		btn.pressed.connect( func():
			_play_sound(click_sound)
			Net.join_lan(target_ip, target_port))
		btn.mouse_entered.connect(_play_sound.bind(hover_sound))
		_lan_games_box.add_child(btn)






func open() -> void :
	visible = true
	_refresh()

	if InputManager.using_gamepad:
		grab_default_focus.call_deferred()


func close() -> void :
	visible = false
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

	_status.text = status

	if _lan_nick_input and LocalizationManager:
		_lan_nick_input.placeholder_text = LocalizationManager.tr_ui("LAN_NICK_HINT")
	if _lan_ip_box:
		_lan_ip_box.visible = host
	if _lan_ip_label and host:
		var ip_fmt: String = LocalizationManager.tr_ui("LAN_IP_LABEL") if LocalizationManager else "Wi-Fi LAN IP: %s:24680"
		_lan_ip_label.text = ip_fmt % Net.get_local_ip()
	if _lan_copy_btn and LocalizationManager:
		_lan_copy_btn.text = LocalizationManager.tr_ui("LAN_COPY_IP")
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
	Net.host_lobby()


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
