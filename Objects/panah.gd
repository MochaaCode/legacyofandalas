extends Area2D

@export var speed: float = 600.0
var damage: float = 10.0 

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player and "damage_tambahan" in player:
		damage += player.damage_tambahan
		
	if has_node("VisibleOnScreenNotifier2D"):
		$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		if body.has_method("terluka"):
			body.terluka(damage)
		queue_free()
