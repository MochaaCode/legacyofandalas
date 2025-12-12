extends Area2D

# --- STATS SLASH TERBANG ---
var speed: float = 700.0 
var damage: float = 40.0
var direction: Vector2 = Vector2.RIGHT
var life_time: float = 2.0 

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

# REFERENSI COLLISION SHAPE (PENTING!)
@onready var collision_rencong = $ShapeRencong 

func _ready() -> void:
	# 1. Mainkan Animasi
	if anim: 
		anim.play("rencong")
	
	# 2. AKTIFKAN COLLISION (INI FIX-NYA)
	if collision_rencong:
		collision_rencong.set_deferred("disabled", false)
	else:
		printerr("CRITICAL ERROR: Node 'ShapeRencong' tidak ditemukan di sabetan!")
	
	# 3. Setup Timer Hapus
	await get_tree().create_timer(life_time).timeout
	queue_free()
	
	# 4. Connect Signal
	# Cek apakah signal sudah connect (biar gak double kalau sabetan.tscn punya koneksi bawaan)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	# Cek apakah yang ditabrak Musuh
	if body.is_in_group("enemy"):
		if body.has_method("terluka"):
			# Debug Print biar lu yakin kena
			print("SLASH KENA MUSUH: ", body.name) 
			body.terluka(damage)
		
		# Efek Hit
		set_physics_process(false) # Stop gerak
		if collision_rencong: collision_rencong.set_deferred("disabled", true) # Matikan collision biar ga hit 2x
		
		if anim: 
			anim.modulate = Color(5, 5, 5) # Flash Putih Terang
			
		await get_tree().create_timer(0.05).timeout
		queue_free()
		
	# Hapus kalau kena tembok (Group 'world')
	elif body.is_in_group("world"):
		queue_free()
