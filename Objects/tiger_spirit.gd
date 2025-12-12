extends Area2D

var damage: float = 25.0
var speed: float = 450.0
var max_jumps: int = 3
var current_jumps: int = 0
var target: Node2D = null

# List musuh yang udah kena cakar, biar gak kena lagi (Chain Lightning logic)
var hit_history: Array = [] 

func _ready() -> void:
	z_index = 3 # Di atas musuh
	
	if $AnimatedSprite2D.sprite_frames.has_animation("run"):
		$AnimatedSprite2D.play("run")
	
	body_entered.connect(_on_body_entered)
	
	# Cari target pertama saat spawn
	_cari_target_terdekat()
	
	await get_tree().create_timer(4.0).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	if is_instance_valid(target):
		position = position.move_toward(target.global_position, speed * delta)
		
		# Flip sprite
		$AnimatedSprite2D.flip_h = target.global_position.x < global_position.x
	else:
		# Kalau target mati di tengah jalan, cari lagi
		_cari_target_terdekat()
		
		# Kalau beneran gak ada musuh, lurus aja
		if target == null:
			position += Vector2.RIGHT * speed * delta

func _cari_target_terdekat() -> void:
	var musuh_semua = get_tree().get_nodes_in_group("enemy")
	var jarak_terdekat = 9999.0
	target = null
	
	for m in musuh_semua:
		# Syarat: Valid, Dekat, DAN Belum pernah di-hit sama harimau ini
		if is_instance_valid(m) and not hit_history.has(m):
			var dist = global_position.distance_to(m.global_position)
			if dist < jarak_terdekat:
				jarak_terdekat = dist
				target = m

func _on_body_entered(body: Node2D) -> void:
	# Pastikan Mask Layer 3 (Enemy) di Inspector udah dicentang!
	if body.is_in_group("enemy") and not hit_history.has(body):
		if body.has_method("terluka"):
			body.terluka(damage)
			
			# Tambahkan ke history biar gak diserang balik
			hit_history.append(body)
		
		current_jumps += 1
		
		if current_jumps >= max_jumps:
			# Efek hilang (Poof) bisa ditambahin disini
			queue_free()
		else:
			# Cari korban berikutnya
			_cari_target_terdekat()
