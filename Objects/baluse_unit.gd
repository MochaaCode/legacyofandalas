extends Area2D

var damage = 15.0
var hp_hit = 2 # Berapa kali bisa ditabrak
var push_force = 400.0

@onready var anim = $AnimatedSprite2D # Asumsi ada animasi "retak"

func _ready():
	z_index = 4
	body_entered.connect(_on_body_entered)
	# Hapus otomatis kalau gak kepake lama (biar gak numpuk)
	await get_tree().create_timer(15.0).timeout
	queue_free()

func _on_body_entered(body):
	if body.is_in_group("enemy"):
		# 1. Damage & Knockback Musuh
		if body.has_method("terluka"):
			body.terluka(damage)
		
		# Logika Dorong Musuh Menjauh dari Perisai
		var arah_tolak = global_position.direction_to(body.global_position)
		if "velocity" in body:
			body.velocity = arah_tolak * push_force
			
		# 2. Logika Ketahanan Perisai
		hp_hit -= 1
		
		# Efek Visual (Retak / Goyang)
		var tween = create_tween()
		tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
		
		if hp_hit == 1:
			modulate = Color(1, 0.5, 0.5) # Jadi merah/retak
		
		if hp_hit <= 0:
			queue_free() # Hancur
