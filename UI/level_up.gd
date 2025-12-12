extends CanvasLayer

#region Referensi UI
@onready var btn_options: Array[Button] = [
	$TombolContainer/Option1,
	$TombolContainer/Option2,
	$TombolContainer/Option3
]
#endregion

var skill_choices: Array = ["", "", ""] 
var player_ref: Node2D = null

func _ready() -> void:
	visible = false
	
	for i in range(btn_options.size()):
		if btn_options[i]:
			# Disconnect dulu untuk keamanan (biar gak double signal)
			if btn_options[i].pressed.is_connected(_on_option_pressed):
				btn_options[i].pressed.disconnect(_on_option_pressed)
			
			btn_options[i].pressed.connect(_on_option_pressed.bind(i))
			print("DEBUG: Tombol Option ", i, " connected.")

func munculkan_menu() -> void:
	print("DEBUG: Munculkan Menu Level Up dipanggil.")
	player_ref = get_tree().get_first_node_in_group("player")
	
	if not player_ref: 
		printerr("ERROR CRITICAL: Player tidak ditemukan!")
		return
	
	visible = true
	get_tree().paused = true 
	_generate_smart_options()

func tutup_menu() -> void:
	print("DEBUG: Menu ditutup, game lanjut.")
	visible = false
	get_tree().paused = false

# --- LOGIKA SMART RNG ---
func _generate_smart_options() -> void:
	# 1. Ambil Data Player
	var active_skills = player_ref.active_skills 
	var max_slots = player_ref.max_skill_slots
	var weapon_lvl = player_ref.weapon_level
	
	# 2. Siapkan Calon Skill (Pool)
	var valid_pool = []
	var db = Global.skill_database
	
	for id in db.keys():
		var data = db[id]
		var type = data["type"]
		
		# Filter Skill Aktif (Cek slot penuh & max level)
		if type == "active":
			var is_owned = active_skills.has(id)
			var current_lvl = 0
			if is_owned and player_ref.has_node(id):
				current_lvl = player_ref.get_node(id).level
			
			# RULE: Slot penuh? Cuma boleh upgrade.
			if active_skills.size() >= max_slots and not is_owned: continue
			# RULE: Max Level? Skip.
			if current_lvl >= 3: continue
			
			valid_pool.append(id)
			
		# Filter Upgrade Senjata
		elif type == "upgrade_weapon":
			if weapon_lvl < 3: valid_pool.append(id)
				
		# Filter Stat Up
		elif type == "stat_up":
			valid_pool.append(id)
	
	# 3. Acak Pilihan
	valid_pool.shuffle()
	
	for i in range(3):
		var id_terpilih = ""
		if i < valid_pool.size():
			id_terpilih = valid_pool[i]
		else:
			id_terpilih = "pemulihan" # Fallback
		
		skill_choices[i] = id_terpilih
		_update_tampilan_tombol(btn_options[i], id_terpilih)

func _update_tampilan_tombol(tombol: Button, id_skill: String) -> void:
	var data = Global.skill_database.get(id_skill)
	if not data: 
		printerr("ERROR: Data skill tidak ditemukan untuk ID: ", id_skill)
		return
	
	# --- SAFE NODE ACCESS ---
	var hbox = tombol.get_node_or_null("MarginContainer/HBoxContainer")
	if not hbox:
		printerr("ERROR UI: HBoxContainer tidak ketemu di ", tombol.name)
		return

	var icon_node = hbox.get_node_or_null("Icon")
	var container_text = hbox.get_node_or_null("VBoxContainer") # Ambil VBox dulu
	
	if not container_text:
		printerr("ERROR UI: VBoxContainer teks tidak ketemu!")
		return

	var label_nama = container_text.get_node_or_null("LabelNama")
	var label_desc = container_text.get_node_or_null("LabelDesc") 
	
	if not (icon_node and label_nama and label_desc):
		printerr("ERROR UI: Komponen dalam tombol tidak lengkap!")
		return
	
	# Set Visual
	label_nama.text = data["nama"]
	if ResourceLoader.exists(data["icon"]):
		icon_node.texture = load(data["icon"])
	
	# Update Deskripsi Tambahan
	var txt_tambahan = ""
	if data["type"] == "active":
		if player_ref.active_skills.has(id_skill) and player_ref.has_node(id_skill):
			var current = player_ref.get_node(id_skill).level
			txt_tambahan = "\n(Lv %d > Lv %d)" % [current, current + 1]
		else:
			txt_tambahan = "\n(Baru! Lv 1)"
	elif data["type"] == "upgrade_weapon":
		var w_lvl = player_ref.weapon_level
		txt_tambahan = "\n(Lv %d > Lv %d)" % [w_lvl, w_lvl + 1]
	
	label_desc.text = data["desc"] + txt_tambahan

func _on_option_pressed(index: int) -> void:
	print("DEBUG: Tombol ", index, " ditekan. ID Skill: ", skill_choices[index])
	_ambil_hadiah(skill_choices[index])

func _ambil_hadiah(id: String) -> void:
	if player_ref:
		print("DEBUG: Player mengambil skill ", id)
		player_ref.tambah_skill(id)
	else:
		printerr("ERROR: Referensi player hilang!")
	
	tutup_menu()
