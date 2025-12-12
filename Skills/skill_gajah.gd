extends Node2D

var gajah_scene = preload("res://Objects/gajah_unit.tscn")
var level = 1

func _ready():
	# Timer spawn otomatis (misal tiap 5 detik)
	var timer = Timer.new()
	timer.wait_time = 5.0
	timer.autostart = true
	timer.timeout.connect(panggil_gajah)
	add_child(timer)

func naik_level():
	if level < 3: level += 1

func panggil_gajah():
	var player = get_tree().get_first_node_in_group("player")
	if !player: return
	
	var jumlah = level # Level 1 = 1 gajah, Level 3 = 3 gajah
	var spasi_y = 60.0 # Jarak antar gajah vertikal
	
	# Cari posisi kanan layar (relatif terhadap player)
	var screen_size = get_viewport_rect().size
	var spawn_x = player.global_position.x + (screen_size.x / 2) + 100
	var center_y = player.global_position.y
	
	for i in range(jumlah):
		var gajah = gajah_scene.instantiate()
		# Atur formasi baris vertikal
		var offset_y = (i - (jumlah - 1) / 2.0) * spasi_y
		
		gajah.global_position = Vector2(spawn_x, center_y + offset_y)
		
		# Scaling damage berdasarkan level
		if "damage" in gajah: gajah.damage = 20 + (level * 10)
		
		get_tree().current_scene.call_deferred("add_child", gajah)
