extends CanvasLayer

@export var hover_sound: AudioStream
@export var click_sound: AudioStream
@onready var language_dropdown: OptionButton = $Background / MenuContainer / MenuButtons / HBoxContainer / LanguageOption

var ui_audio_player: = AudioStreamPlayer.new()


func _ready():
	add_child(ui_audio_player)
	ui_audio_player.bus = "UI"
	ui_audio_player.volume_db = -8
	add_to_group("OptionMenu")
	MenuManager.settings_changed.connect(_on_settings_changed)
	_apply_current_settings()
	_setup_language_dropdown()
	hide()
	MenuManager.register_scaled_menu($Background)


func _on_controls_pressed():
	_play_ui_sound(click_sound)
	MenuManager.open_keybinding_menu()


func _on_visuals_pressed():
	_play_ui_sound(click_sound)
	MenuManager.open_visuals_menu()


func _on_audio_pressed():
	_play_ui_sound(click_sound)
	MenuManager.open_audio_menu()


func _on_return_pressed():
	_play_ui_sound(click_sound)
	MenuManager.go_back()


func _on_settings_changed():
	_apply_current_settings()


func _apply_current_settings():


	pass


func _play_ui_sound(stream: AudioStream, pitch_variation: float = 0.05):
	MenuManager.play_ui_sound(stream, pitch_variation)


func _on_mouse_entered() -> void :
	_play_ui_sound(hover_sound)


func _unhandled_input(event: InputEvent) -> void :
	if MenuManager.current_menu == self and (event.is_action_pressed("esc") or event.is_action_pressed("ui_cancel")):
		_on_return_pressed()
		get_viewport().set_input_as_handled()


func _setup_language_dropdown():
	language_dropdown.clear()
	var names = ["English", "Français", "中文", "Español", "Polski", "Русский", "Deutsch", "Português", "日本語", "한국어"]

	for i in LocalizationManager.SUPPORTED_LOCALES.size():
		language_dropdown.add_item(names[i], i)

	var _cur_loc := LocalizationManager.get_locale().to_lower()
	var idx = LocalizationManager.SUPPORTED_LOCALES.find(_cur_loc)
	if idx < 0:
		idx = LocalizationManager.SUPPORTED_LOCALES.find(_cur_loc.split("_")[0])

	if idx >= 0:
		language_dropdown.select(idx)

	language_dropdown.item_selected.connect(_on_language_changed)
	language_dropdown.get_popup().popup_hide.connect(_on_dropdown_closed.bind(language_dropdown))


func _on_dropdown_closed(dropdown: OptionButton):
	if InputManager.using_gamepad and is_instance_valid(dropdown):
		dropdown.grab_focus.call_deferred()


func _on_language_changed(index: int):
	LocalizationManager.set_locale(LocalizationManager.SUPPORTED_LOCALES[index])

	var upgrade_ui = get_tree().get_first_node_in_group("UpgradeUI")

	if upgrade_ui:
		upgrade_ui.update_ui()
