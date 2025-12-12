extends Control

#region Audio Export
@export_group("Audio")
@export var bgm_menu: AudioStream    
@export var sfx_click: AudioStream   
@export var sfx_hover: AudioStream
#endregion

#region Scene Paths
const SETTINGS_SCENE = "res://UI/settings.tscn"
const LEADERBOARD_SCENE = "res://UI/leaderboard_screen.tscn"
const NICKNAME_SCENE = "res://UI/nickname_input.tscn"
#endregion

@onready var buttons_container = $MenuContainer

func _ready() -> void:
	if bgm_menu:
		AudioManager.play_music(bgm_menu)
	
	Global.is_in_gameplay = false
	
	for node in buttons_container.get_children():
		if node is Button:
			node.pressed.connect(_on_button_pressed.bind(node))
			node.mouse_entered.connect(_on_button_hover.bind(node))
			node.mouse_exited.connect(_on_button_exit.bind(node))
			node.pivot_offset = node.size / 2

func _on_button_pressed(btn: Button) -> void:
	_mainkan_klik()
	
	match btn.name:
		"BtnPlay": get_tree().change_scene_to_file(NICKNAME_SCENE)
		"BtnSettings": get_tree().change_scene_to_file(SETTINGS_SCENE)
		"BtnLeaderboard": get_tree().change_scene_to_file(LEADERBOARD_SCENE)
		"BtnExit": get_tree().quit()

# --- JUICY UI EFFECTS ---
func _on_button_hover(btn: Button) -> void:
	if sfx_hover: AudioManager.play_sfx(sfx_hover)
	var tween = create_tween()
	tween.tween_property(btn, "scale", Vector2(1.1, 1.1), 0.1)

func _on_button_exit(btn: Button) -> void:
	var tween = create_tween()
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)

func _mainkan_klik() -> void:
	if sfx_click: AudioManager.play_sfx(sfx_click)
