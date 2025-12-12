extends Control

## Halaman Pemilihan Senjata Awal.

#region Exports
@export var sfx_click: AudioStream 
@export var sfx_start_game: AudioStream 
#endregion

#region Scene Paths
const MAP_SELECT_SCENE = "res://UI/map_selection.tscn"
#endregion

#region Node References
@onready var btn_back = $BtnBack
#endregion

func _ready() -> void:
	var container = $HBoxContainer
	if container:
		var btn_rencong = container.get_node_or_null("CardRencong/BtnRencong")
		var btn_piarik = container.get_node_or_null("CardPiarik/BtnPiarik")
		var btn_sumpitan = container.get_node_or_null("CardSumpitan/BtnSumpitan")
		
		if btn_rencong: btn_rencong.pressed.connect(func(): _pilih_senjata("rencong"))
		if btn_piarik: btn_piarik.pressed.connect(func(): _pilih_senjata("piarik"))
		if btn_sumpitan: btn_sumpitan.pressed.connect(func(): _pilih_senjata("sumpitan"))

	# Koneksi Tombol Back
	if btn_back:
		btn_back.pressed.connect(_on_back_pressed)
	else:
		printerr("WARNING: Node 'BtnBack' belum dibuat di Scene WeaponSelection!")

func _pilih_senjata(nama_senjata: String) -> void:
	Global.selected_weapon = nama_senjata
	_mulai_game()

func _mulai_game() -> void:
	if sfx_start_game: 
		AudioManager.play_sfx(sfx_start_game)
	elif sfx_click: 
		AudioManager.play_sfx(sfx_click)
	
	print("Game Start! Weapon: %s | Map: %s" % [Global.selected_weapon, Global.temp_starting_map])
	Global.start_new_game(Global.temp_starting_map)

func _on_back_pressed() -> void:
	if sfx_click: AudioManager.play_sfx(sfx_click)
	get_tree().change_scene_to_file(MAP_SELECT_SCENE)
