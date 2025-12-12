extends Area2D

@export var speed: float = 400.0
@export var damage: float = 15.0

var direction: Vector2 = Vector2.RIGHT
var is_orbiting: bool = false

func _ready() -> void:
	z_index = 0
	body_entered.connect(_on_body_entered)
	if has_node("VisibleOnScreenNotifier2D"):
		$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	if not is_orbiting:
		position += direction * speed * delta
		rotation += 5.0 * delta # Efek putaran visual

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("terima_damage"):
			body.terima_damage(damage)
		queue_free()
	elif body.is_in_group("world"): # Kena tembok/lingkungan
		queue_free()

func luncurkan(target_pos: Vector2) -> void:
	is_orbiting = false
	direction = global_position.direction_to(target_pos)
	speed = 600.0 # Speed saat diluncurkan lebih cepat
