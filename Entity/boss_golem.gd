extends BossBase

#region Golem Stats
@export_group("Golem Settings")
@export var jarak_aman: float = 350.0
@export var sfx_attack: AudioStream
@export var projectile_scene: PackedScene = preload("res://Objects/batu_projectile.tscn")
#endregion

@onready var muzzle: Marker2D = $Muzzle

# State Skill
var is_casting: bool = false
var skill_mg_ready: bool = true
var skill_ult_ready: bool = true

func _ready() -> void:
	super._ready()
	var timer_mg = Timer.new()
	timer_mg.wait_time = 10.0
	timer_mg.one_shot = true
	timer_mg.timeout.connect(func(): skill_mg_ready = true)
	timer_mg.name = "TimerCooldownMG"
	add_child(timer_mg)
	
	var timer_ult = Timer.new()
	timer_ult.wait_time = 15.0
	timer_ult.one_shot = true
	timer_ult.timeout.connect(func(): skill_ult_ready = true)
	timer_ult.name = "TimerCooldownUlt"
	add_child(timer_ult)
	
	_basic_attack_loop()

func _physics_process(_delta: float) -> void:
	if is_dead or is_casting: return

	var hp_percent = (hp / max_hp) * 100.0

	# --- LOGIKA PRIORITAS SKILL ---
	if hp_percent <= 20.0 and skill_ult_ready:
		_skill_ultimate_batu_terbang()
		return
		
	if hp_percent <= 50.0 and skill_mg_ready:
		_skill_machine_gun()
		return

	if player_target:
		var jarak = get_dist_to_player()
		var dir = get_direction_to_player()
		
		anim.flip_h = player_target.global_position.x < global_position.x
		
		if jarak < jarak_aman: 
			velocity = -dir * speed 
		else: 
			velocity = Vector2.ZERO 
			
		move_and_slide()

# --- BASIC ATTACK (Batu Tunggal) ---
func _basic_attack_loop() -> void:
	while hp > 0:
		await get_tree().create_timer(2.0).timeout
		if not is_casting and player_target and not is_dead:
			if sfx_attack: AudioManager.play_sfx(sfx_attack)
			_spawn_peluru(player_target.global_position, 400, 0.0, Color.WHITE, false)

# --- SKILL 1: MACHINE GUN (HP < 50%) ---
func _skill_machine_gun() -> void:
	if not player_target: return
	
	is_casting = true
	skill_mg_ready = false 
	print("GOLEM: Machine Gun Mode!")
	modulate = Color(1.5, 1.2, 0.5)
	
	await get_tree().create_timer(1.0).timeout
	
	for i in range(25):
		if player_target and not is_dead:
			if sfx_attack: AudioManager.play_sfx(sfx_attack)
			
			var acak = randf_range(-0.2, 0.2)
			
			_spawn_peluru(player_target.global_position, 600, acak, Color.YELLOW, false)
			
		await get_tree().create_timer(0.1).timeout
	
	modulate = Color.WHITE
	is_casting = false
	
	if has_node("TimerCooldownMG"): $TimerCooldownMG.start()

# --- SKILL 2: ULTIMATE ORBIT (HP < 20%) ---
func _skill_ultimate_batu_terbang() -> void:
	is_casting = true
	skill_ult_ready = false
	print("GOLEM: ULTIMATE BATU!")
	modulate = Color.RED
	
	if sfx_attack: AudioManager.play_sfx(sfx_attack)
	
	var jumlah_batu = 8
	var list_batu = []
	var radius = 150.0
	
	# 1. Spawn Batu Orbit
	for i in range(jumlah_batu):
		var batu = projectile_scene.instantiate()
		batu.is_orbiting = true 
		add_child(batu) # Jadi anak boss dulu biar ikut gerak
		list_batu.append(batu)
	
	# 2. Fase Putar (Charging) selama 2 detik
	var timer_charge = 0.0
	var durasi_charge = 2.0
	
	while timer_charge < durasi_charge:
		if is_dead: break # Safety check
		for i in range(list_batu.size()):
			var batu = list_batu[i]
			if is_instance_valid(batu):
				# Rumus Orbit: Sudut awal + (Waktu * Kecepatan Putar)
				var sudut = (TAU / jumlah_batu) * i + (timer_charge * 4.0)
				batu.position = Vector2(cos(sudut), sin(sudut)) * radius
		
		timer_charge += get_process_delta_time()
		await get_tree().process_frame
	
	# 3. Fase Luncurkan ke Player
	var target_pos = Vector2.ZERO
	if player_target: target_pos = player_target.global_position
	
	print("GOLEM: LEMPAR!")
	if sfx_attack: AudioManager.play_sfx(sfx_attack)
	
	for batu in list_batu:
		if is_instance_valid(batu):
			# Lepas dari anak Boss, pindah ke World biar bebas gerak
			var pos_dunia = batu.global_position
			remove_child(batu)
			get_tree().current_scene.add_child(batu)
			
			batu.global_position = pos_dunia
			batu.modulate = Color.RED # Batu ultimate jadi merah
			
			# Panggil fungsi luncurkan di script projectile
			if batu.has_method("luncurkan"):
				batu.luncurkan(target_pos)
			
			await get_tree().create_timer(0.1).timeout # Jeda dikit biar gak numpuk
	
	is_casting = false
	modulate = Color.WHITE
	
	# Mulai timer cooldown ultimate
	if has_node("TimerCooldownUlt"): $TimerCooldownUlt.start()

# --- Helper Spawn Peluru ---
func _spawn_peluru(target_pos, speed_proj, spread_angle, warna, is_orbit_mode):
	if projectile_scene:
		var p = projectile_scene.instantiate()
		p.global_position = muzzle.global_position
		
		# Hitung arah dengan spread
		var dir = global_position.direction_to(target_pos).rotated(spread_angle)
		
		# Set properti projectile (Pastikan variabel di batu_projectile.gd sesuai)
		p.direction = dir
		p.rotation = dir.angle()
		p.speed = speed_proj
		p.modulate = warna
		p.is_orbiting = is_orbit_mode # Set false buat tembakan biasa
		
		get_tree().current_scene.call_deferred("add_child", p)
