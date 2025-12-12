extends Control

@export var sfx_click: AudioStream

func _ready():
	var waktu = Global.total_play_time
	var menit = int(waktu / 60)
	var detik = int(waktu) % 60
	$LabelWaktu.text = "Waktu Total: %02d:%02d" % [menit, detik]
	
	$BtnBack.pressed.connect(kembali_ke_menu)

func kembali_ke_menu():
	if sfx_click: AudioManager.play_sfx(sfx_click)
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")
