extends BossBase

#region Boss Specific Settings
@export_group("Summoner Settings")
@export var speed_kabur: float = 120.0
@export var sfx_summon: AudioStream # Audio unik summone
@export var jarak_aman_min: float = 250.0
@export var jarak_aman_max: float = 400.0
#endregion

@onready var efek_summon: AnimatedSprite2D = $EfekSummon
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var is_casting_skill: bool = false
var minion_scene = preload("res://Entity/musuh_tengkorak_pedang.tscn")

func _ready() -> void:
	super._ready() # <--- PENTING: Panggil _ready milik Bapak dulu!
	
	if efek_summon: efek_summon.visible = false
	if has_node("SkillTimer"):
		$SkillTimer.timeout.connect(_on_skill_timer_timeout)

func _physics_process(_delta: float) -> void:
	# Kita pake variabel 'is_dead' dari bapak
	if is_casting_skill or is_dead: return 

	if player_target:
		_handle_movement_logic()

# Override fungsi terluka bapak karena Summoner gak bisa dilukai pas casting
func terluka(damage: float) -> void:
	if is_casting_skill: return
	super.terluka(damage) # <--- Panggil logika terluka standar bapak

func _handle_movement_logic() -> void:
	var jarak = get_dist_to_player() # Pake helper function bapak
	var arah = get_direction_to_player()
	
	if jarak < jarak_aman_min:
		velocity = -arah * speed_kabur
	elif jarak >= jarak_aman_min and jarak <= jarak_aman_max:
		# Pake variabel 'speed' dari bapak (sebagai speed_jalan)
		var arah_orbit = Vector2(-arah.y, arah.x)
		velocity = arah_orbit * speed 
	else:
		velocity = arah * speed
		
	anim.flip_h = player_target.global_position.x < global_position.x
	anim.play("default")
	move_and_slide()

func _on_skill_timer_timeout() -> void:
	if not player_target or is_dead: return
	
	is_casting_skill = true
	print("BOSS: Ritual Dimulai...")
	if sfx_summon: AudioManager.play_sfx(sfx_summon)
	
	anim.play("default")
	if efek_summon:
		efek_summon.visible = true
		efek_summon.play("default")
	
	anim.modulate.a = 0.5
	collision_shape.set_deferred("disabled", true)
	
	await get_tree().create_timer(2.0).timeout
	_panggil_pasukan()
	
	if efek_summon:
		efek_summon.visible = false
		efek_summon.stop()
	
	anim.modulate.a = 1.0
	collision_shape.set_deferred("disabled", false)
	is_casting_skill = false

func _panggil_pasukan() -> void:
	var jumlah_summon = 5
	var radius_spawn = 100.0
	for i in range(jumlah_summon):
		if minion_scene:
			var keroco = minion_scene.instantiate()
			var sudut = (TAU / jumlah_summon) * i
			var offset = Vector2(cos(sudut), sin(sudut)) * radius_spawn
			keroco.global_position = global_position + offset
			get_tree().current_scene.call_deferred("add_child", keroco)
