extends Node2D

## World Manager: Mengatur pacing level, wave event, dan boss fight.

#region Configuration
@export_category("Level Setup")
@export var nama_panggung_map: String = "Nama Map Default"
@export var spawn_rate: float = 0.5 # Default spawn rate lebih cepat

@export_category("Enemy Variants")
# Masukkan 4 scene keroco urut dari yang terlemah ke terkuat
@export var mob_variants: Array[PackedScene] = [] 

@export_category("Boss Scenes")
@export var boss_mid_scene: PackedScene
@export var boss_final_scene: PackedScene

@export_category("Audio")
@export var bgm_level: AudioStream
@export var bgm_victory: AudioStream
#endregion

#region Internal Variables
var wave_time: float = 0.0
var current_phase: int = 1 # 1 = Pre-Mid Boss, 2 = Pre-Final Boss
var is_boss_active: bool = false 
var is_event_active: bool = false # Biar mob biasa gak spawn pas event stampede

# Flags Event (Reset setiap fase)
var events_triggered = {
	20: false, 40: false, 60: false, # Horde Lingkaran
	80: false, 100: false, 120: false, # Stampede Barisan
	150: false # Boss Spawn
}
#endregion

func _ready() -> void:
	$MobTimer.wait_time = spawn_rate
	$MobTimer.start()
	
	if bgm_level:
		AudioManager.play_music(bgm_level)
		
	# Validasi varian musuh
	if mob_variants.size() < 4:
		printerr("WARNING: Masukkan minimal 4 varian musuh di Inspector dunia.gd!")

func _process(delta: float) -> void:
	if "total_play_time" in Global:
		Global.total_play_time += delta
	
	if is_boss_active: return
	
	wave_time += delta
	_cek_timeline_event()

# --- LOGIKA TIMELINE (Jantung Permainan) ---
func _cek_timeline_event() -> void:
	var t = int(wave_time)
	
	# 1. HORDE LINGKARAN (Detik 20, 40, 60)
	if (t == 20 or t == 40 or t == 60) and not events_triggered[t]:
		spawn_horde_lingkaran()
		events_triggered[t] = true
		
	# 2. STAMPEDE BARISAN (Detik 80, 100, 120)
	elif t == 80 and not events_triggered[80]:
		start_stampede_satu_sisi() # Kanan -> Kiri
		events_triggered[80] = true
	elif t == 100 and not events_triggered[100]:
		start_stampede_silang() # Kanan <-> Kiri
		events_triggered[100] = true
	elif t == 120 and not events_triggered[120]:
		start_stampede_hujan() # Atas -> Bawah
		events_triggered[120] = true
		
	# 3. BOSS SPAWN (Detik 150)
	elif t >= 150 and not events_triggered[150]:
		if current_phase == 1:
			spawn_boss(boss_mid_scene, 1)
		elif current_phase == 2:
			# Karena ini fase akhir, kita set target final boss di menit ke-5 total (300s)
			# Phase 1 (150s) + Phase 2 (150s) = 300s.
			spawn_boss(boss_final_scene, 2)
		events_triggered[150] = true

# --- SPAWN MUSUH BIASA (Mob Timer) ---
func _on_mob_timer_timeout() -> void:
	if is_boss_active or is_event_active: return
	
	var player = get_tree().get_first_node_in_group("player")
	if not player or mob_variants.is_empty(): return
	
	# LOGIKA VARIASI MUSUH
	var mob_scene_to_spawn = null
	
	# Tentukan index varian berdasarkan waktu & fase
	# Phase 1: 0-40 (V1), 41-80 (V2), 81-150 (V1+V2)
	# Phase 2: 0-40 (V3), 41-80 (V4), 81-150 (V3+V4)
	
	var base_idx = 0 if current_phase == 1 else 2
	
	if wave_time <= 40.0:
		mob_scene_to_spawn = mob_variants[base_idx] # V1 atau V3
	elif wave_time <= 80.0:
		if mob_variants.size() > base_idx + 1:
			mob_scene_to_spawn = mob_variants[base_idx + 1] # V2 atau V4
	else:
		# Campuran
		var variants = [mob_variants[base_idx]]
		if mob_variants.size() > base_idx + 1:
			variants.append(mob_variants[base_idx + 1])
		mob_scene_to_spawn = variants.pick_random()
	
	if mob_scene_to_spawn:
		var musuh = mob_scene_to_spawn.instantiate()
		
		# Buff HP Sedikit (+10 sesuai request)
		if "max_hp" in musuh: musuh.max_hp += 10.0
		if "hp" in musuh: musuh.hp = musuh.max_hp
		
		var sudut = randf() * TAU
		var radius_spawn = 550.0 # Diluar layar dikit
		var posisi = player.global_position + Vector2(cos(sudut), sin(sudut)) * radius_spawn
		musuh.global_position = posisi
		add_child(musuh)

# --- EVENT 1: HORDE LINGKARAN (Mustahil Dibunuh, Despawn Otomatis) ---
func spawn_horde_lingkaran() -> void:
	print("EVENT: Horde Lingkaran Spawn!")
	var player = get_tree().get_first_node_in_group("player")
	if not player or mob_variants.is_empty(): return
	
	var jumlah = 40
	var radius = 450.0
	var varian = mob_variants[0] if current_phase == 1 else mob_variants[2]
	
	for i in range(jumlah):
		var musuh = varian.instantiate()
		
		# BUFF GILA-GILAAN (Biar player lari)
		musuh.max_hp *= 50 # HP Tebal banget
		musuh.hp = musuh.max_hp
		musuh.speed *= 0.6 # Agak lambat biar bisa dikiting
		musuh.scale = Vector2(1.3, 1.3)
		musuh.modulate = Color.DARK_RED
		
		var sudut = (TAU / jumlah) * i
		var offset = Vector2(cos(sudut), sin(sudut)) * radius
		musuh.global_position = player.global_position + offset
		add_child(musuh)
		
		# LOGIKA DESPAWN (Hilang setelah 8 detik)
		# Kita pakai lambda function kecil buat timer destroy
		get_tree().create_timer(8.0).timeout.connect(func():
			if is_instance_valid(musuh):
				# Efek visual dikit pas ilang
				var tween = create_tween()
				tween.tween_property(musuh, "modulate:a", 0.0, 0.5)
				tween.tween_callback(musuh.queue_free)
		)

# --- EVENT 2: STAMPEDE (Barisan Lurus) ---
# Helper function untuk bikin musuh lari lurus
func _spawn_stampede_unit(pos: Vector2, arah: Vector2, varian_idx: int) -> void:
	if mob_variants.size() <= varian_idx: return
	var musuh = mob_variants[varian_idx].instantiate()
	
	musuh.global_position = pos
	musuh.max_hp *= 100 # Sangat tebal
	musuh.hp = musuh.max_hp
	musuh.speed *= 3.0 # Lari Kebut!
	
	# SUNTIK SCRIPT MANUAL BIAR LARI LURUS (Override behavior musuh.gd)
	# Kita matikan physics process bawaan musuh.gd yang ngejar player
	musuh.set_physics_process(false) 
	
	# Kita tambahkan child node timer buat gerakin manual simpel
	var mover = Node.new()
	mover.name = "StampedeMover"
	mover.set_script(load("res://Scripts/stampede_mover.gd")) # Nanti kita buat script kecil ini
	# Atau cara kotor: pake tween movement
	
	add_child(musuh)
	
	# Logika gerak lurus pake Tween (Lebih ringan daripada physics)
	var tween = create_tween()
	var target_pos = pos + (arah * 2000.0) # Jauh ke seberang layar
	var durasi = 4.0 # Seberapa cepat dia nyebrang
	tween.tween_property(musuh, "global_position", target_pos, durasi)
	tween.tween_callback(musuh.queue_free)

# A. Kanan ke Kiri (5 Detik)
func start_stampede_satu_sisi() -> void:
	print("EVENT: Stampede Kanan -> Kiri")
	is_event_active = true
	var player = get_tree().get_first_node_in_group("player")
	if !player: return
	
	var varian_idx = 1 if current_phase == 1 else 3
	var center_y = player.global_position.y
	
	for i in range(5): # 5 Gelombang (per detik)
		await get_tree().create_timer(1.0).timeout
		if is_boss_active: break
		
		# Spawn 1 Garis Vertikal di Kanan
		for row in range(-5, 6): # 11 Baris
			var pos = Vector2(player.global_position.x + 900, center_y + (row * 80))
			_spawn_stampede_unit(pos, Vector2.LEFT, varian_idx)
			
	is_event_active = false

# B. Silang (5 Detik)
func start_stampede_silang() -> void:
	print("EVENT: Stampede Silang")
	is_event_active = true
	var player = get_tree().get_first_node_in_group("player")
	if !player: return
	
	var varian_idx = 1 if current_phase == 1 else 3
	var center_y = player.global_position.y
	
	for i in range(5):
		await get_tree().create_timer(1.0).timeout
		if is_boss_active: break
		
		# Kanan -> Kiri (Baris Ganjil)
		for row in range(-5, 6, 2): 
			var pos = Vector2(player.global_position.x + 900, center_y + (row * 80))
			_spawn_stampede_unit(pos, Vector2.LEFT, varian_idx)
			
		# Kiri -> Kanan (Baris Genap)
		for row in range(-4, 6, 2):
			var pos = Vector2(player.global_position.x - 900, center_y + (row * 80))
			_spawn_stampede_unit(pos, Vector2.RIGHT, varian_idx)

	is_event_active = false

# C. Hujan / Atas ke Bawah (10 Detik)
func start_stampede_hujan() -> void:
	print("EVENT: Stampede Hujan")
	is_event_active = true
	var player = get_tree().get_first_node_in_group("player")
	if !player: return
	
	var varian_idx = 1 if current_phase == 1 else 3
	var center_x = player.global_position.x
	
	for i in range(10): # 10 Detik
		await get_tree().create_timer(1.0).timeout
		if is_boss_active: break
		
		var is_ganjil = (i % 2 != 0)
		
		# Spawn Horizontal di Atas
		for col in range(-8, 9):
			if is_ganjil and col % 2 == 0: continue # Selang seling
			if not is_ganjil and col % 2 != 0: continue
			
			var pos = Vector2(center_x + (col * 80), player.global_position.y - 600)
			_spawn_stampede_unit(pos, Vector2.DOWN, varian_idx)
			
	is_event_active = false

# --- LOGIKA BOSS ---
func spawn_boss(scene_boss, tipe):
	is_boss_active = true
	$MobTimer.stop()
	get_tree().call_group("enemy", "queue_free") # Hapus semua keroco
	
	if scene_boss:
		var boss = scene_boss.instantiate()
		var player = get_tree().get_first_node_in_group("player")
		if player:
			boss.global_position = player.global_position + Vector2(400, 0)
		boss.tree_exited.connect(func(): _on_boss_defeated(tipe))
		call_deferred("add_child", boss)

func _on_boss_defeated(tipe):
	is_boss_active = false
	
	if tipe == 1:
		print("MID BOSS KALAH! MEMULAI FASE 2...")
		current_phase = 2
		wave_time = 0.0 # Reset waktu biar logic event 20,40,60 jalan lagi
		# Reset Flags
		for k in events_triggered.keys(): events_triggered[k] = false
		
		$MobTimer.start()
		
	elif tipe == 2:
		_level_complete()

func _level_complete():
	print("VICTORY!!")
	if has_node("HUD"): await $HUD.tutup_tirai()
	
	AudioManager.stop_music()
	if bgm_victory: AudioManager.play_music(bgm_victory)
	
	Global.save_score_to_leaderboard(nama_panggung_map)
	
	get_tree().paused = true
	await get_tree().create_timer(3.0).timeout
	get_tree().paused = false
	get_tree().change_scene_to_file("res://UI/victory_screen.tscn")
