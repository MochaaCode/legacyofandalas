extends Area2D

var speed = 400.0
var damage = 30.0 # Damage Ulti lebih sakit
var turn_speed = 5.0 # Kecepatan belok
var target: Node2D = null
var life_time = 3.0

func _ready():
	# Hapus kalau kelamaan gak kena apa-apa
	await get_tree().create_timer(life_time).timeout
	queue_free()
	
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	# Fase 1: Kalau ada target, belok ke arahnya
	if is_instance_valid(target):
		var dir_to_target = (target.global_position - global_position).normalized()
		var current_dir = Vector2.RIGHT.rotated(rotation)
		
		# Interpolasi sudut (Slerp) biar beloknya mulus kayak roket
		var new_dir = current_dir.lerp(dir_to_target, turn_speed * delta)
		rotation = new_dir.angle()
	
	# Fase 2: Gerak maju terus sesuai hadap muka
	position += Vector2.RIGHT.rotated(rotation) * speed * delta

func _on_body_entered(body):
	if body.is_in_group("enemy"):
		if body.has_method("terluka"):
			body.terluka(damage)
		
		# Efek ledakan kecil (opsional)
		queue_free()
