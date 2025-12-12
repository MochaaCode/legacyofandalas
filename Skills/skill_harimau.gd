extends Node2D

var tiger_scene = preload("res://Objects/tiger_spirit.tscn")
var level: int = 1

func _ready() -> void:
	# Spawn tiap 4 detik
	var timer = Timer.new()
	timer.wait_time = 4.0
	timer.autostart = true
	timer.timeout.connect(_panggil_roh)
	add_child(timer)

func naik_level() -> void:
	if level < 3: level += 1

func _panggil_roh() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player or not tiger_scene: return
	
	# Level 1: 1 Macan, Level 2: 2 Macan, dst
	var jumlah = level
	
	for i in range(jumlah):
		var macan = tiger_scene.instantiate()
		macan.global_position = player.global_position
		
		# Upgrade Stats
		if "max_jumps" in macan: macan.max_jumps = 3 + level # Tambah lincah
		if "damage" in macan: macan.damage = 25 + (level * 10)
		
		get_tree().current_scene.call_deferred("add_child", macan)
		
		# Jeda dikit biar gak numpuk keluarnya
		await get_tree().create_timer(0.3).timeout
