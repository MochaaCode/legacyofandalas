extends CharacterBody2D
class_name BossBase  # <--- INI KUNCINYA! Biar bisa dikenal script lain

#region Base Stats & Audio
@export_group("Base Stats")
@export var max_hp: float = 3000.0
@export var speed: float = 100.0

@export_group("Base Audio")
@export var sfx_hit: AudioStream
@export var sfx_mati: AudioStream
#endregion

# Node References (Kita asumsikan semua scene Boss punya struktur ini)
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

# Variables
var hp: float
var player_target: Node2D = null
var is_dead: bool = false
var damage_popup_scene = preload("res://UI/floating_text.tscn")

func _ready() -> void:
	hp = max_hp
	z_index = 0
	player_target = get_tree().get_first_node_in_group("player")
	
	# Validasi animasi biar gak crash kalau node belum siap
	if not anim:
		printerr("WARNING: AnimatedSprite2D tidak ditemukan di ", name)

# Fungsi Terluka Standar
func terluka(damage_masuk: float) -> void:
	if is_dead: return # Kalau udah mati jangan dilukai lagi
	
	hp -= damage_masuk
	if sfx_hit and hp > 0: 
		AudioManager.play_sfx(sfx_hit)
	
	# --- TAMPILKAN DAMAGE POPUP ---
	if damage_popup_scene:
		var text = damage_popup_scene.instantiate()
		text.global_position = global_position
		get_tree().current_scene.add_child(text)
		text.start_text(damage_masuk, false)
	
	_efek_visual_terluka()
	
	if hp <= 0:
		mati()

# Dipisahkan biar rapi, dan bisa di-override kalau boss tertentu mau efek beda
func _efek_visual_terluka() -> void:
	if anim:
		anim.modulate = Color.RED
		var tween = create_tween()
		tween.tween_property(anim, "modulate", Color.WHITE, 0.1)

# Fungsi Mati Standar
func mati() -> void:
	is_dead = true
	print(name + " KALAH!")
	
	if sfx_mati: 
		AudioManager.play_sfx(sfx_mati)
	
	# Kita panggil fungsi virtual (kosong) ini.
	# Gunanya: Kalau boss butuh logic khusus pas mati (misal spawn item), 
	# dia bisa isi fungsi ini di script anaknya.
	_on_death_logic() 
	
	queue_free()

# Fungsi Virtual (Untuk di-override anak)
func _on_death_logic() -> void:
	pass

# Helper function buat anak-anaknya biar gampang dapet arah
func get_direction_to_player() -> Vector2:
	if player_target:
		return global_position.direction_to(player_target.global_position)
	return Vector2.ZERO

func get_dist_to_player() -> float:
	if player_target:
		return global_position.distance_to(player_target.global_position)
	return 9999.0
