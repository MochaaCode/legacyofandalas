extends Node2D

var level: int = 1
var base_damage: float = 10.0
var speed_rotasi: float = 3.0
var projectile_scene = preload("res://Objects/karambit.tscn") # Pastikan huruf besar/kecil sesuai file

var pivot_node: Node2D = null

func _ready() -> void:
	z_index = 1
	pivot_node = Node2D.new()
	pivot_node.name = "PivotKarambit"
	add_child(pivot_node)
	update_visual()

func _process(delta: float) -> void:
	if pivot_node:
		pivot_node.rotation += speed_rotasi * delta

func naik_level() -> void:
	if level < 3:
		level += 1
		print("Karambit Upgrade ke Level ", level)
		update_visual()
	else:
		print("Karambit Sudah Max Level!")

func update_visual() -> void:
	# Hapus karambit lama
	for anak in pivot_node.get_children():
		anak.queue_free()
	
	var jumlah_karambit = 0
	var final_damage = base_damage
	
	match level:
		1:
			jumlah_karambit = 2
			final_damage = base_damage
		2:
			jumlah_karambit = 4
			final_damage = base_damage + 5.0
		3:
			jumlah_karambit = 8
			final_damage = base_damage + 15.0
	
	var radius = 100.0
	var step_sudut = TAU / jumlah_karambit 
	
	for i in range(jumlah_karambit):
		var karambit = projectile_scene.instantiate()
		var sudut = i * step_sudut
		var posisi_spawn = Vector2(cos(sudut), sin(sudut)) * radius
		
		karambit.position = posisi_spawn
		karambit.rotation = sudut
		
		# Set damage ke projectile karambit
		if "damage" in karambit:
			karambit.damage = final_damage
			
		pivot_node.add_child(karambit)
