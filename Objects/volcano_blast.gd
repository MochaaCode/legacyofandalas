extends Area2D

var damage: float = 40.0

@onready var anim = $AnimatedSprite2D
@onready var collision = $CollisionShape2D

func _ready() -> void:
	z_index = 3
	
	collision.set_deferred("disabled", true)
	
	body_entered.connect(_on_body_entered)
	
	if anim:
		anim.play("default")
		await get_tree().create_timer(0.5).timeout 
		collision.set_deferred("disabled", false) 
		await get_tree().create_timer(2.0).timeout
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		if body.has_method("terluka"):
			body.terluka(damage)
