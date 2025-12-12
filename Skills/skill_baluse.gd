extends Node2D

var baluse_scene = preload("res://Objects/baluse_unit.tscn")
var level = 1

func _ready():
	var timer = Timer.new()
	timer.wait_time = 6.0 # Cooldown summon
	timer.autostart = true
	timer.timeout.connect(pasang_benteng)
	add_child(timer)

func naik_level():
	if level < 3: level += 1

func pasang_benteng():
	var player = get_tree().get_first_node_in_group("player")
	if !player: return
	
	# Level 1: 2 Shield, Level 2: 4 Shield, Level 3: 6 Shield
	var jumlah = level * 2
	var radius = 80.0 # Jarak dari player
	
	for i in range(jumlah):
		var baluse = baluse_scene.instantiate()
		
		# Formasi Lingkaran mengelilingi player
		var sudut = (TAU / jumlah) * i
		var pos_spawn = player.global_position + Vector2(cos(sudut), sin(sudut)) * radius
		
		baluse.global_position = pos_spawn
		
		# Upgrade HP Perisai sesuai level
		if "hp_hit" in baluse: baluse.hp_hit = 1 + level 
		
		get_tree().current_scene.call_deferred("add_child", baluse)
