











extends VBoxContainer

@export var font_size: = 18
@export var swatch_size: = 14.0
@export var click_sound: AudioStream
@export var hover_sound: AudioStream

const REFRESH_S: = 0.5
const KICK_CONFIRM_S: = 3.0
const DIM: = Color(0.75, 0.75, 0.75)

var _rows: VBoxContainer = null
var _ids: Array = []
var _accum: = 0.0
var _armed: Dictionary = {}
var _armed_block: Dictionary = {}

# En-tête partie + Contrôles vocaux EOS (Menu Pause -> Joueurs)
var _header_lbl: Label = null
var _copy_code_btn: Button = null
var _voice_box: VBoxContainer = null
var _voice_mode_dd: OptionButton = null
var _ptt_rebind_btn: Button = null
var _local_mute_btn: Button = null
var _mic_select_dd: OptionButton = null
var _listening_ptt: bool = false


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Retire la limite custom_maximum_size=(800,140) de pause_menu.tscn qui écrasait la liste des joueurs !
	set("custom_maximum_size", Vector2.ZERO)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(720, 360)
	_rows = get_node_or_null("Rows") as VBoxContainer

	if _rows == null:
		_rows = VBoxContainer.new()
		_rows.name = "Rows"
		add_child(_rows)

	# Enveloppe _rows dans un ScrollContainer tactile avec hauteur minimale garantie
	var sc := ScrollContainer.new()
	sc.name = "PlayersScroll"
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.custom_minimum_size = Vector2(0, 220)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	sc.clip_contents = true
	add_child(sc)
	_rows.reparent(sc)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 12)

	_build_voice_and_header_ui()
	Net.lobby_state_changed.connect(_refresh)
	if EOSManager:
		if not EOSManager.voice_state_changed.is_connected(_refresh_voice_ui):
			EOSManager.voice_state_changed.connect(_refresh_voice_ui)
		if not EOSManager.audio_devices_refreshed.is_connected(_on_audio_devices_refreshed):
			EOSManager.audio_devices_refreshed.connect(_on_audio_devices_refreshed)
	visibility_changed.connect(_refresh)
	_refresh()


func _build_voice_and_header_ui() -> void :
	add_theme_constant_override("separation", 10)
	var hdr_hb := HBoxContainer.new()
	hdr_hb.name = "RoomHeaderRow"
	hdr_hb.add_theme_constant_override("separation", 12)
	add_child(hdr_hb)
	move_child(hdr_hb, 0)

	_header_lbl = Label.new()
	_header_lbl.name = "RoomHeader"
	_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_lbl.add_theme_font_size_override("font_size", font_size)
	_header_lbl.add_theme_color_override("font_color", Color(0.97, 0.73, 0.08, 1.0))
	hdr_hb.add_child(_header_lbl)

	_copy_code_btn = Button.new()
	_copy_code_btn.name = "CopyCodeBtn"
	_copy_code_btn.text = LocalizationManager.tr_ui("EOS_COPY_CODE") if LocalizationManager else "Copy Code"
	_copy_code_btn.custom_minimum_size = Vector2(140, 44)
	_copy_code_btn.add_theme_font_size_override("font_size", max(14, font_size - 2))
	_copy_code_btn.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0, 1.0))
	_copy_code_btn.visible = false
	_copy_code_btn.pressed.connect(func():
		_play(click_sound)
		if EOSManager and EOSManager.current_room_code != "":
			DisplayServer.clipboard_set(EOSManager.current_room_code)
			_copy_code_btn.text = LocalizationManager.tr_ui("LAN_IP_COPIED") if LocalizationManager else "Copied!")
	hdr_hb.add_child(_copy_code_btn)

	_voice_box = VBoxContainer.new()
	_voice_box.name = "VoiceControls"
	_voice_box.add_theme_constant_override("separation", 8)
	_voice_box.visible = false
	add_child(_voice_box)
	move_child(_voice_box, 1)

	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 10)
	_voice_box.add_child(r1)

	_voice_mode_dd = OptionButton.new()
	_voice_mode_dd.custom_minimum_size = Vector2(190, 44)
	_voice_mode_dd.add_theme_font_size_override("font_size", max(14, font_size - 2))
	_voice_mode_dd.add_item(LocalizationManager.tr_ui("EOS_VOICE_CONT") if LocalizationManager else "Voice: Continuous", 0)
	_voice_mode_dd.add_item(LocalizationManager.tr_ui("EOS_VOICE_PTT") if LocalizationManager else "Voice: Push-to-Talk", 1)
	_voice_mode_dd.item_selected.connect(func(idx: int):
		_play(click_sound)
		if EOSManager:
			EOSManager.set_voice_mode(idx)
		_refresh_voice_ui())
	r1.add_child(_voice_mode_dd)

	_local_mute_btn = Button.new()
	_local_mute_btn.custom_minimum_size = Vector2(135, 44)
	_local_mute_btn.add_theme_font_size_override("font_size", max(14, font_size - 2))
	_local_mute_btn.pressed.connect(func():
		_play(click_sound)
		if EOSManager:
			EOSManager.toggle_local_mute()
		_refresh_voice_ui())
	r1.add_child(_local_mute_btn)

	_ptt_rebind_btn = Button.new()
	_ptt_rebind_btn.custom_minimum_size = Vector2(150, 44)
	_ptt_rebind_btn.add_theme_font_size_override("font_size", max(14, font_size - 2))
	_ptt_rebind_btn.pressed.connect(func():
		_play(click_sound)
		_listening_ptt = true
		_ptt_rebind_btn.text = LocalizationManager.tr_ui("EOS_PTT_PRESS") if LocalizationManager else "Press a button...")
	r1.add_child(_ptt_rebind_btn)

	_mic_select_dd = OptionButton.new()
	_mic_select_dd.custom_minimum_size = Vector2(280, 44)
	_mic_select_dd.add_theme_font_size_override("font_size", max(13, font_size - 3))
	_mic_select_dd.item_selected.connect(func(idx: int):
		_play(click_sound)
		if EOSManager and idx >= 0 and idx < EOSManager.available_input_devices.size():
			EOSManager.select_input_device(String(EOSManager.available_input_devices[idx]["id"])))
	_voice_box.add_child(_mic_select_dd)


func _input(event: InputEvent) -> void :
	if not _listening_ptt or not is_visible_in_tree():
		return
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		if EOSManager:
			EOSManager.rebind_ptt_event(event)
		_listening_ptt = false
		_refresh_voice_ui()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode != KEY_ESCAPE:
			if EOSManager:
				EOSManager.rebind_ptt_event(event)
		_listening_ptt = false
		_refresh_voice_ui()
		get_viewport().set_input_as_handled()


func _on_audio_devices_refreshed(_devs: Array) -> void :
	_refresh_voice_ui()


func _refresh_voice_ui() -> void :
	if _voice_box == null or not EOSManager:
		return
	var is_online := EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS and Net.is_active()
	_voice_box.visible = is_online
	if not is_online:
		return
	if _voice_mode_dd:
		_voice_mode_dd.set_item_text(0, LocalizationManager.tr_ui("EOS_VOICE_CONT") if LocalizationManager else "Voice: Continuous")
		_voice_mode_dd.set_item_text(1, LocalizationManager.tr_ui("EOS_VOICE_PTT") if LocalizationManager else "Voice: Push-to-Talk")
		_voice_mode_dd.select(clampi(EOSManager.voice_mode, 0, 1))
	if _local_mute_btn:
		_local_mute_btn.text = (LocalizationManager.tr_ui("EOS_MIC_OFF") if LocalizationManager else "Mic: MUTED") if EOSManager.local_mic_muted else (LocalizationManager.tr_ui("EOS_MIC_ON") if LocalizationManager else "Mic: ON")
		_local_mute_btn.add_theme_color_override("font_color", Color(1.0, 0.35, 0.30, 1.0) if EOSManager.local_mic_muted else Color(0.25, 0.95, 0.50, 1.0))
	if _ptt_rebind_btn:
		_ptt_rebind_btn.visible = (EOSManager.voice_mode == EOSManager.VoiceMode.PUSH_TO_TALK)
		if not _listening_ptt:
			var ptt_lbl := LocalizationManager.tr_ui("EOS_PTT_KEY") if LocalizationManager else "PTT Button: "
			_ptt_rebind_btn.text = ptt_lbl + EOSManager.get_ptt_binding_label()
	if _mic_select_dd:
		_mic_select_dd.clear()
		var sel_i := 0
		for i in range(EOSManager.available_input_devices.size()):
			var d: Dictionary = EOSManager.available_input_devices[i]
			_mic_select_dd.add_item("Micro: " + String(d.get("name", "Default")), i)
			if String(d.get("id", "")) == EOSManager.selected_input_device_id:
				sel_i = i
		if _mic_select_dd.item_count > 0:
			_mic_select_dd.select(sel_i)


func _process(delta: float) -> void :
	_accum += delta

	if _accum >= REFRESH_S:
		_accum = 0.0
		_refresh()


func _refresh() -> void :
	if not is_node_ready():
		return

	var list: = Net.players()
	if list.is_empty() and Net.is_active():
		var local_nm := String(Net.transport.local_name()) if (Net.transport and Net.transport.has_method("local_name")) else "Host"
		list.append({"id": 0, "slot": Net.local_slot, "name": local_nm, "host": Net.is_host(), "me": true, "rtt": -1.0, "joining": false})
	visible = Net.is_active()

	if not is_visible_in_tree():
		return

	if _header_lbl:
		var is_eos := EOSManager != null and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS
		var mode_tag := "EOS" if is_eos else "LAN"
		var rname := EOSManager.current_room_name if (EOSManager and EOSManager.current_room_name != "") else "Co-op"
		var code_suffix := (" | " + EOSManager.current_room_code) if (is_eos and EOSManager.current_room_code != "") else ""
		_header_lbl.text = "%s [%s] (%d/4)%s" % [rname, mode_tag, list.size(), code_suffix]
	if _copy_code_btn:
		var show_cp := EOSManager != null and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS and EOSManager.current_room_code != ""
		_copy_code_btn.visible = show_cp
		if show_cp and _copy_code_btn.text != (LocalizationManager.tr_ui("LAN_IP_COPIED") if LocalizationManager else "Copied!"):
			_copy_code_btn.text = LocalizationManager.tr_ui("EOS_COPY_CODE") if LocalizationManager else "Copy Code"
	_refresh_voice_ui()

	var ids: Array = []

	for p in list:
		ids.append(int(p["id"]))

	if ids != _ids:
		_rebuild(list)
		_ids = ids

	for i in list.size():
		_fill(_rows.get_child(i), list[i])


func _rebuild(list: Array) -> void :
	for child in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()

	for p in list:
		var row: = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var swatch: = ColorRect.new()
		swatch.name = "Swatch"
		swatch.custom_minimum_size = Vector2(swatch_size, swatch_size)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(swatch)

		row.add_child(_label("Name", true))
		row.add_child(_label("Voice", false))
		row.add_child(_label("Tag", false))
		row.add_child(_label("Ping", false))

		var mute_btn := Button.new()
		mute_btn.name = "Mute"
		mute_btn.custom_minimum_size = Vector2(74, 44)
		mute_btn.focus_mode = Control.FOCUS_ALL
		mute_btn.add_theme_font_size_override("font_size", max(14, font_size - 2))
		mute_btn.pressed.connect(_on_toggle_mute.bind(int(p["id"])))
		row.add_child(mute_btn)

		var vol_sl := HSlider.new()
		vol_sl.name = "Vol"
		vol_sl.min_value = 0.0
		vol_sl.max_value = 100.0
		vol_sl.step = 5.0
		vol_sl.value = 100.0
		vol_sl.custom_minimum_size = Vector2(115.0, 38.0)
		vol_sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		vol_sl.value_changed.connect(_on_vol_changed.bind(int(p["id"])))
		row.add_child(vol_sl)

		var kick: = Button.new()
		kick.name = "Kick"
		kick.custom_minimum_size = Vector2(76, 44)
		kick.focus_mode = Control.FOCUS_ALL
		kick.add_theme_font_size_override("font_size", max(14, font_size - 1))
		kick.pressed.connect(_on_kick.bind(int(p["id"]), kick))
		kick.mouse_entered.connect(_play.bind(hover_sound))
		row.add_child(kick)

		var blk := Button.new()
		blk.name = "Block"
		blk.custom_minimum_size = Vector2(88, 44)
		blk.focus_mode = Control.FOCUS_ALL
		blk.add_theme_font_size_override("font_size", max(14, font_size - 1))
		blk.add_theme_color_override("font_color", Color(1.0, 0.35, 0.28, 1.0))
		blk.pressed.connect(_on_block.bind(int(p["id"]), blk))
		blk.mouse_entered.connect(_play.bind(hover_sound))
		row.add_child(blk)

		_rows.add_child(row)


func _label(node_name: String, expand: bool) -> Label:
	var l: = Label.new()
	l.name = node_name
	l.add_theme_font_size_override("font_size", font_size)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	if expand:
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.custom_minimum_size.x = 120.0

	return l


func _fill(row: Node, p: Dictionary) -> void :
	var color: = Net.slot_color(int(p["slot"]))
	(row.get_node("Swatch") as ColorRect).color = color

	var name_label: = row.get_node("Name") as Label
	name_label.text = String(p["name"])
	name_label.add_theme_color_override("font_color", color)

	var tags: = PackedStringArray()

	if bool(p["host"]):
		tags.append(tr("COOP_PLAYER_HOST"))

	if bool(p["me"]):
		tags.append(tr("COOP_PLAYER_YOU"))

	var tag: = row.get_node("Tag") as Label
	tag.text = ", ".join(tags)
	tag.add_theme_color_override("font_color", DIM)

	var ping: = row.get_node("Ping") as Label
	var rtt: = float(p["rtt"])
	ping.add_theme_color_override("font_color", DIM)

	if bool(p["joining"]):
		ping.text = tr("COOP_PLAYER_JOINING")
	elif rtt > 0.0:
		ping.text = "%d ms" % roundi(rtt)
	else:
		ping.text = ""

	var id: = int(p["id"])
	var is_me: bool = bool(p["me"])
	var is_online: bool = EOSManager != null and EOSManager.current_mode == EOSManager.NetMode.ONLINE_EOS
	var uid: String = EOSManager.get_peer_uid(id) if EOSManager else ""

	var voice_lbl := row.get_node_or_null("Voice") as Label
	if voice_lbl:
		var speaking: bool = is_online and EOSManager != null and (EOSManager.is_transmitting_voice() if is_me else EOSManager.is_participant_speaking(uid))
		voice_lbl.text = "[VOIX]" if speaking else ""
		voice_lbl.add_theme_color_override("font_color", Color(0.22, 0.96, 0.48, 1.0))

	var mute_btn := row.get_node_or_null("Mute") as Button
	var vol_sl := row.get_node_or_null("Vol") as HSlider
	var show_remote_voice: bool = is_online and not is_me and id != 0
	if mute_btn:
		mute_btn.visible = show_remote_voice
		if show_remote_voice and EOSManager:
			var m := EOSManager.is_participant_muted(uid)
			mute_btn.text = "Unmute" if m else "Mute"
	if vol_sl:
		vol_sl.visible = show_remote_voice
		if show_remote_voice and EOSManager:
			vol_sl.set_value_no_signal(round(EOSManager.get_participant_volume(uid) * 100.0))

	var kick: = row.get_node("Kick") as Button
	kick.visible = Net.is_host() and id != 0 and not is_me

	if kick.visible:
		var armed: = _armed.has(id) and Time.get_ticks_msec() - int(_armed[id]) < KICK_CONFIRM_S * 1000.0
		kick.text = tr("COOP_KICK_CONFIRM") if armed else "Virer"

		if not armed:
			_armed.erase(id)

	var blk := row.get_node_or_null("Block") as Button
	if blk:
		blk.visible = Net.is_host() and id != 0 and not is_me
		if blk.visible:
			var armed_b: bool = _armed_block.has(id) and Time.get_ticks_msec() - int(_armed_block[id]) < KICK_CONFIRM_S * 1000.0
			blk.text = "Confirmer?" if armed_b else "Bloquer"
			if not armed_b:
				_armed_block.erase(id)



func _on_kick(id: int, button: Button) -> void :
	_play(click_sound)
	var now: = Time.get_ticks_msec()

	if _armed.has(id) and now - int(_armed[id]) < KICK_CONFIRM_S * 1000.0:
		_armed.erase(id)
		Net.kick(id)
		_refresh.call_deferred()
		return

	_armed[id] = now
	button.text = tr("COOP_KICK_CONFIRM")


func _on_block(id: int, button: Button) -> void :
	_play(click_sound)
	var now := Time.get_ticks_msec()
	if _armed_block.has(id) and now - int(_armed_block[id]) < KICK_CONFIRM_S * 1000.0:
		_armed_block.erase(id)
		Net.block_and_kick(id)
		_refresh.call_deferred()
		return
	_armed_block[id] = now
	button.text = "Confirmer?"


func _on_toggle_mute(id: int) -> void :
	_play(click_sound)
	if EOSManager:
		var uid := EOSManager.get_peer_uid(id)
		EOSManager.set_participant_muted(uid, not EOSManager.is_participant_muted(uid))
		_refresh()


func _on_vol_changed(val: float, id: int) -> void :
	if EOSManager:
		EOSManager.set_participant_volume(EOSManager.get_peer_uid(id), val / 100.0)


func _play(stream: AudioStream) -> void :
	if stream:
		MenuManager.play_ui_sound(stream, 0.05)
