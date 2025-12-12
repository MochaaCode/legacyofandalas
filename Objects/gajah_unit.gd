extends Area2D

var speed = 300.0
var damage = 20.0
var knockback_force = 200.0

func _ready():
	z_index = 4 # Di atas tanah
	body_entered.connect(_on_body_entered)
	# Hapus otomatis setelah 10 detik (keluar layar)
	await get_tree().create_timer(10.0).timeout
	queue_free()

func _physics_process(delta):
	# Gerak ke Kiri
	position += Vector2.LEFT * speed * delta

func _on_body_entered(body):
	if body.is_in_group("enemy"):
		if body.has_method("terluka"):
			body.terluka(damage)
			# Opsional: Dorong musuh dikit
			if "velocity" in body:
				body.velocity += Vector2.LEFT * knockback_force
