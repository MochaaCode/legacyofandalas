extends Control

## Script Pengaturan UI.
## Mengatur Volume Audio, Gameplay Settings, dan Display Mode.

#region REFERENSI UI (NODES)
# Menggunakan onready agar node disiapkan sebelum script berjalan
@onready var slider_music: HSlider = $Content/VBoxContainer/ContainerMusic/SliderMusic
@onready var slider_sfx: HSlider = $Content/VBoxContainer/ContainerSFX/SliderSFX
@onready var check_aim: CheckBox = $Content/VBoxContainer/ContainerAim/CheckAim
@onready var check_fullscreen: CheckBox = $Content/VBoxContainer/ContainerScreen/CheckScreen
@onready var btn_back: Button = $Content/VBoxContainer/BtnBack
#endregion

#region AUDIO EXPORT
@export_group("Audio Assets")
@export var sfx_click: AudioStream ## Suara klik tombol/slider
#endregion

# Variabel Internal untuk Index Audio Bus
var music_bus_index: int
var sfx_bus_index: int
var is_popup_mode: bool = false 

func _ready() -> void:
	# Pastikan menu settings tetap jalan saat game di-pause
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Ambil index bus audio dari project settings
	music_bus_index = AudioServer.get_bus_index("Music")
	sfx_bus_index = AudioServer.get_bus_index("SFX")
	
	_load_current_settings()
	_connect_signals()

## Memuat nilai settingan saat ini ke UI (Sinkronisasi Data -> Visual)
func _load_current_settings() -> void:
	# 1. Load Audio Slider (Konversi DB ke Linear 0-1)
	slider_music.value = db_to_linear(AudioServer.get_bus_volume_db(music_bus_index))
	slider_sfx.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_bus_index))
	
	# 2. Load Gameplay Settings
	if check_aim:
		check_aim.button_pressed = Global.use_manual_aim
	
	# 3. Load Video Settings (Cek apakah window sekarang Fullscreen)
	if check_fullscreen:
		var mode = DisplayServer.window_get_mode()
		# Cek apakah mode sekarang Fullscreen atau Exclusive Fullscreen
		var is_fullscreen = (mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		check_fullscreen.button_pressed = is_fullscreen

## Menghubungkan sinyal (Events) dari UI ke Fungsi
func _connect_signals() -> void:
	# Audio Signals
	if slider_music: slider_music.value_changed.connect(_on_slider_music_changed)
	if slider_sfx: slider_sfx.value_changed.connect(_on_slider_sfx_changed)
	
	# Toggle Signals
	if check_aim: check_aim.toggled.connect(_on_aim_toggled)
	if check_fullscreen: check_fullscreen.toggled.connect(_on_fullscreen_toggled)
	
	# Button Back
	if btn_back: btn_back.pressed.connect(_on_btn_back_pressed)

#region LOGIC PENGATURAN
func _on_slider_music_changed(value: float) -> void:
	# Ubah volume real-time (Linear 0-1 ke Decibel)
	AudioServer.set_bus_volume_db(music_bus_index, linear_to_db(value))

func _on_slider_sfx_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus_index, linear_to_db(value))
	
	# Mainkan sfx klik biar player tau seberapa keras suaranya
	# Cek !playing agar tidak "spamming" suara (berisik saat didrag)
	if AudioManager and AudioManager.sfx_player and not AudioManager.sfx_player.playing:
		AudioManager.play_sfx(sfx_click)

func _on_aim_toggled(is_manual: bool) -> void:
	_mainkan_klik()
	Global.use_manual_aim = is_manual
	print("Settings: Manual Aim set to ", is_manual)

func _on_fullscreen_toggled(is_fullscreen: bool) -> void:
	_mainkan_klik()
	print("Settings: Request Fullscreen -> ", is_fullscreen) # DEBUG PRINT
	
	if is_fullscreen:
		# Gunakan EXCLUSIVE_FULLSCREEN untuk performa game terbaik
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
#endregion

#region NAVIGASI
func _on_btn_back_pressed() -> void:
	_mainkan_klik()
	
	if is_popup_mode:
		queue_free() # Tutup popup jika mode popup
	else:
		get_tree().paused = false 
		get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _mainkan_klik() -> void:
	if sfx_click: 
		AudioManager.play_sfx(sfx_click)
#endregion
