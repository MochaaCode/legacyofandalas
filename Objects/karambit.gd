extends Area2D

var damage = 0 

# Ambil referensi node animasi (Pastikan namanya sesuai di Scene Tree)
@onready var anim = $AnimatedSprite2D 

func _ready():
	body_entered.connect(_on_body_entered)
	
	# PENTING: Jalankan animasi saat spawn!
	if anim:
		anim.play("default") # Ganti "default" dengan nama animasimu jika beda

func _on_body_entered(body):
	if body.is_in_group("enemy"):
		if body.has_method("terluka"):
			body.terluka(damage)
			# Opsional: Efek suara atau partikel hit bisa ditaruh disini
