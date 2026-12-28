extends CanvasLayer

# Standalone Launcher / Installer Boot Screen for Project P.I.T.T. (Android)
# - If user://game_data/projectpitt.pck is already installed & valid: mounts it immediately
#   (replace_files = false so Android compatibility patches stay on top) and launches the game
#   without ever displaying the installer UI.
# - Otherwise: displays the exact Main Menu 3D background + font/styling with:
#     * Load Game Data (.zip) [Android SAF picker + async extraction + progress %]
#     * Language Selector (all 10 game languages, auto-detected from OS, saved to game config)
#     * Quit
# - After extraction: offers to delete the source .zip (Yes / No), then launches immediately.

const PCK_PATH := "user://game_data/projectpitt.pck"
const PCK_MIN_BYTES := 50 * 1024 * 1024 # 50 MB minimum sanity check
const ZIP_CMD_PATH := "user://pitt_zip_cmd.txt"
const ZIP_STATUS_PATH := "user://pitt_zip_status.txt"
const SPLASH_SCENE := "res://scenes/splash_screen.tscn"

const PIXEL_FONT: FontFile = preload("res://launcher/PublicPixel-rv0pA.ttf")
const TITLE_FONT: FontFile = preload("res://launcher/GravityBold8.ttf")
const PITT_YELLOW := Color(0.96862745, 0.7294118, 0.078431375, 1.0)
const PANEL_BG := Color(0.03, 0.03, 0.04, 0.86)

const I18N := {
	"en": {
		"SUBTITLE": "ANDROID LAUNCHER — STEAM DATA REQUIRED",
		"LOAD_BTN": "Load Game Data (.zip / .rar)",
		"LANG_LBL": "Language",
		"QUIT_BTN": "Quit",
		"CREATOR": "Creator : Wazakael",
		"PICKING": "Select your Project P.I.T.T. Steam .zip or .rar archive...",
		"EXTRACTING": "Extracting game data... %d%%",
		"LAUNCHING": "Loading game data...",
		"ERR_INVALID_ZIP": "Invalid archive: Project P.I.T.T. Steam data (projectpitt.pck) not found or incomplete.",
		"ERR_EXTRACT": "Extraction failed. Check available storage space and try again.",
		"ERR_MOUNT": "Failed to load extracted game data. Please re-import the archive.",
		"DEL_TITLE": "Installation Complete",
		"DEL_MSG": "Game data has been installed inside the app.\nDo you want to delete the original archive file to free up storage space?",
		"YES": "Yes",
		"NO": "No",
	},
	"fr": {
		"SUBTITLE": "LANCEUR ANDROID — DONNÉES STEAM REQUISES",
		"LOAD_BTN": "Charger les données du jeu (.zip / .rar)",
		"LANG_LBL": "Langue",
		"QUIT_BTN": "Quitter",
		"CREATOR": "Créateur : Wazakael",
		"PICKING": "Sélectionnez votre archive .zip ou .rar du dossier Steam de Project P.I.T.T...",
		"EXTRACTING": "Extraction des données du jeu... %d%%",
		"LAUNCHING": "Chargement du jeu...",
		"ERR_INVALID_ZIP": "Archive invalide : les fichiers Steam de Project P.I.T.T. (projectpitt.pck) sont absents ou incomplets.",
		"ERR_EXTRACT": "Échec de l'extraction. Vérifiez l'espace de stockage disponible et réessayez.",
		"ERR_MOUNT": "Impossible de charger les données extraites. Veuillez réimporter l'archive.",
		"DEL_TITLE": "Installation terminée",
		"DEL_MSG": "Les données du jeu sont désormais intégrées à l'application.\nSouhaitez-vous supprimer le fichier archive d'origine pour libérer de l'espace ?",
		"YES": "Oui",
		"NO": "Non",
	},
	"es": {
		"SUBTITLE": "LANZADOR ANDROID — DATOS DE STEAM REQUERIDOS",
		"LOAD_BTN": "Cargar datos del juego (.zip / .rar)",
		"LANG_LBL": "Idioma",
		"QUIT_BTN": "Salir",
		"CREATOR": "Creador : Wazakael",
		"PICKING": "Selecciona el archivo .zip o .rar de Steam de Project P.I.T.T...",
		"EXTRACTING": "Extrayendo datos del juego... %d%%",
		"LAUNCHING": "Cargando el juego...",
		"ERR_INVALID_ZIP": "Archivo inválido: no se encontró projectpitt.pck o está incompleto.",
		"ERR_EXTRACT": "Error al extraer. Verifica el espacio libre e inténtalo de nuevo.",
		"ERR_MOUNT": "No se pudieron cargar los datos extraídos. Vuelve a importar el archivo.",
		"DEL_TITLE": "Instalación completa",
		"DEL_MSG": "Los datos del juego ya están instalados en la aplicación.\n¿Deseas eliminar el archivo original para liberar espacio?",
		"YES": "Sí",
		"NO": "No",
	},
	"de": {
		"SUBTITLE": "ANDROID LAUNCHER — STEAM-DATEN ERFORDERLICH",
		"LOAD_BTN": "Spieldaten laden (.zip / .rar)",
		"LANG_LBL": "Sprache",
		"QUIT_BTN": "Beenden",
		"CREATOR": "Ersteller : Wazakael",
		"PICKING": "Wähle dein Project P.I.T.T. Steam .zip- oder .rar-Archiv...",
		"EXTRACTING": "Spieldaten werden entpackt... %d%%",
		"LAUNCHING": "Spiel wird geladen...",
		"ERR_INVALID_ZIP": "Ungültiges Archiv: Project P.I.T.T. Steam-Daten (projectpitt.pck) fehlen oder sind unvollständig.",
		"ERR_EXTRACT": "Entpacken fehlgeschlagen. Prüfe den freien Speicherplatz.",
		"ERR_MOUNT": "Fehler beim Laden der Spieldaten. Bitte Archiv erneut importieren.",
		"DEL_TITLE": "Installation abgeschlossen",
		"DEL_MSG": "Die Spieldaten wurden in der App installiert.\nMöchtest du das ursprüngliche Archiv löschen, um Speicherplatz freizugeben?",
		"YES": "Ja",
		"NO": "Nein",
	},
	"pt-br": {
		"SUBTITLE": "LAUNCHER ANDROID — DADOS DA STEAM NECESSÁRIOS",
		"LOAD_BTN": "Carregar dados do jogo (.zip / .rar)",
		"LANG_LBL": "Idioma",
		"QUIT_BTN": "Sair",
		"CREATOR": "Criador : Wazakael",
		"PICKING": "Selecione o arquivo .zip ou .rar da Steam do Project P.I.T.T...",
		"EXTRACTING": "Extraindo dados do jogo... %d%%",
		"LAUNCHING": "Carregando o jogo...",
		"ERR_INVALID_ZIP": "Arquivo inválido: dados Steam do Project P.I.T.T. (projectpitt.pck) ausentes ou incompletos.",
		"ERR_EXTRACT": "Falha na extração. Verifique o espaço disponível e tente novamente.",
		"ERR_MOUNT": "Falha ao carregar os dados extraídos. Reimporte o arquivo.",
		"DEL_TITLE": "Instalação concluída",
		"DEL_MSG": "Os dados do jogo foram instalados no aplicativo.\nDeseja excluir o arquivo original para liberar espaço?",
		"YES": "Sim",
		"NO": "Não",
	},
	"pl": {
		"SUBTITLE": "LAUNCHER ANDROID — WYMAGANE PLIKI STEAM",
		"LOAD_BTN": "Wczytaj dane gry (.zip / .rar)",
		"LANG_LBL": "Język",
		"QUIT_BTN": "Wyjdź",
		"CREATOR": "Twórca : Wazakael",
		"PICKING": "Wybierz archiwum .zip lub .rar Steam gry Project P.I.T.T...",
		"EXTRACTING": "Wypakowywanie danych gry... %d%%",
		"LAUNCHING": "Uruchamianie gry...",
		"ERR_INVALID_ZIP": "Nieprawidłowe archiwum: brak pliku projectpitt.pck lub plik jest niekompletny.",
		"ERR_EXTRACT": "Błąd wypakowywania. Sprawdź wolne miejsce i spróbuj ponownie.",
		"ERR_MOUNT": "Nie udało się wczytać danych gry. Zaimportuj archiwum ponownie.",
		"DEL_TITLE": "Instalacja zakończona",
		"DEL_MSG": "Dane gry zostały zainstalowane w aplikacji.\nCzy chcesz usunąć oryginalne archiwum, aby zwolnić miejsce?",
		"YES": "Tak",
		"NO": "Nie",
	},
	"ru": {
		"SUBTITLE": "ЛАУНЧЕР ANDROID — ТРЕБУЮТСЯ ФАЙЛЫ STEAM",
		"LOAD_BTN": "Загрузить данные игры (.zip / .rar)",
		"LANG_LBL": "Язык",
		"QUIT_BTN": "Выход",
		"CREATOR": "Создатель : Wazakael",
		"PICKING": "Выберите архив .zip или .rar из папки Steam Project P.I.T.T...",
		"EXTRACTING": "Распаковка данных игры... %d%%",
		"LAUNCHING": "Загрузка игры...",
		"ERR_INVALID_ZIP": "Неверный архив: файл projectpitt.pck не найден или повреждён.",
		"ERR_EXTRACT": "Ошибка распаковки. Проверьте свободное место и повторите.",
		"ERR_MOUNT": "Не удалось загрузить данные игры. Импортируйте архив заново.",
		"DEL_TITLE": "Установка завершена",
		"DEL_MSG": "Данные игры установлены в приложение.\nУдалить исходный архив для освобождения места?",
		"YES": "Да",
		"NO": "Нет",
	},
	"cn": {
		"SUBTITLE": "ANDROID 启动器 — 需要 STEAM 游戏数据",
		"LOAD_BTN": "加载游戏数据 (.zip / .rar)",
		"LANG_LBL": "语言",
		"QUIT_BTN": "退出",
		"CREATOR": "作者 : Wazakael",
		"PICKING": "请选择 Project P.I.T.T. Steam 文件夹的 .zip 或 .rar 压缩包...",
		"EXTRACTING": "正在解压游戏数据... %d%%",
		"LAUNCHING": "正在启动游戏...",
		"ERR_INVALID_ZIP": "无效的压缩包：未找到 Project P.I.T.T. 数据 (projectpitt.pck) 或文件不完整。",
		"ERR_EXTRACT": "解压失败，请检查存储空间后重试。",
		"ERR_MOUNT": "无法加载游戏数据，请重新导入压缩包。",
		"DEL_TITLE": "安装完成",
		"DEL_MSG": "游戏数据已安装到应用中。\n是否删除原始压缩包文件以释放存储空间？",
		"YES": "是",
		"NO": "否",
	},
	"jp": {
		"SUBTITLE": "ANDROID ランチャー — STEAMデータが必要です",
		"LOAD_BTN": "ゲームデータを読み込む (.zip / .rar)",
		"LANG_LBL": "言語",
		"QUIT_BTN": "終了",
		"CREATOR": "作成者 : Wazakael",
		"PICKING": "Project P.I.T.T. のSteam版 .zip または .rar を選択してください...",
		"EXTRACTING": "ゲームデータを展開中... %d%%",
		"LAUNCHING": "ゲームを起動中...",
		"ERR_INVALID_ZIP": "無効なアーカイブです：projectpitt.pck が見つからないか不完全です。",
		"ERR_EXTRACT": "展開に失敗しました。空き容量を確認して再試行してください。",
		"ERR_MOUNT": "データの読み込みに失敗しました。アーカイブを再インポートしてください。",
		"DEL_TITLE": "インストール完了",
		"DEL_MSG": "ゲームデータがアプリ内にインストールされました。\n空き容量を確保するため元のアーカイブを削除しますか？",
		"YES": "はい",
		"NO": "いいえ",
	},
	"ko": {
		"SUBTITLE": "ANDROID 런처 — STEAM 데이터 필요",
		"LOAD_BTN": "게임 데이터 불러오기 (.zip / .rar)",
		"LANG_LBL": "언어",
		"QUIT_BTN": "종료",
		"CREATOR": "제작자 : Wazakael",
		"PICKING": "Project P.I.T.T. Steam .zip 또는 .rar 파일을 선택하세요...",
		"EXTRACTING": "게임 데이터 압축 해제 중... %d%%",
		"LAUNCHING": "게임 실행 중...",
		"ERR_INVALID_ZIP": "잘못된 압축 파일: projectpitt.pck 파일이 없거나 손상되었습니다.",
		"ERR_EXTRACT": "압축 해제 실패. 저장 공간을 확인 후 다시 시도하세요.",
		"ERR_MOUNT": "데이터를 불러올 수 없습니다. 압축 파일을 다시 가져오세요.",
		"DEL_TITLE": "설치 완료",
		"DEL_MSG": "게임 데이터가 앱에 설치되었습니다.\n저장 공간을 확보하기 위해 원본 압축 파일을 삭제할까요?",
		"YES": "예",
		"NO": "아니오",
	},
}

var _subtitle_lbl: Label = null
var _load_btn: Button = null
var _lang_lbl: Label = null
var _lang_dd: OptionButton = null
var _quit_btn: Button = null
var _status_lbl: Label = null
var _progress_bar: ProgressBar = null
var _delete_overlay: ColorRect = null
var _del_title_lbl: Label = null
var _del_msg_lbl: Label = null
var _del_yes_btn: Button = null
var _del_no_btn: Button = null
var _creator_lbl: Label = null
var _music_player: AudioStreamPlayer = null

var _polling_zip: bool = false
var _poll_accum: float = 0.0
var _launching: bool = false


func _t(key: String) -> String:
	var loc := LocalizationManager.get_locale() if LocalizationManager else "en"
	var table: Dictionary = I18N.get(loc, I18N["en"])
	return String(table.get(key, I18N["en"].get(key, key)))


func _ready() -> void :
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Ensure OS locale auto-detection is applied on first boot
	if LocalizationManager and not LocalizationManager.has_saved_locale():
		LocalizationManager.load_locale()

	# 1. Boot Check: if valid Steam game data is already installed in persistent internal storage,
	#    mount it immediately and launch directly into the game (NEVER show installer UI!)
	if _has_valid_game_data():
		_mount_and_launch.call_deferred()
		return

	# Clean any stale IPC files from previous interrupted attempts
	if FileAccess.file_exists(ZIP_STATUS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ZIP_STATUS_PATH))
	if FileAccess.file_exists(ZIP_CMD_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ZIP_CMD_PATH))

	_setup_main_menu_background()
	_setup_launcher_music()
	_build_installer_ui()
	_refresh_texts()


func _setup_launcher_music() -> void :
	if not ResourceLoader.exists("res://launcher/launcher_music.res"):
		return
	var stream := load("res://launcher/launcher_music.res") as AudioStream
	if stream == null:
		return
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "LauncherMusic"
	_music_player.stream = stream
	_music_player.volume_db = -10.0
	add_child(_music_player)
	_music_player.play()


const PCK_FILTER_MARKER_OLD := "user://game_data/.pck_filtered_v1"
const PCK_FILTER_MARKER := "user://game_data/.pck_filtered_v2"


func _has_valid_game_data() -> bool:
	# If upgrading from an older audio-only test PCK (v1), force a one-time clean re-import
	# so the full Steam scenes/textures/audio are mounted from the user's archive (saves & Lossless.dll are kept!).
	if FileAccess.file_exists(PCK_FILTER_MARKER_OLD) and not FileAccess.file_exists(PCK_FILTER_MARKER):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PCK_FILTER_MARKER_OLD))
		if FileAccess.file_exists(PCK_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(PCK_PATH))
		return false
	if not FileAccess.file_exists(PCK_PATH):
		return false
	var f := FileAccess.open(PCK_PATH, FileAccess.READ)
	if f == null:
		return false
	var sz := f.get_length()
	if sz < PCK_MIN_BYTES:
		f.close()
		return false
	var magic := f.get_buffer(4)
	f.close()
	return magic.size() == 4 and magic[0] == 0x47 and magic[1] == 0x44 and magic[2] == 0x50 and magic[3] == 0x43 # "GDPC"


func _filter_pck_directory_in_place() -> bool:
	# v1.0.0 Zero-Game-Assets Launcher:
	# The APK contains ZERO copyrighted game assets (no scenes, textures, meshes, audio, or translations).
	# We patch ONLY the ~190KB GDPC v4 directory table in-place (< 50ms, 0 extra disk space) to:
	#   - KEEP 100% of the user's legal Steam game assets (scenes .scn, textures .ctex, audio .mp3str/.sample,
	#     fonts .fontdata, translations .translation, .import, scene .remap)
	#   - EXCLUDE ONLY scripts (.gdc/.gd/.gd.remap), shaders (.gdshader/.gdshaderinc), and engine metadata
	#     (project.binary, global_script_class_cache.cfg, uid_cache.bin, default_bus_layout.tres) so our
	#     Android port scripts, shaders, touch controls, SGSR/LSFG, and settings ALWAYS stay active!
	if FileAccess.file_exists(PCK_FILTER_MARKER):
		return true
	var f := FileAccess.open(PCK_PATH, FileAccess.READ_WRITE)
	if f == null:
		return false
	var magic := f.get_buffer(4)
	if magic.size() < 4 or magic[0] != 0x47 or magic[1] != 0x44 or magic[2] != 0x50 or magic[3] != 0x43:
		f.close()
		return false
	var pck_ver := f.get_32()
	var _maj := f.get_32()
	var _min := f.get_32()
	var _pat := f.get_32()
	var _flags := f.get_32()
	var _file_base := f.get_64()
	var dir_ofs: int = 0
	if pck_ver >= 3:
		dir_ofs = f.get_64()
	else:
		f.seek(f.get_position() + 64)
		dir_ofs = f.get_position()
	if dir_ofs <= 0 or dir_ofs >= f.get_length():
		f.close()
		return false

	f.seek(dir_ofs)
	var file_count := f.get_32()
	var kept_blobs: Array[PackedByteArray] = []
	for _i in range(file_count):
		var entry_start := f.get_position()
		var plen := f.get_32()
		if plen <= 0 or plen > 4096:
			f.close()
			return false
		var pbytes := f.get_buffer(plen)
		var end_i := pbytes.size()
		while end_i > 0 and pbytes[end_i - 1] == 0:
			end_i -= 1
		if end_i < pbytes.size():
			pbytes = pbytes.slice(0, end_i)
		var path_str := pbytes.get_string_from_utf8().strip_edges().to_lower()
		var _ofs := f.get_64()
		var _sz := f.get_64()
		var _md5 := f.get_buffer(16)
		var _eflags := f.get_32()
		var entry_end := f.get_position()

		var is_excluded := (
			path_str.ends_with(".gdc")
			or path_str.ends_with(".gd")
			or path_str.ends_with(".gd.remap")
			or path_str.ends_with(".gdshader")
			or path_str.ends_with(".gdshaderinc")
			or path_str.ends_with("project.binary")
			or path_str.ends_with("global_script_class_cache.cfg")
			or path_str.ends_with("uid_cache.bin")
			or path_str.ends_with("default_bus_layout.tres")
			or path_str.contains("installer_boot")
		)
		if not is_excluded:
			f.seek(entry_start)
			kept_blobs.append(f.get_buffer(entry_end - entry_start))
			f.seek(entry_end)

	f.seek(dir_ofs)
	f.store_32(kept_blobs.size())
	for blob in kept_blobs:
		f.store_buffer(blob)
	f.flush()
	f.close()

	var mf := FileAccess.open(PCK_FILTER_MARKER, FileAccess.WRITE)
	if mf:
		mf.store_line("kept=%d" % kept_blobs.size())
		mf.close()
	print("[InstallerBoot] Filtered Steam PCK directory in-place: kept %d game asset entries (of %d)" % [kept_blobs.size(), file_count])
	return true


func _mount_and_launch() -> void :
	if _launching:
		return
	_launching = true
	if _status_lbl:
		_status_lbl.text = _t("LAUNCHING")
		_status_lbl.add_theme_color_override("font_color", PITT_YELLOW)
	var f_ok := _filter_pck_directory_in_place()
	var ok := ProjectSettings.load_resource_pack(PCK_PATH, false)
	if LoadingScreen:
		LoadingScreen.set_meta("pck_diag", "filter=%s,mount=%s" % [str(f_ok), str(ok)])
	if not ok:
		_launching = false
		if _status_lbl:
			_status_lbl.text = _t("ERR_MOUNT")
			_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.30, 0.25, 1.0))
		return

	# Charger automatiquement le patch OTA .pck s'il est plus récent que l'APK embarqué
	_mount_ota_patch_if_newer()

	# Register all 10 game translations from the mounted Steam PCK into TranslationServer
	# (Godot only auto-loads locale/translations before main_scene, before PCK is mounted!)
	var tr_langs := ["en", "fr", "cn", "es", "pl", "ru", "de", "pt", "jp", "ko"]
	var loaded_tr := 0
	for lg in tr_langs:
		var tp := "res://translations/translation.%s.translation" % lg
		if ResourceLoader.exists(tp):
			var tr_res := load(tp) as Translation
			if tr_res:
				TranslationServer.add_translation(tr_res)
				loaded_tr += 1
	print("[InstallerBoot] Registered %d game translations from Steam PCK" % loaded_tr)
	if LocalizationManager:
		LocalizationManager.load_locale()

	# Upgrade LoadingScreen autoload to the original 3D spinning-duck scene from the Steam PCK
	if LoadingScreen and LoadingScreen.has_method("upgrade_from_pck"):
		LoadingScreen.upgrade_from_pck()

	# Re-apply Android V-Sync (VSYNC_MAILBOX) & FPS limit now that the Vulkan surface is active
	if PostProcessManager:
		PostProcessManager.apply_vsync()
		PostProcessManager.apply_fps_limit()

	if _music_player and _music_player.playing:
		_music_player.stop()
	get_tree().change_scene_to_file(SPLASH_SCENE)


func _mount_ota_patch_if_newer() -> void :
	const PATCH_PCK := "user://updates/patch.pck"
	const PATCH_VER := "user://updates/patch_version.txt"
	if not FileAccess.file_exists(PATCH_PCK) or not FileAccess.file_exists(PATCH_VER):
		return
	var base_apk_ver: String = String(ProjectSettings.get_setting("pitt/base_apk_version", ""))
	if base_apk_ver == "":
		base_apk_ver = String(ProjectSettings.get_setting("application/config/version", "1.3.0"))
		ProjectSettings.set_setting("pitt/base_apk_version", base_apk_ver)
	var patch_ver: String = FileAccess.get_file_as_string(PATCH_VER).strip_edges()
	if not UpdateChecker._is_newer_version(patch_ver, base_apk_ver):
		# L'APK installé est déjà aussi récent ou plus récent : nettoyage propre du vieux patch
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATCH_PCK))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATCH_VER))
		return
	var f := FileAccess.open(PATCH_PCK, FileAccess.READ)
	if f == null:
		return
	var magic := f.get_buffer(4)
	var sz := f.get_length()
	f.close()
	var valid_gdpc := sz > 64 and magic.size() == 4 and magic[0] == 0x47 and magic[1] == 0x44 and magic[2] == 0x50 and magic[3] == 0x43
	if not valid_gdpc or not ProjectSettings.load_resource_pack(PATCH_PCK, true):
		push_warning("[InstallerBoot] Corrupt OTA patch.pck removed cleanly.")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATCH_PCK))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATCH_VER))
		return
	var clean_patch_ver := patch_ver.trim_prefix("v").trim_prefix("V")
	ProjectSettings.set_setting("application/config/version", clean_patch_ver)
	print("[InstallerBoot] Mounted OTA patch.pck (%s > APK %s)" % [clean_patch_ver, base_apk_ver])


func _setup_main_menu_background() -> void :
	# 100% original procedural dark-industrial hazard background (ZERO copyrighted game assets in APK!)
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.08, 0.075, 0.06, 1.0), Color(0.03, 0.032, 0.04, 1.0), Color(0.015, 0.016, 0.022, 1.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.35)
	gtex.fill_to = Vector2(0.5, 1.0)
	gtex.width = 512
	gtex.height = 512

	var bg := TextureRect.new()
	bg.name = "InstallerBackground"
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.texture = gtex
	add_child(bg)

	# Top & bottom subtle yellow industrial accent bars
	for is_top in [true, false]:
		var bar := ColorRect.new()
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.color = Color(PITT_YELLOW.r, PITT_YELLOW.g, PITT_YELLOW.b, 0.85)
		if is_top:
			bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
			bar.offset_bottom = 5.0
		else:
			bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
			bar.offset_top = -5.0
		add_child(bar)


func _make_pitt_panel_style(border_alpha: float = 0.72) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL_BG
	sb.border_color = Color(PITT_YELLOW.r, PITT_YELLOW.g, PITT_YELLOW.b, border_alpha)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 28.0
	sb.content_margin_right = 28.0
	sb.content_margin_top = 24.0
	sb.content_margin_bottom = 24.0
	return sb


func _style_pitt_button(btn: Button, font_sz: int = 24) -> void :
	if PIXEL_FONT:
		btn.add_theme_font_override("font", PIXEL_FONT)
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", PITT_YELLOW)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.55, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.05, 0.05, 0.06, 1.0))
	btn.custom_minimum_size = Vector2(0, 62)

	var sb_norm := StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.07, 0.075, 0.09, 0.90)
	sb_norm.border_color = PITT_YELLOW
	sb_norm.set_border_width_all(2)
	sb_norm.set_corner_radius_all(4)
	sb_norm.content_margin_left = 20.0
	sb_norm.content_margin_right = 20.0

	var sb_hov := sb_norm.duplicate()
	sb_hov.bg_color = Color(0.16, 0.14, 0.07, 0.95)

	var sb_prs := sb_norm.duplicate()
	sb_prs.bg_color = PITT_YELLOW

	btn.add_theme_stylebox_override("normal", sb_norm)
	btn.add_theme_stylebox_override("hover", sb_hov)
	btn.add_theme_stylebox_override("focus", sb_hov)
	btn.add_theme_stylebox_override("pressed", sb_prs)


func _build_installer_ui() -> void :
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	# Subtle dark vignette for crisp readability on any phone aspect ratio
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.35)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(780, 0)
	card.add_theme_stylebox_override("panel", _make_pitt_panel_style(0.75))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	card.add_child(vbox)

	# Game Title (exact GravityBold8 font & P.I.T.T. Yellow)
	var title := Label.new()
	title.text = "PROJECT P.I.T.T."
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if TITLE_FONT:
		title.add_theme_font_override("font", TITLE_FONT)
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", PITT_YELLOW)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(title)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if PIXEL_FONT:
		_subtitle_lbl.add_theme_font_override("font", PIXEL_FONT)
	_subtitle_lbl.add_theme_font_size_override("font_size", 15)
	_subtitle_lbl.add_theme_color_override("font_color", Color(0.74, 0.74, 0.78, 1.0))
	vbox.add_child(_subtitle_lbl)

	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color(PITT_YELLOW.r, PITT_YELLOW.g, PITT_YELLOW.b, 0.45)
	vbox.add_child(sep)

	# 1. Load Game Data (.zip) Button
	_load_btn = Button.new()
	_style_pitt_button(_load_btn, 22)
	_load_btn.pressed.connect(_on_load_zip_pressed)
	vbox.add_child(_load_btn)

	# Progress bar + status message (visible during extraction / errors)
	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(0, 26)
	_progress_bar.visible = false
	var pb_bg := StyleBoxFlat.new()
	pb_bg.bg_color = Color(0.08, 0.09, 0.11, 1.0)
	pb_bg.border_color = PITT_YELLOW
	pb_bg.set_border_width_all(2)
	var pb_fill := StyleBoxFlat.new()
	pb_fill.bg_color = PITT_YELLOW
	_progress_bar.add_theme_stylebox_override("background", pb_bg)
	_progress_bar.add_theme_stylebox_override("fill", pb_fill)
	vbox.add_child(_progress_bar)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if PIXEL_FONT:
		_status_lbl.add_theme_font_override("font", PIXEL_FONT)
	_status_lbl.add_theme_font_size_override("font_size", 15)
	_status_lbl.add_theme_color_override("font_color", PITT_YELLOW)
	_status_lbl.visible = false
	vbox.add_child(_status_lbl)

	# 2. Language Selector Row
	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 18)
	lang_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(lang_row)

	_lang_lbl = Label.new()
	if PIXEL_FONT:
		_lang_lbl.add_theme_font_override("font", PIXEL_FONT)
	_lang_lbl.add_theme_font_size_override("font_size", 20)
	_lang_lbl.add_theme_color_override("font_color", PITT_YELLOW)
	lang_row.add_child(_lang_lbl)

	_lang_dd = OptionButton.new()
	_style_pitt_button(_lang_dd, 18)
	_lang_dd.custom_minimum_size = Vector2(300, 52)
	for i in range(LocalizationManager.SUPPORTED_LOCALES.size()):
		_lang_dd.add_item(LocalizationManager.LOCALE_DISPLAY_NAMES[i], i)
	var cur_idx := LocalizationManager.SUPPORTED_LOCALES.find(LocalizationManager.get_locale())
	_lang_dd.select(cur_idx if cur_idx >= 0 else 0)
	_lang_dd.item_selected.connect(_on_language_selected)
	lang_row.add_child(_lang_dd)

	# 3. Quit Button
	_quit_btn = Button.new()
	_style_pitt_button(_quit_btn, 20)
	_quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(_quit_btn)

	# Delete Source .zip Confirmation Modal (hidden until extraction succeeds)
	_delete_overlay = ColorRect.new()
	_delete_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_delete_overlay.color = Color(0.0, 0.0, 0.0, 0.72)
	_delete_overlay.visible = false
	root.add_child(_delete_overlay)

	var d_center := CenterContainer.new()
	d_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_delete_overlay.add_child(d_center)

	var d_card := PanelContainer.new()
	d_card.custom_minimum_size = Vector2(720, 0)
	d_card.add_theme_stylebox_override("panel", _make_pitt_panel_style(0.95))
	d_center.add_child(d_card)

	var d_vbox := VBoxContainer.new()
	d_vbox.add_theme_constant_override("separation", 20)
	d_card.add_child(d_vbox)

	_del_title_lbl = Label.new()
	_del_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if PIXEL_FONT:
		_del_title_lbl.add_theme_font_override("font", PIXEL_FONT)
	_del_title_lbl.add_theme_font_size_override("font_size", 24)
	_del_title_lbl.add_theme_color_override("font_color", PITT_YELLOW)
	d_vbox.add_child(_del_title_lbl)

	_del_msg_lbl = Label.new()
	_del_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_del_msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if PIXEL_FONT:
		_del_msg_lbl.add_theme_font_override("font", PIXEL_FONT)
	_del_msg_lbl.add_theme_font_size_override("font_size", 16)
	_del_msg_lbl.add_theme_color_override("font_color", Color(0.92, 0.92, 0.94, 1.0))
	d_vbox.add_child(_del_msg_lbl)

	var d_btns := HBoxContainer.new()
	d_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	d_btns.add_theme_constant_override("separation", 28)
	d_vbox.add_child(d_btns)

	_del_yes_btn = Button.new()
	_style_pitt_button(_del_yes_btn, 20)
	_del_yes_btn.custom_minimum_size = Vector2(220, 56)
	_del_yes_btn.pressed.connect(_on_delete_yes)
	d_btns.add_child(_del_yes_btn)

	_del_no_btn = Button.new()
	_style_pitt_button(_del_no_btn, 20)
	_del_no_btn.custom_minimum_size = Vector2(220, 56)
	_del_no_btn.pressed.connect(_on_delete_no)
	d_btns.add_child(_del_no_btn)

	# Bottom-left Creator credit in exact game font (translated in all 10 languages)
	_creator_lbl = Label.new()
	_creator_lbl.name = "CreatorCredit"
	_creator_lbl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_creator_lbl.offset_left = 26.0
	_creator_lbl.offset_top = -46.0
	_creator_lbl.offset_right = 520.0
	_creator_lbl.offset_bottom = -16.0
	_creator_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if PIXEL_FONT:
		_creator_lbl.add_theme_font_override("font", PIXEL_FONT)
	_creator_lbl.add_theme_font_size_override("font_size", 16)
	_creator_lbl.add_theme_color_override("font_color", PITT_YELLOW)
	_creator_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_creator_lbl.add_theme_constant_override("outline_size", 4)
	root.add_child(_creator_lbl)

	_load_btn.grab_focus.call_deferred()


func _refresh_texts() -> void :
	if _subtitle_lbl: _subtitle_lbl.text = _t("SUBTITLE")
	if _load_btn: _load_btn.text = _t("LOAD_BTN")
	if _lang_lbl: _lang_lbl.text = _t("LANG_LBL") + " :"
	if _quit_btn: _quit_btn.text = _t("QUIT_BTN")
	if _creator_lbl: _creator_lbl.text = _t("CREATOR")
	if _del_title_lbl: _del_title_lbl.text = _t("DEL_TITLE")
	if _del_msg_lbl: _del_msg_lbl.text = _t("DEL_MSG")
	if _del_yes_btn: _del_yes_btn.text = _t("YES")
	if _del_no_btn: _del_no_btn.text = _t("NO")


func _on_language_selected(index: int) -> void :
	if index >= 0 and index < LocalizationManager.SUPPORTED_LOCALES.size():
		LocalizationManager.set_locale(LocalizationManager.SUPPORTED_LOCALES[index])
		_refresh_texts()


func _on_quit_pressed() -> void :
	get_tree().quit()


func _on_load_zip_pressed() -> void :
	if _polling_zip:
		return
	if OS.has_feature("android"):
		_polling_zip = true
		_load_btn.disabled = true
		_lang_dd.disabled = true
		_status_lbl.visible = true
		_status_lbl.text = _t("PICKING")
		_status_lbl.add_theme_color_override("font_color", PITT_YELLOW)
		_progress_bar.visible = false
		if FileAccess.file_exists(ZIP_STATUS_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(ZIP_STATUS_PATH))
		var f := FileAccess.open(ZIP_CMD_PATH, FileAccess.WRITE)
		if f:
			f.store_line("PICK_ZIP")
			f.close()
	else:
		# Desktop fallback: launch directly if running in editor/PC preview
		if _music_player and _music_player.playing:
			_music_player.stop()
		get_tree().change_scene_to_file(SPLASH_SCENE)


func _process(delta: float) -> void :
	if not _polling_zip:
		return
	_poll_accum += delta
	if _poll_accum < 0.12:
		return
	_poll_accum = 0.0
	if not FileAccess.file_exists(ZIP_STATUS_PATH):
		return

	var state := ""
	var progress := 0
	var detail := ""
	var f := FileAccess.open(ZIP_STATUS_PATH, FileAccess.READ)
	if f:
		while not f.eof_reached():
			var line := f.get_line().strip_edges()
			if line.begins_with("state="):
				state = line.trim_prefix("state=")
			elif line.begins_with("progress="):
				progress = line.trim_prefix("progress=").to_int()
			elif line.begins_with("detail="):
				detail = line.trim_prefix("detail=")
		f.close()

	match state:
		"PICKING":
			_status_lbl.visible = true
			_status_lbl.text = _t("PICKING")
		"EXTRACTING":
			_progress_bar.visible = true
			_progress_bar.value = float(clampi(progress, 0, 100))
			_status_lbl.visible = true
			_status_lbl.text = _t("EXTRACTING") % clampi(progress, 0, 100)
			_status_lbl.add_theme_color_override("font_color", PITT_YELLOW)
		"DONE":
			_polling_zip = false
			_progress_bar.visible = true
			_progress_bar.value = 100.0
			_status_lbl.text = _t("EXTRACTING") % 100
			_delete_overlay.visible = true
			_del_yes_btn.grab_focus.call_deferred()
		"CANCELLED":
			_polling_zip = false
			_load_btn.disabled = false
			_lang_dd.disabled = false
			_progress_bar.visible = false
			_status_lbl.visible = false
		"ERROR":
			_polling_zip = false
			_load_btn.disabled = false
			_lang_dd.disabled = false
			_progress_bar.visible = false
			_status_lbl.visible = true
			if detail == "INVALID_ZIP" or detail == "INVALID_PCK_MAGIC":
				_status_lbl.text = _t("ERR_INVALID_ZIP")
			else:
				_status_lbl.text = _t("ERR_EXTRACT")
			_status_lbl.add_theme_color_override("font_color", Color(1.0, 0.30, 0.25, 1.0))


func _on_delete_yes() -> void :
	_del_yes_btn.disabled = true
	_del_no_btn.disabled = true
	var f := FileAccess.open(ZIP_CMD_PATH, FileAccess.WRITE)
	if f:
		f.store_line("DELETE_ZIP")
		f.close()
	# Give Java SAF deleteDocument a brief moment (non-blocking, crash-proof if refused)
	await get_tree().create_timer(0.45).timeout
	_delete_overlay.visible = false
	_mount_and_launch()


func _on_delete_no() -> void :
	_delete_overlay.visible = false
	_mount_and_launch()
