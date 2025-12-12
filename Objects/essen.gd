extends Area2D

@export var xp_amount: int = 10
@export var sfx_collect: AudioStream 

var target_player: Node2D = null
var speed: float = 400.0        
var acceleration: float = 1200.0

func _ready() -> void:
	z_index = 0 # Di bawah player/musuh
	
	# Sinyal ini WAJIB jalan kalau Player Mask 4 dicentang
	body_entered.connect(_on_body_entered) 
	
	# Mainkan animasi (opsional)
	if has_node("AnimatedSprite2D"):
		$AnimatedSprite2D.play("default")

func _physics_process(delta: float) -> void:
	# LOGIKA BARU: Hanya gerak kalau sudah ada target (dihisap magnet)
	if target_player:
		speed += acceleration * delta
		position = position.move_toward(target_player.global_position, speed * delta)

# Fungsi ini dipanggil oleh script 'pemain.gd' tadi
func terhisap_magnet(player_node):
	target_player = player_node

# Trigger Ambil (Final)
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# Tambah XP
		if body.has_method("tambah_xp"):
			body.tambah_xp(xp_amount)
		
		# Audio
		if sfx_collect:
			AudioManager.play_sfx(sfx_collect)
		
		# Hapus
		queue_free()
