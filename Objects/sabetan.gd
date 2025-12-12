extends Area2D

var damage: float = 10.0 

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var shape_rencong: CollisionShape2D = $ShapeRencong
@onready var shape_piarik: CollisionShape2D = $ShapePiarik

func _ready() -> void:
	anim.animation_finished.connect(_on_animation_finished)
	body_entered.connect(_on_body_entered)

func atur_serangan(tipe_senjata: String, nilai_damage: float) -> void:
	damage = nilai_damage
	
	shape_rencong.set_deferred("disabled", true)
	shape_piarik.set_deferred("disabled", true)
	
	if tipe_senjata == "rencong":
		anim.play("rencong")
		shape_rencong.set_deferred("disabled", false)
		
	elif tipe_senjata == "piarik":
		anim.play("piarik")
		shape_piarik.set_deferred("disabled", false)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy") and body.has_method("terluka"):
		body.terluka(damage)

func _on_animation_finished() -> void:
	queue_free()
