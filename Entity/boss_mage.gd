extends BossBase

#region Boss Specific Stats
@export_group("Mage Specs")
@export var speed_kabur: float = 100.0
@export var speed_orbit: float = 50.0
@export var jarak_aman: float = 300.0
@export var sfx_attack: AudioStream
#endregion

@onready var muzzle: Marker2D = $Muzzle
@onready var aim_line: Line2D = $AimLine

var projectile_scene = preload("res://Objects/mage_projectile.tscn")
var is_casting: bool = false

func _ready() -> void:
	super._ready()
	$AttackTimer.timeout.connect(_pilih_serangan)

func _physics_process(_delta: float) -> void:
	if is_casting or is_dead: return 

	if player_target:
		var jarak = get_dist_to_player()
		var arah_ke_player = get_direction_to_player()
		
		muzzle.look_at(player_target.global_position)
		
		if jarak < jarak_aman: 
			velocity = -arah_ke_player * speed_kabur
		else:
			var arah_orbit = Vector2(-arah_ke_player.y, arah_ke_player.x)
			velocity = arah_orbit * speed_orbit
			
		anim.flip_h = player_target.global_position.x < global_position.x
		move_and_slide()

func _pilih_serangan() -> void:
	if is_casting or not player_target or is_dead: return
	
	var persentase_hp = (hp / max_hp) * 100.0
	var dadu = randf()
	
	if persentase_hp <= 20.0: _skill_snipe_ultimatum()
	elif persentase_hp <= 50.0:
		if dadu > 0.4: _skill_aoe_burst()
		else: _serangan_dasar()
	else: _serangan_dasar()

func _serangan_dasar() -> void:
	if sfx_attack: AudioManager.play_sfx(sfx_attack)
	anim.play("attack")
	_spawn_peluru(muzzle.rotation, 400)

func _skill_aoe_burst() -> void:
	is_casting = true
	print("BOSS: Charging AoE...")
	modulate = Color.YELLOW 
	await get_tree().create_timer(3.0).timeout
	
	if sfx_attack: AudioManager.play_sfx(sfx_attack)
	print("BOSS: EXPLOSION!")
	modulate = Color.WHITE
	
	for wave in range(3):
		if is_dead: break
		var jumlah_peluru = 12
		var step = TAU / jumlah_peluru
		for i in range(jumlah_peluru):
			var sudut = i * step
			_spawn_peluru(sudut, 300) 
		await get_tree().create_timer(0.5).timeout
	is_casting = false

func _skill_snipe_ultimatum() -> void:
	is_casting = true
	print("BOSS: SNIPER MODE!")
	modulate = Color.RED 
	
	for i in range(3):
		if is_dead: break
		aim_line.visible = true
		var timer_charge = 0.0
		
		while timer_charge < 5.0:
			if player_target:
				muzzle.look_at(player_target.global_position)
				aim_line.rotation = muzzle.rotation 
			timer_charge += get_process_delta_time()
			await get_tree().process_frame 
		
		aim_line.default_color = Color.WHITE 
		print("LOCKED!")
		await get_tree().create_timer(1.0).timeout
		
		if sfx_attack: AudioManager.play_sfx(sfx_attack)
		_spawn_peluru(muzzle.rotation, 1000) 
		
		aim_line.visible = false
		aim_line.default_color = Color(1, 0, 0, 0.5) 
		await get_tree().create_timer(0.5).timeout
	
	modulate = Color.WHITE
	is_casting = false

func _spawn_peluru(sudut_rotasi, kecepatan) -> void:
	if projectile_scene:
		var peluru = projectile_scene.instantiate()
		peluru.global_position = muzzle.global_position
		peluru.direction = Vector2.RIGHT.rotated(sudut_rotasi)
		peluru.rotation = sudut_rotasi
		peluru.speed = kecepatan
		get_tree().current_scene.add_child(peluru)
