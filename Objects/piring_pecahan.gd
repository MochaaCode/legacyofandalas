extends Area2D

# --- CONFIG ---
var impact_damage: float = 10.0  
var dot_damage: float = 0.5       
var dot_interval: float = 1.0 

@export var sfx_pecah: AudioStream

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var next_hit_time: Dictionary = {} 

func _ready() -> void:
	$LifeTimer.timeout.connect(queue_free)
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if anim: anim.play("default")
	if sfx_pecah: AudioManager.play_sfx(sfx_pecah)

func _physics_process(_delta: float) -> void:
	var musuh_di_area = get_overlapping_bodies()
	var waktu_sekarang = Time.get_ticks_msec() / 1000.0 
	
	for musuh in musuh_di_area:
		if musuh.is_in_group("enemy") and musuh.has_method("terluka"):
			var id_musuh = musuh.get_instance_id()
			
			if not next_hit_time.has(id_musuh) or waktu_sekarang >= next_hit_time[id_musuh]:
				musuh.terluka(dot_damage)
				next_hit_time[id_musuh] = waktu_sekarang + dot_interval

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy") and body.has_method("terluka"):
		body.terluka(impact_damage)
		
		var waktu_sekarang = Time.get_ticks_msec() / 1000.0
		next_hit_time[body.get_instance_id()] = waktu_sekarang + dot_interval

func _on_body_exited(body: Node2D) -> void:
	var id = body.get_instance_id()
	if next_hit_time.has(id):
		next_hit_time.erase(id)
