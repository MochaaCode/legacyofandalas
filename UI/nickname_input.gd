extends Control

@onready var input_nama = $InputNama

@export var sfx_click: AudioStream 

func _ready():
	$BtnLanjut.pressed.connect(_on_lanjut_pressed)
	$BtnBalik.pressed.connect(_on_balik_pressed)

func _on_lanjut_pressed():
	mainkan_klik()
	var nama = input_nama.text.strip_edges()
	
	if nama == "":
		print("Nama gaboleh kosong!") 
		# Opsional: Kasih animasi getar atau warna merah di input field
		return
	
	Global.player_nickname = nama
	
	# Sesuai flowchart: Lanjut ke Map Selection (bukan weapon selection dulu)
	# Karena di Map Selection lu baru milih map -> baru pilih senjata
	get_tree().change_scene_to_file("res://UI/map_selection.tscn")

func _on_balik_pressed():
	mainkan_klik()
	# Balik ke Main Menu
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func mainkan_klik():
	if sfx_click: AudioManager.play_sfx(sfx_click)
