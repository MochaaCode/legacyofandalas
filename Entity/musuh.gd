extends CharacterBody2D

@export var speed: float = 80.0
@export var damage: float = 10.0
@export var max_hp: float = 30.0 
@export var sfx_hit: AudioStream

var essen_scene = preload("res://Objects/essen.tscn")
var damage_popup_scene = preload("res://UI/floating_text.tscn")
var player_target: Node2D = null

@onready var hp: float = max_hp 
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	z_index = 0
	player_target = get_tree().get_first_node_in_group("player")
	anim.play("default")

func _physics_process(_delta: float) -> void:
	if player_target:
		var direction = global_position.direction_to(player_target.global_position)
		velocity = direction * speed
		move_and_slide()
		anim.flip_h = direction.x < 0

func terluka(damage_masuk: float) -> void:
	hp -= damage_masuk 
	if sfx_hit: AudioManager.play_sfx(sfx_hit)
	
	# --- TAMPILKAN DAMAGE POPUP ---
	if damage_popup_scene:
		var text = damage_popup_scene.instantiate()
		text.global_position = global_position
		get_tree().current_scene.add_child(text)
		text.start_text(damage_masuk, false)
	
	modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	modulate = Color.WHITE
	
	if hp <= 0: mati()

func mati() -> void:
	Global.kill_count += 1
	
	if essen_scene:
		var essen = essen_scene.instantiate()
		essen.global_position = global_position
		get_tree().current_scene.call_deferred("add_child", essen)
	queue_free()
