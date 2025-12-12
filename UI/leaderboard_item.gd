extends HBoxContainer

## Mengatur tampilan satu baris data di Leaderboard.

#region Node References
@onready var rank_label: Label = $RankLabel
@onready var name_label: Label = $NameLabel
@onready var map_label: Label = $MapLabel
@onready var time_label: Label = $TimeLabel
#endregion

# Warna khusus untuk Top 3
const COLOR_GOLD = Color("ffd700")
const COLOR_SILVER = Color("c0c0c0")
const COLOR_BRONZE = Color("cd7f32")
const COLOR_DEFAULT = Color.WHITE

func set_data(rank_idx: int, player_name: String, map_name: String, time_val: float) -> void:
	rank_label.text = str(rank_idx)
	name_label.text = player_name
	
	var clean_map_name = map_name.get_file().get_basename().capitalize()
	map_label.text = clean_map_name
	
	time_label.text = _format_time(time_val)
	
	var warna_teks = COLOR_DEFAULT
	match rank_idx:
		1: warna_teks = COLOR_GOLD
		2: warna_teks = COLOR_SILVER
		3: warna_teks = COLOR_BRONZE
	
	_ubah_warna_semua(warna_teks)

func _format_time(seconds: float) -> String:
	var mins = int(seconds / 60)
	var secs = int(seconds) % 60
	var msecs = int((seconds - int(seconds)) * 100)
	return "%02d:%02d:%02d" % [mins, secs, msecs]

func _ubah_warna_semua(warna: Color) -> void:
	rank_label.modulate = warna
	name_label.modulate = warna
	map_label.modulate = warna
	time_label.modulate = warna
