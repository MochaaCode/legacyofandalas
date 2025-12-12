extends BossBase

#region Boss Specific Stats
@export_group("Reaper Specs")
@export var minion_scene: PackedScene 
@export var sfx_attack: AudioStream 
@export var sfx_summon: AudioStream 
#endregion

@onready var slash_area: Area2D = $SlashArea
@onready var slash_visual: AnimatedSprite2D = $SlashArea/SlashVisual 
@onready var summon_timer: Timer = $SummonTimer
@onready var slash_timer: Timer = $SlashTimer

var is_casting: bool = false
var slash_ready: bool = true

func _ready() -> void:
	super._ready()
	anim.play("default")
	
	if slash_visual:
		slash_visual.visible = false
		slash_visual.z_index = 10 
		
	$SummonTimer.timeout.connect(_skill_summon_minion)
	$SlashTimer.timeout.connect(func(): slash_ready = true)
	
	slash_area.monitoring = false
	if not slash_area.body_entered.is_connected(_on_slash_hit):
		slash_area.body_entered.connect(_on_slash_hit)

func _physics_process(_delta: float) -> void:
	if is_casting or is_dead: 
		velocity = Vector2.ZERO 
		return
		
	if not player_target: return
	
	# Trigger Skill Slash (HP < 50%)
	if hp < (max_hp * 0.5) and slash_ready:
		var dist = get_dist_to_player()
		if dist < 300.0: 
			_skill_death_scythe()
			return

	var dir = get_direction_to_player()
	velocity = dir * speed
	anim.flip_h = dir.x < 0
	move_and_slide()

# --- SKILL 1: SUMMON ---
func _skill_summon_minion() -> void:
	if is_casting or not player_target or is_dead: return
	
	is_casting = true
	print("REAPER: Casting Summon...")
	
	var prev_modulate = anim.modulate
	anim.modulate = Color(0.5, 0, 1) # Ungu
	
	if sfx_summon: AudioManager.play_sfx(sfx_summon)
	await get_tree().create_timer(1.0).timeout
	
	print("REAPER: Pasukan Bangkit!")
	if minion_scene and not is_dead:
		for i in range(3):
			var minion = minion_scene.instantiate()
			var offset = Vector2(randf_range(-150, 150), randf_range(-150, 150))
			minion.global_position = global_position + offset
			get_tree().current_scene.call_deferred("add_child", minion)
	
	anim.modulate = prev_modulate
	is_casting = false

# --- SKILL 2: SLASH ---
func _skill_death_scythe() -> void:
	is_casting = true
	slash_ready = false
	print("REAPER: Persiapan Menebas...")
	
	var aim_dir = get_direction_to_player()
	slash_area.rotation = aim_dir.angle()
	
	if slash_visual:
		slash_visual.visible = true
		slash_visual.stop()
		slash_visual.frame = 0
		slash_visual.modulate = Color(1, 0, 0, 0.5)
	
	await get_tree().create_timer(1.0).timeout
	if is_dead: return # Cek kalau mati pas lagi casting
	
	print("REAPER: SLASH!!")
	if sfx_attack: AudioManager.play_sfx(sfx_attack)
	
	slash_area.monitoring = true 
	
	if slash_visual:
		slash_visual.modulate = Color(1, 1, 1, 1)
		slash_visual.play("slash") 
		await slash_visual.animation_finished
		slash_visual.visible = false
	else:
		await get_tree().create_timer(0.3).timeout
	
	slash_area.monitoring = false
	is_casting = false
	
	anim.play("default")
	slash_timer.start()

func _on_slash_hit(body) -> void:
	if body.is_in_group("player") and body.has_method("terima_damage"):
		body.terima_damage(50)
