extends Node2D

var piring_pecahan_scene = preload("res://Objects/piring_pecahan.tscn")
var level: int = 1

func _ready() -> void:
	z_index = 1
	$SpawnTimer.wait_time = 5.0
	$SpawnTimer.timeout.connect(_lempar_piring)

func naik_level() -> void:
	if level < 3:
		level += 1
		print("Tari Piring Upgrade ke Level ", level)
		
		# Upgrade Cooldown
		var cooldown_baru = 5.0 - ((level - 1) * 0.5)
		$SpawnTimer.wait_time = max(2.0, cooldown_baru)
	else:
		print("Tari Piring Sudah Max Level!")

func _lempar_piring() -> void:
	var jumlah_lemparan = 1
	
	match level:
		1: jumlah_lemparan = 1
		2: jumlah_lemparan = 2
		3: jumlah_lemparan = 4 
	
	for i in range(jumlah_lemparan):
		_spawn_satu_piring()
		await get_tree().create_timer(0.1).timeout

func _spawn_satu_piring() -> void:
	if not piring_pecahan_scene: return
	
	var jarak_lempar = randf_range(50, 200)
	var sudut_acak = randf() * TAU
	var target_pos = global_position + Vector2(cos(sudut_acak), sin(sudut_acak)) * jarak_lempar
	
	var pecahan = piring_pecahan_scene.instantiate()
	pecahan.global_position = target_pos 
	
	# Logic Stats berdasarkan Level
	var dmg_awal = 10.0
	var dmg_dot = 2.0
	
	match level:
		1:
			dmg_awal = 10.0
			dmg_dot = 2.0
		2:
			dmg_awal = 20.0
			dmg_dot = 4.0
		3:
			dmg_awal = 30.0
			dmg_dot = 6.0
			pecahan.scale = Vector2(1.5, 1.5)
	
	if "impact_damage" in pecahan: pecahan.impact_damage = dmg_awal
	if "dot_damage" in pecahan: pecahan.dot_damage = dmg_dot
	
	get_tree().current_scene.call_deferred("add_child", pecahan)
