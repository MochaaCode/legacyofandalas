extends BossBase

#region Boss Specific Stats
@export_group("Pohon Specs")
@export var projectile_scene: PackedScene = preload("res://Objects/mage_projectile.tscn")
@export var sfx_attack: AudioStream
#endregion

@onready var muzzle: Marker2D = $Muzzle

var is_casting: bool = false
var skill_1_ready: bool = true
var skill_2_ready: bool = true

func _ready() -> void:
	super._ready()
	anim.play("default") 
	
	$SkillTimer1.timeout.connect(func(): skill_1_ready = true)
	$SkillTimer2.timeout.connect(func(): skill_2_ready = true)
	_basic_attack_cycle()

func _physics_process(_delta: float) -> void:
	if is_casting or is_dead: return
	
	var hp_percent = (hp / max_hp) * 100.0
	
	if hp_percent < 20.0 and skill_2_ready:
		_skill_machine_gun()
		return
	if hp_percent < 50.0 and skill_1_ready:
		_skill_omni_shot()
		return
		
	if player_target:
		var dir = get_direction_to_player()
		velocity = dir * speed
		anim.flip_h = dir.x < 0
		move_and_slide()

func _basic_attack_cycle() -> void:
	while hp > 0:
		await get_tree().create_timer(1.5).timeout
		if not is_casting and player_target and not is_dead:
			if sfx_attack: AudioManager.play_sfx(sfx_attack)
			_spawn_peluru(player_target.global_position, 300, 0, Color.GREEN)

func _skill_omni_shot() -> void:
	is_casting = true
	skill_1_ready = false
	print("POHON: Akar Liar!")
	modulate = Color.GREEN
	await get_tree().create_timer(1.0).timeout
	
	if sfx_attack: AudioManager.play_sfx(sfx_attack)
	
	for w in range(3):
		if is_dead: break
		var jumlah_peluru = 12
		for i in range(jumlah_peluru):
			var sudut = (TAU / jumlah_peluru) * i
			var target_bayangan = global_position + Vector2(cos(sudut), sin(sudut)) * 100
			_spawn_peluru(target_bayangan, 250, 0, Color.BROWN)
		await get_tree().create_timer(0.4).timeout
	
	modulate = Color.WHITE
	is_casting = false
	anim.play("default")
	$SkillTimer1.start()

func _skill_machine_gun() -> void:
	if not player_target: return
	is_casting = true
	skill_2_ready = false
	print("POHON: Getah Beracun!")
	modulate = Color.PURPLE
	
	await get_tree().create_timer(1.5).timeout
	
	for i in range(30):
		if player_target and not is_dead:
			if sfx_attack: AudioManager.play_sfx(sfx_attack)
			var acak = randf_range(-0.2, 0.2)
			_spawn_peluru(player_target.global_position, 500, acak, Color.PURPLE)
		await get_tree().create_timer(0.1).timeout
	
	modulate = Color.WHITE
	is_casting = false
	anim.play("default")
	$SkillTimer2.start()

func _spawn_peluru(target_pos, speed_proj, spread_angle, warna) -> void:
	if projectile_scene:
		var p = projectile_scene.instantiate()
		p.global_position = muzzle.global_position
		
		var dir = global_position.direction_to(target_pos).rotated(spread_angle)
		p.direction = dir
		p.rotation = dir.angle()
		p.speed = speed_proj
		p.modulate = warna 
		
		get_tree().current_scene.call_deferred("add_child", p)
