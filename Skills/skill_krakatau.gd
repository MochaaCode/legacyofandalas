extends Node2D

var volcano_scene = preload("res://Objects/volcano_blast.tscn")
var level: int = 1

func _ready() -> void:
	var timer = Timer.new()
	timer.wait_time = 30.0
	timer.autostart = true
	timer.timeout.connect(_letusan)
	add_child(timer)
	
	await get_tree().create_timer(1.0).timeout
	_letusan()

func naik_level() -> void:
	if level < 3: level += 1

func _letusan() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	var jumlah_ledakan = 2 + (level * 2) 
	
	for i in range(jumlah_ledakan):
		var lava = volcano_scene.instantiate()
		
		var acak_pos = Vector2(randf_range(-250, 250), randf_range(-250, 250))
		lava.global_position = player.global_position + acak_pos
		
		if "damage" in lava: lava.damage = 50 + (level * 20)
		lava.scale = Vector2(1.5, 1.5) 
		
		get_tree().current_scene.call_deferred("add_child", lava)
		await get_tree().create_timer(0.2).timeout
