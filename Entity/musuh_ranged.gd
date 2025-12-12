extends CharacterBody2D

#region Stats
@export_group("Stats")
@export var speed: float = 60.0
@export var max_hp: float = 20.0 
@export var attack_range: float = 250.0
@export var projectile_scene: PackedScene
@export var sfx_hit: AudioStream

@export_group("Drops")
var essen_scene = preload("res://Objects/essen.tscn")
#endregion

#region Node References
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var attack_timer: Timer = $AttackTimer
#endregion

var hp: float
var player_target: Node2D = null
var is_attacking: bool = false
var damage_popup_scene = preload("res://UI/floating_text.tscn")

func _ready() -> void:
	hp = max_hp
	z_index = 0
	player_target = get_tree().get_first_node_in_group("player")
	anim.play("default")

func _physics_process(_delta: float) -> void:
	if is_attacking or hp <= 0: 
		return

	if player_target:
		var jarak = global_position.distance_to(player_target.global_position)
		var direction = global_position.direction_to(player_target.global_position)
		
		if jarak <= attack_range:
			start_attack_sequence()
			velocity = Vector2.ZERO
		else:
			velocity = direction * speed
		
		anim.flip_h = direction.x < 0
		
		move_and_slide()

# --- LOGIKA SERANGAN (COROUTINE) ---
func start_attack_sequence() -> void:
	if is_attacking: return # Cegah spam
	is_attacking = true
	
	print("MUSUH RANGED: Charging...")
	modulate = Color(2, 1, 1)
	
	await get_tree().create_timer(5.0).timeout
	
	if hp <= 0: return
	
	if player_target:
		shoot_projectile()
		modulate = Color.WHITE
	
	attack_timer.start(1.0)
	await attack_timer.timeout
	
	is_attacking = false

func shoot_projectile() -> void:
	if not projectile_scene:
		printerr("Lupa masukin Projectile Scene di Inspector bro!")
		return
		
	var peluru = projectile_scene.instantiate()
	peluru.global_position = muzzle.global_position
	
	if player_target:
		var dir = (player_target.global_position - muzzle.global_position).normalized()
		peluru.direction = dir
		peluru.rotation = dir.angle()
	
	get_tree().current_scene.add_child(peluru)
	
	# Opsional: Mainkan Animasi Attack jika ada
	# anim.play("attack")

# --- LOGIKA TERLUKA & MATI (Sama kayak musuh melee) ---
func terluka(damage_masuk: float) -> void:
	hp -= damage_masuk
	if sfx_hit: AudioManager.play_sfx(sfx_hit)
	
	# --- TAMPILKAN DAMAGE POPUP ---
	if damage_popup_scene:
		var text = damage_popup_scene.instantiate()
		text.global_position = global_position
		get_tree().current_scene.add_child(text)
		text.start_text(damage_masuk, false)
	
	var prev_modulate = modulate
	modulate = Color.RED
	await get_tree().create_timer(0.1).timeout
	modulate = prev_modulate
	
	if hp <= 0:
		mati()

func mati() -> void:
	Global.kill_count += 1
	
	if essen_scene:
		var essen = essen_scene.instantiate()
		essen.global_position = global_position
		get_tree().current_scene.call_deferred("add_child", essen)
	queue_free()
