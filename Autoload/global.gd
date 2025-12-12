extends Node

## Singleton untuk menyimpan data lintas scene (Settings, Progress, Database).

# --- KONFIGURASI PLAYER ---
var selected_weapon: String = "sumpitan"
var player_nickname: String = "Pahlawan"
var use_manual_aim: bool = false

# --- GAME STATE ---
var last_score: float = 0.0
var total_play_time: float = 0.0
var kill_count: int = 0  # <--- DATA KILL COUNT
var is_in_gameplay: bool = false
var temp_starting_map: String = ""

# --- MAP MANAGEMENT ---
var current_map_index: int = 0
var available_maps: Array = []
var all_maps: Array = [
	"res://Level/dunia.tscn", 
	"res://Level/dunia2.tscn", 
	"res://Level/dunia3.tscn"
]

# --- DATA PENYIMPANAN ---
const LEADERBOARD_FILE: String = "user://leaderboard.save"

# --- DATABASE SKILL ---
var skill_database: Dictionary = {
	"karambit": {
		"nama": "Putaran Api Cinta",
		"desc": "Bara Api berputar mengelilingi karakter.",
		"scene": "res://Skills/skill_karambit.tscn",
		"icon": "res://Assets/Icon Skill/Skill/api cinta.png",
		"type": "active"
	},
	"tari_piring": {
		"nama": "Tari Piring",
		"desc": "Melempar piring pecah (Area Damage).",
		"scene": "res://Skills/skill_tari_piring.tscn",
		"icon": "res://Assets/Icon Skill/Skill/pecahan kaca.png",
		"type": "active"
	},
	"gajah": {
		"nama": "Amukan Gajah",
		"desc": "Kawanan gajah menerjang musuh dari arah samping.",
		"scene": "res://Skills/skill_gajah.tscn",
		"icon": "res://Assets/Icon Skill/Skill/gajah.png", 
		"type": "active"
	},
	"baluse": {
		"nama": "Perisai Baluse",
		"desc": "Memunculkan perisai statis yang memantulkan musuh.",
		"scene": "res://Skills/skill_baluse.tscn",
		"icon": "res://Assets/Icon Skill/Skill/perisai baluse nias.png",
		"type": "active"
	},
	"harimau": {
		"nama": "Roh Harimau",
		"desc": "Roh leluhur yang meloncat dan mencabik musuh berantai.",
		"scene": "res://Skills/skill_harimau.tscn",
		"icon": "res://Assets/Icon Skill/Spells/counterspell.png",
		"type": "active"
	},
	"krakatau": {
		"nama": "Letusan Krakatau",
		"desc": "Semburan lava panas meledak di area sekitar.",
		"scene": "res://Skills/skill_krakatau.tscn",
		"icon": "res://Assets/Icon Skill/Spells/fire_spell.png",
		"type": "active"
	},
	"pemulihan": {
		"nama": "Pemulihan Diri",
		"desc": "Memulihkan HP karakter seketika.",
		"scene": "", 
		"icon": "res://Assets/Icon Skill/Spells/healing_spell.png",
		"type": "instant"
	},
	"upgrade_senjata": {
		"nama": "Tempa Senjata",
		"desc": "Meningkatkan level senjata utama.",
		"scene": "", 
		"icon": "res://Assets/Icon Skill/Buffs/attack_boost.png",
		"type": "upgrade_weapon"
	},
	"movement_speed": {
		"nama": "Langkah Kilat",
		"desc": "Meningkatkan kecepatan gerak.",
		"scene": "",
		"icon": "res://Assets/Icon Skill/Buffs/swiftness.png",
		"type": "stat_up"
	}
}

#region Leaderboard System
func save_score_to_leaderboard(map_name_raw: String) -> void:
	var map_final_name = map_name_raw.strip_edges()
	var time_clean = snappedf(total_play_time, 0.01)
	
	var new_entry = {
		"name": player_nickname,
		"map": map_final_name,
		"time": time_clean
	}
	
	var current_data = _load_leaderboard_data()
	current_data.append(new_entry)
	
	current_data.sort_custom(func(a, b):
		if a.map != b.map: return a.map < b.map
		return a.time < b.time
	)
	
	_save_leaderboard_file(current_data)
	print("Score Tersimpan: %s - %ss" % [map_final_name, str(time_clean)])

func _load_leaderboard_data() -> Array:
	if not FileAccess.file_exists(LEADERBOARD_FILE): return []
	var file = FileAccess.open(LEADERBOARD_FILE, FileAccess.READ)
	var json = JSON.new()
	if json.parse(file.get_as_text()) == OK and json.data is Array: return json.data
	return []

func _save_leaderboard_file(data: Array) -> void:
	var file = FileAccess.open(LEADERBOARD_FILE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))

func delete_leaderboard_history() -> void:
	if FileAccess.file_exists(LEADERBOARD_FILE):
		DirAccess.remove_absolute(LEADERBOARD_FILE)
#endregion

#region Game Flow Management
func start_new_game(starting_map_path: String) -> void:
	AudioManager.stop_music()
	
	available_maps = all_maps.duplicate()
	available_maps.erase(starting_map_path) 
	current_map_index = 0
	
	# RESET DATA PENTING
	total_play_time = 0.0 
	kill_count = 0 
	is_in_gameplay = true
	
	get_tree().change_scene_to_file(starting_map_path)

func get_next_map() -> String:
	current_map_index += 1
	if available_maps.size() > 0:
		var random_map = available_maps.pick_random()
		available_maps.erase(random_map)
		return random_map
	else:
		return "TAMAT"
#endregion
