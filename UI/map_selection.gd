extends Control

## Halaman Pemilihan Map (Dunia).

#region Exports
@export var sfx_click: AudioStream
#endregion

#region Scene Paths
const WEAPON_SELECT_SCENE = "res://UI/weapon_selection.tscn"
const NICKNAME_INPUT_SCENE = "res://UI/nickname_input.tscn"
#endregion

#region Node References
@onready var btn_dunia_1 = $HBoxContainer/Dunia1/BtnKastil
@onready var btn_dunia_2 = $HBoxContainer/Dunia2/BtnHutan
@onready var btn_dunia_3 = $HBoxContainer/Dunia3/BtnMalam
@onready var btn_back = $BtnBack 
#endregion

func _ready() -> void:
	if btn_dunia_1: btn_dunia_1.pressed.connect(func(): _pilih_map("res://Level/dunia.tscn"))
	if btn_dunia_2: btn_dunia_2.pressed.connect(func(): _pilih_map("res://Level/dunia2.tscn"))
	if btn_dunia_3: btn_dunia_3.pressed.connect(func(): _pilih_map("res://Level/dunia3.tscn"))
	
	if btn_back:
		btn_back.pressed.connect(_on_back_pressed)
	else:
		printerr("WARNING: Node 'BtnBack' belum dibuat di Scene MapSelection!")

func _pilih_map(path_map: String) -> void:
	_mainkan_klik()
	Global.temp_starting_map = path_map
	get_tree().change_scene_to_file(WEAPON_SELECT_SCENE)

func _on_back_pressed() -> void:
	_mainkan_klik()
	get_tree().change_scene_to_file(NICKNAME_INPUT_SCENE)

func _mainkan_klik() -> void:
	if sfx_click: AudioManager.play_sfx(sfx_click)
