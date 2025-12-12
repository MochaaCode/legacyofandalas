extends Control

## Manager Halaman Leaderboard.
## Menangani load data, filtering, dan reset score.

#region Exports & Audio
@export var item_scene_template: PackedScene 
@export var sfx_click: AudioStream 
#endregion

#region Node References
@onready var score_container: VBoxContainer = $ScrollContainer/ScoreContainer
@onready var btn_back: Button = $BtnBack

# Node Baru
@onready var filter_map: OptionButton = $Header/FilterMap 
@onready var btn_reset: Button = $Header/BtnReset
#endregion

var all_data_cache: Array = [] 

func _ready() -> void:
	btn_back.pressed.connect(_on_back_pressed)
	
	if btn_reset:
		btn_reset.pressed.connect(_on_reset_pressed)
	
	if filter_map:
		filter_map.item_selected.connect(_on_filter_changed)
		_setup_filter_options()
	
	_load_data_from_file()
	_refresh_list() 

func _setup_filter_options() -> void:
	filter_map.clear()
	filter_map.add_item("Semua Map") # Index 0
	
	var daftar_map_resmi = [
		"Kastil Berhantu", 
		"Padang Rumput", 
		"Reruntuhan Malam"
	]
	
	for nama in daftar_map_resmi:
		filter_map.add_item(nama)

func _load_data_from_file() -> void:
	all_data_cache.clear()
	
	var path_file = "user://leaderboard.save"
	if "LEADERBOARD_FILE" in Global:
		path_file = Global.LEADERBOARD_FILE
	elif "leaderboard_file" in Global:
		path_file = Global.leaderboard_file
		
	if FileAccess.file_exists(path_file):
		var file = FileAccess.open(path_file, FileAccess.READ)
		var json = JSON.new()
		
		if json.parse(file.get_as_text()) == OK and json.data is Array:
			all_data_cache = json.data
		else:
			printerr("Gagal load leaderboard atau format salah.")

func _refresh_list() -> void:
	for child in score_container.get_children():
		child.queue_free()
	
	if all_data_cache.is_empty():
		return 
		
	var filter_idx = filter_map.selected
	var filter_text = filter_map.get_item_text(filter_idx)
	
	var data_to_show = []
	
	if filter_idx == 0:
		data_to_show = all_data_cache
	else:
		for entry in all_data_cache:
			var map_di_json = entry.get("map", "")
			
			if map_di_json == filter_text:
				data_to_show.append(entry)
	
	var rank = 1
	for entry in data_to_show:
		if item_scene_template:
			var item = item_scene_template.instantiate()
			score_container.add_child(item)
			
			var p_name = entry.get("name", "Unknown")
			var p_map = entry.get("map", "Unknown")
			var p_time = entry.get("time", 0.0)
			
			item.set_data(rank, p_name, p_map, p_time)
			rank += 1

func _on_filter_changed(_index: int) -> void:
	_mainkan_klik()
	_refresh_list()

func _on_reset_pressed() -> void:
	_mainkan_klik()
	if Global.has_method("delete_leaderboard_history"):
		Global.delete_leaderboard_history()
	
	all_data_cache.clear()
	_refresh_list()

func _on_back_pressed() -> void:
	_mainkan_klik()
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func _mainkan_klik() -> void:
	if sfx_click: AudioManager.play_sfx(sfx_click)
