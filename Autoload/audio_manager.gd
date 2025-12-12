extends Node

## Manager untuk menangani semua output audio (BGM dan SFX).
## Diset sebagai Autoload/Singleton di Project Settings.

# --- PLAYER NODES ---
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

func _ready() -> void:
	# Pastikan audio tetap jalan meski game dipause
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_setup_music_player()
	_setup_sfx_player()

func _setup_music_player() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music" # Pastikan bus ini ada di tab Audio
	add_child(music_player)

func _setup_sfx_player() -> void:
	sfx_player = AudioStreamPlayer.new()
	sfx_player.name = "SFXPlayerMain"
	sfx_player.bus = "SFX" # Pastikan bus ini ada di tab Audio
	add_child(sfx_player)

## Memutar Background Music (BGM).
## Jika stream sama dengan yang sedang berputar, tidak akan di-restart.
func play_music(stream: AudioStream) -> void:
	if stream == null: return
	
	if music_player.stream == stream and music_player.playing:
		return # Lagu yang sama sedang main, abaikan.
	
	music_player.stream = stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()

## Memutar Sound Effect (SFX) sekali jalan (One-shot).
## NOTE: Membuat node baru tiap play (Fire-and-forget). Hati-hati spamming.
func play_sfx(stream: AudioStream) -> void:
	if stream == null: return
	
	var temp_sfx = AudioStreamPlayer.new()
	temp_sfx.stream = stream
	temp_sfx.bus = "SFX"
	
	# Hapus node otomatis setelah suara selesai
	temp_sfx.finished.connect(temp_sfx.queue_free) 
	
	add_child(temp_sfx)
	temp_sfx.play()
