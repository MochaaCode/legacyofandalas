extends CharacterBody2D

## Script Utama Pemain (Player Controller).

# --- SIGNALS ---
signal dash_recharge_progress(slot_index: int, progress_value: float)
signal dash_state_update(current_charges: int, is_exhausted: bool)
signal hp_updated(current: float, max_hp: float)

#region Export Variables
@export_group("Base Stats")
@export var speed: float = 150.0
@export var max_hp: float = 200.0

@export_group("Ability: Dash")
@export var dash_speed: float = 600.0
@export var dash_duration: float = 0.2
@export var max_dash_charges: int = 3
@export var dash_cooldown_time: float = 3.0

@export_group("Audio")
@export var sfx_rencong: AudioStream    
@export var sfx_piarik: AudioStream     
@export var sfx_sumpitan: AudioStream   
@export var sfx_kena_hit: AudioStream   
@export var sfx_game_over: AudioStream 
@export var sfx_level_up: AudioStream 
@export var sfx_dash: AudioStream 
#endregion

#region Internal Variables
@onready var hud = get_tree().current_scene.get_node_or_null("HUD")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var attack_timer: Timer = $AttackTimer

var panah_scene = preload("res://Objects/panah.tscn")
var sabetan_scene = preload("res://Objects/sabetan.tscn")

var current_hp: float
var current_dash_charges: int
var is_dashing: bool = false
var is_exhausted: bool = false
var dash_timer: float = 0.0
var recharge_timer: float = 0.0

var nama_senjata: String = "" 
var attack_range: float = 300.0 
var musuh_nempel: Array = [] 
var damage_interval: float = 0.5
var time_since_hit: float = 0.0
var weapon_level: int = 1
var base_damage_bonus: float = 0.0
var damage_tambahan: float = 0.0

var current_xp: int = 0
var current_level: int = 1
var xp_to_next_level: int = 100
var active_skills: Array = []
var max_skill_slots: int = 3

var ult_cooldown_time: float = 60.0
var ult_timer: float = 0.0
var is_ult_ready: bool = true
#endregion

func _ready() -> void:
	z_index = 0
	_init_stats()
	_init_hud()
	_init_weapon()
	
	var magnet = get_node_or_null("MagnetArea")
	if magnet:
		if not magnet.area_entered.is_connected(_on_magnet_detect_essen):
			magnet.area_entered.connect(_on_magnet_detect_essen)

func _physics_process(delta: float) -> void:
	if is_dashing:
		_handle_dash_movement(delta)
		return 
	_handle_normal_movement()

func _process(delta: float) -> void:
	_process_dash_recharge(delta)
	_process_contact_damage(delta)
	_process_ultimate_cooldown(delta)

#region Initialization
func _init_stats() -> void:
	current_hp = max_hp
	current_dash_charges = max_dash_charges

func _init_hud() -> void:
	await get_tree().process_frame 
	_update_hud_dash_state()
	
	if hud:
		if hud.has_method("update_hp_ui"): hud.update_hp_ui(current_hp, max_hp)
		if hud.has_method("update_xp_ui"): hud.update_xp_ui(current_xp, xp_to_next_level)
		if hud.has_method("update_level_ui"): hud.update_level_ui(current_level)
		if hud.has_method("update_dash_ui"): hud.update_dash_ui(current_dash_charges, max_dash_charges, is_exhausted)

func _init_weapon() -> void:
	nama_senjata = Global.selected_weapon
	_update_attack_speed()
	
	attack_timer.start() 
	if not attack_timer.timeout.is_connected(_on_attack_timer_timeout):
		attack_timer.timeout.connect(_on_attack_timer_timeout)

func _update_attack_speed() -> void:
	var base_time = 1.0
	match nama_senjata:
		"rencong": base_time = 0.3
		"piarik": base_time = 1.0
		"sumpitan": base_time = 0.5
	if nama_senjata == "piarik" and weapon_level >= 3: base_time = base_time / 1.5
	attack_timer.wait_time = base_time
#endregion

#region Movement
func _handle_dash_movement(delta: float) -> void:
	dash_timer -= delta
	_spawn_ghost_effect()
	if dash_timer <= 0:
		is_dashing = false
		velocity = Vector2.ZERO
	move_and_slide()

func _spawn_ghost_effect() -> void:
	var ghost = anim.duplicate()
	ghost.modulate.a = 0.3
	get_tree().current_scene.add_child(ghost)
	ghost.global_position = global_position
	ghost.play(anim.animation)
	ghost.frame = anim.frame
	ghost.flip_h = anim.flip_h
	var tween = create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.2)
	tween.tween_callback(ghost.queue_free)

func _handle_normal_movement() -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	if Input.is_action_just_pressed("dash"):
		_try_start_dash(direction)
		if is_dashing: 
			move_and_slide()
			return
	
	if direction:
		velocity = direction * speed
		anim.play("run_" + nama_senjata)
		anim.flip_h = direction.x < 0
	else:
		velocity = Vector2.ZERO
		anim.play("run_" + nama_senjata)
		anim.stop() 
		anim.frame = 0
	move_and_slide()

func _try_start_dash(move_dir: Vector2) -> void:
	if is_exhausted: return
	if current_dash_charges > 0: _execute_dash(move_dir)

func _execute_dash(dir: Vector2) -> void:
	current_dash_charges -= 1
	is_dashing = true
	dash_timer = dash_duration
	var dash_dir = dir
	if dash_dir == Vector2.ZERO: dash_dir = Vector2.LEFT if anim.flip_h else Vector2.RIGHT
	velocity = dash_dir * dash_speed
	
	if sfx_dash: AudioManager.play_sfx(sfx_dash)
	if current_dash_charges == 0: is_exhausted = true
	_update_hud_dash_state()

func _process_dash_recharge(delta: float) -> void:
	if current_dash_charges < max_dash_charges:
		recharge_timer += delta
		var slot_index = current_dash_charges
		var progress = recharge_timer / dash_cooldown_time
		if hud and hud.has_method("animate_dash_recharge"):
			hud.animate_dash_recharge(slot_index, progress)
		if recharge_timer >= dash_cooldown_time:
			recharge_timer = 0.0
			current_dash_charges += 1
			if hud: hud.animate_dash_recharge(slot_index, 1.0)
			if is_exhausted and current_dash_charges == max_dash_charges: is_exhausted = false
			_update_hud_dash_state()

func _update_hud_dash_state() -> void:
	if hud and hud.has_method("update_dash_ui"):
		hud.update_dash_ui(current_dash_charges, max_dash_charges, is_exhausted)
#endregion

#region Combat
func _on_attack_timer_timeout() -> void:
	var target_pos = _get_attack_target()
	if target_pos == Vector2.INF: return 
	var sfx_map = {"rencong": sfx_rencong, "piarik": sfx_piarik, "sumpitan": sfx_sumpitan}
	var sound = sfx_map.get(nama_senjata)
	if sound: AudioManager.play_sfx(sound)
	if nama_senjata == "sumpitan": _spawn_panah_multishot(target_pos) 
	else: _spawn_sabetan_combo(target_pos, nama_senjata)

func _get_attack_target() -> Vector2:
	if Global.use_manual_aim: return get_global_mouse_position()
	var musuh = _cari_musuh_terdekat()
	if musuh: return musuh.global_position
	return Vector2.INF

func _cari_musuh_terdekat() -> Node2D:
	var musuh_semua = get_tree().get_nodes_in_group("enemy")
	var target = null
	var jarak_terpendek = attack_range
	for musuh in musuh_semua:
		var jarak = global_position.distance_to(musuh.global_position)
		if jarak < jarak_terpendek:
			jarak_terpendek = jarak
			target = musuh
	return target

func _spawn_panah_multishot(target_pos: Vector2) -> void:
	var jumlah_peluru = 1
	if weapon_level == 2: jumlah_peluru = 2
	elif weapon_level == 3: jumlah_peluru = 3
	var arc = 15.0
	var start_angle = - (arc * (jumlah_peluru - 1)) / 2.0
	for i in range(jumlah_peluru):
		if not panah_scene: continue
		var panah = panah_scene.instantiate()
		panah.global_position = muzzle.global_position
		var angle_offset = deg_to_rad(start_angle + (i * arc))
		var arah_base = (target_pos - muzzle.global_position).angle()
		panah.rotation = arah_base + angle_offset
		if "damage" in panah: panah.damage = 10 + base_damage_bonus + damage_tambahan
		get_tree().current_scene.add_child(panah)

func _spawn_sabetan_combo(target_pos: Vector2, tipe_senjata: String) -> void:
	_create_sabetan(target_pos, tipe_senjata, 0.0)
	if tipe_senjata == "rencong" and weapon_level >= 3:
		await get_tree().create_timer(0.1).timeout
		_create_sabetan(target_pos, tipe_senjata, 0.2)

func _create_sabetan(target_pos: Vector2, tipe_senjata: String, rotasi_offset: float) -> void:
	if not sabetan_scene: return
	var sabetan = sabetan_scene.instantiate()
	sabetan.global_position = muzzle.global_position
	var arah = (target_pos - muzzle.global_position).angle()
	sabetan.rotation = arah + rotasi_offset
	get_tree().current_scene.add_child(sabetan)
	var total_damage = 0
	if tipe_senjata == "rencong": total_damage = 15 + base_damage_bonus + damage_tambahan
	elif tipe_senjata == "piarik": total_damage = 30 + base_damage_bonus + damage_tambahan
	sabetan.atur_serangan(tipe_senjata, total_damage)
#endregion

#region Upgrade & Stats
func upgrade_senjata_aktif() -> void:
	if weapon_level < 3:
		weapon_level += 1
		print("Senjata Upgrade ke Level: ", weapon_level)
		_apply_weapon_stats_bonus()
	else:
		print("Senjata Max Level! Bonus Heal.") 
		terima_heal(20)

func _apply_weapon_stats_bonus() -> void:
	base_damage_bonus = 0
	match nama_senjata:
		"rencong": if weapon_level >= 2: base_damage_bonus += 10
		"piarik": 
			if weapon_level >= 2: base_damage_bonus += 20
			_update_attack_speed() 
		"sumpitan": 
			if weapon_level >= 2: base_damage_bonus += 5
			if weapon_level >= 3: base_damage_bonus += 5 

func tambah_skill(id_skill: String) -> void:
	var data = Global.skill_database.get(id_skill)
	if not data: return
	
	# --- LOGIKA FILTER ICON HUD ---
	if data.type == "active":
		if hud and hud.has_method("add_or_update_passive_icon"):
			var next_level = 1
			if has_node(id_skill):
				next_level = get_node(id_skill).level + 1
			
			hud.add_or_update_passive_icon(data["icon"], next_level)
	
	# --- EKSEKUSI EFEK SKILL ---
	match data.type:
		"instant":
			if id_skill == "pemulihan": terima_heal(50)
		"upgrade_weapon":
			upgrade_senjata_aktif()
		"stat_up":
			if id_skill == "movement_speed": speed += 15
		"active":
			_equip_active_skill(id_skill, data)

func _equip_active_skill(id_skill: String, data: Dictionary) -> void:
	if has_node(id_skill):
		var skill_node = get_node(id_skill)
		skill_node.naik_level()
		return
	if active_skills.size() >= max_skill_slots: return
	var scene = load(data["scene"]).instantiate()
	scene.name = id_skill 
	add_child(scene)
	active_skills.append(id_skill)

func level_up() -> void:
	current_level += 1
	current_xp = 0 
	xp_to_next_level += 50
	if sfx_level_up: AudioManager.play_sfx(sfx_level_up)
	if hud:
		if hud.has_method("update_level_ui"): hud.update_level_ui(current_level)
		if hud.has_method("update_xp_ui"): hud.update_xp_ui(current_xp, xp_to_next_level)
	var menu = get_tree().current_scene.get_node_or_null("LevelUp")
	if menu: menu.munculkan_menu()

func tambah_xp(nilai: int) -> void:
	current_xp += nilai
	if hud and hud.has_method("update_xp_ui"):
		hud.update_xp_ui(current_xp, xp_to_next_level)
	if current_xp >= xp_to_next_level: 
		level_up()

func upgrade_damage() -> void: damage_tambahan += 5
#endregion

#region Health
func _process_contact_damage(delta: float) -> void:
	if musuh_nempel.size() > 0:
		time_since_hit += delta
		if time_since_hit >= damage_interval:
			terima_damage(10)
			time_since_hit = 0.0 

func terima_damage(nilai: float) -> void:
	current_hp -= nilai
	if hud and hud.has_method("update_hp_ui"):
		hud.update_hp_ui(current_hp, max_hp)
	anim.modulate = Color.RED
	if sfx_kena_hit and current_hp > 0: AudioManager.play_sfx(sfx_kena_hit)
	var tween = create_tween()
	tween.tween_property(anim, "modulate", Color.WHITE, 0.1)
	if current_hp <= 0: game_over()

func terima_heal(nilai: float) -> void:
	current_hp = min(current_hp + nilai, max_hp)
	if hud and hud.has_method("update_hp_ui"):
		hud.update_hp_ui(current_hp, max_hp)

func game_over() -> void:
	AudioManager.stop_music() 
	if sfx_game_over: AudioManager.play_sfx(sfx_game_over)
	get_tree().paused = true
	if hud and hud.has_method("tampilkan_game_over"): 
		hud.tampilkan_game_over()

func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy") and not musuh_nempel.has(body): musuh_nempel.append(body)

func _on_hurtbox_body_exited(body: Node2D) -> void:
	if body.is_in_group("enemy") and musuh_nempel.has(body): musuh_nempel.erase(body)

func _on_magnet_detect_essen(area_essen):
	if area_essen.has_method("terhisap_magnet"):
		area_essen.terhisap_magnet(self)
#endregion

#region Ultimate Logic
func _process_ultimate_cooldown(delta: float) -> void:
	if not is_ult_ready:
		ult_timer -= delta
		
		if hud and hud.has_method("update_ultimate_cooldown"):
			hud.update_ultimate_cooldown(ult_timer, ult_cooldown_time)
		
		if ult_timer <= 0:
			is_ult_ready = true
			if hud and hud.has_method("update_ultimate_cooldown"):
				hud.update_ultimate_cooldown(0, ult_cooldown_time)
			print("ULTIMATE READY!")

func use_ultimate() -> void:
	if not is_ult_ready: 
		print("Ultimate belum siap!")
		return
	
	is_ult_ready = false
	ult_timer = ult_cooldown_time
	print("ULTIMATE ACTIVATED: ", nama_senjata)
	
	# Mainkan Suara Ulti (Jika ada)
	# if sfx_ultimate: AudioManager.play_sfx(sfx_ultimate)
	
	match nama_senjata:
		"rencong": _ult_rencong()
		"piarik": _ult_piarik()
		"sumpitan": _ult_sumpitan()

# --- SKILL 1: RENCONG (OMNISLASH / FRENZY) ---
func _ult_rencong() -> void:
	print("Rencong: MODE TEBASAN TERBANG!")
	
	var duration = 5.0
	var tick_rate = 0.15 # Nembak cepet (mirip machine gun tapi slash)
	var timer = 0.0
	
	# Load script projectile yang baru kita buat
	var script_projectile = load("res://Objects/slash_projectile.gd")
	
	while timer < duration:
		if current_hp <= 0: break
		
		# Cari target, kalau gak ada target, tembak lurus sesuai arah hadap player
		var target = _cari_musuh_terdekat()
		var target_dir = Vector2.RIGHT
		
		if target:
			target_dir = global_position.direction_to(target.global_position)
		else:
			# Kalau gak ada musuh, tembak ke arah mouse atau arah jalan
			target_dir = (get_global_mouse_position() - global_position).normalized()
		
		# Spawn Sabetan
		if sabetan_scene:
			var slash = sabetan_scene.instantiate()
			slash.global_position = muzzle.global_position
			slash.rotation = target_dir.angle()
			
			# --- TRIK SUNTIK SCRIPT ---
			# Kita ganti script bawaan (melee) dengan script projectile (terbang)
			slash.set_script(script_projectile)
			
			# Set properti script baru
			slash.direction = target_dir
			slash.damage = 40 + damage_tambahan # Base damage ulti + upgrade
			
			get_tree().current_scene.call_deferred("add_child", slash)
			
			# Audio Slash (Opsional, biar berisik enak)
			# if sfx_rencong: AudioManager.play_sfx(sfx_rencong)
			
		await get_tree().create_timer(tick_rate).timeout
		timer += tick_rate

# --- SKILL 2: PIARIK (GOLDEN POWER) ---
func _ult_piarik() -> void:
	print("Piarik: MODE RAJA EMAS!")
	
	var old_bonus = base_damage_bonus
	
	base_damage_bonus += 50
	damage_tambahan *= 3
	
	modulate = Color(2, 1.5, 0.5) 
	scale = Vector2(1.2, 1.2)
	
	await get_tree().create_timer(5.0).timeout
	
	base_damage_bonus = old_bonus
	damage_tambahan /= 3
	modulate = Color.WHITE
	scale = Vector2(1, 1)
	print("Piarik: Mode Normal.")

# --- SKILL 3: SUMPITAN (HOMING MISSILE) ---
func _ult_sumpitan() -> void:
	print("Sumpitan: PANAH BERACUN!")
	
	for i in range(50):
		if not panah_scene: break
		
		var panah = panah_scene.instantiate()
		panah.global_position = muzzle.global_position
		
		var spread_angle = randf_range(-PI, PI)
		panah.rotation = spread_angle
		
		panah.set_script(load("res://Objects/homing_arrow.gd")) 
		
		var targets = get_tree().get_nodes_in_group("enemy")
		if targets.size() > 0:
			panah.target = targets.pick_random()
		
		get_tree().current_scene.call_deferred("add_child", panah)
		await get_tree().create_timer(0.1).timeout
#endregion
