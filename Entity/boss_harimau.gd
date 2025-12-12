extends BossBase

#region Boss Specific Stats
@export_group("Harimau Specs")
@export var speed_dash: float = 500.0 
@export var sfx_dash: AudioStream
#endregion

@onready var dash_line: Line2D = $DashLine 

# State
var is_preparing_dash: bool = false 
var is_dashing: bool = false
var vector_dash: Vector2 = Vector2.ZERO 

# List korban tabrak lari (biar gak kena damage berkali-kali dalam 1 dash)
var korban_dash: Array = [] 

func _ready() -> void:
	super._ready() # Panggil init Bapak
	
	if has_node("DashTimer"):
		$DashTimer.timeout.connect(_siapkan_serangan_dash)
	if dash_line: dash_line.visible = false

func _physics_process(_delta: float) -> void:
	if is_dead: return

	# FASE 1: CHARGING
	if is_preparing_dash:
		anim.play("default")
		if player_target:
			anim.flip_h = player_target.global_position.x < global_position.x
			if dash_line: dash_line.look_at(player_target.global_position)
			vector_dash = get_direction_to_player()
		return 

	# FASE 2: DASHING
	if is_dashing:
		anim.play("default")
		velocity = vector_dash * speed_dash
		move_and_slide()
		
		# --- CEK TABRAKAN ---
		_cek_tabrakan_dash()
		return

	# FASE 3: NORMAL MOVEMENT
	if player_target:
		anim.play("default")
		var direction = get_direction_to_player()
		velocity = direction * speed # 'speed' ini punya Bapak (dulu speed_jalan)
		
		anim.flip_h = direction.x < 0
		move_and_slide()

func _cek_tabrakan_dash() -> void:
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		# Cek apakah dia player DAN belum ada di daftar korban
		if collider.is_in_group("player") and not korban_dash.has(collider):
			if collider.has_method("terima_damage"):
				collider.terima_damage(15)
				korban_dash.append(collider) # Catat korban

func _siapkan_serangan_dash() -> void:
	if not player_target or is_dead: return
	
	if has_node("DashTimer"): $DashTimer.stop()
	
	is_preparing_dash = true
	print("HARIMAU: Charging Dash...")
	modulate = Color.ORANGE
	if dash_line: dash_line.visible = true
	
	await get_tree().create_timer(3.0).timeout
	
	print("HARIMAU: DASH!")
	if sfx_dash: AudioManager.play_sfx(sfx_dash)
	
	is_preparing_dash = false
	is_dashing = true
	korban_dash.clear() # Reset daftar korban
	
	if dash_line: dash_line.visible = false
	
	await get_tree().create_timer(1.0).timeout
	
	is_dashing = false
	modulate = Color.WHITE
	velocity = Vector2.ZERO
	
	if has_node("DashTimer"): $DashTimer.start()
