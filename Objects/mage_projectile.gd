extends Area2D

@export var speed: float = 400.0
@export var damage: float = 15.0

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if has_node("VisibleOnScreenNotifier2D"):
		$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("terima_damage"):
			body.terima_damage(damage)
		queue_free()
	elif body.is_in_group("world"):
		queue_free()
