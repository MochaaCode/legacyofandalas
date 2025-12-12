extends CanvasLayer

#region REFERENSI UI
# --- STATS (Kiri Atas) ---
@onready var label_level: Label = $Control/TopLeft/HBoxLevel/LabelLevel
@onready var hp_bar: TextureProgressBar = $Control/TopLeft/HealthBar
@onready var xp_bar: TextureProgressBar = $Control/TopLeft/XPBar

# --- INFO (Tengah Atas) ---
@onready var label_timer: Label = $Control/TopCenter/LabelTimer
@onready var label_kill: Label = $Control/TopCenter/LabelKillCount

# --- SYSTEM (Kanan Atas) ---
@onready var btn_pause: TextureButton = $Control/TopRight/BtnPause

# --- ACTION (Kiri Bawah) ---
@onready var btn_ultimate: TextureButton = $Control/BottomLeft/BtnUltimate
@onready var ult_cooldown_ui: TextureProgressBar = $Control/BottomLeft/BtnUltimate/CooldownRadial
@onready var dash_bar: TextureProgressBar = $Control/BottomLeft/DashBar

# --- PASSIVE (Kanan Bawah) ---
@onready var passive_grid: GridContainer = $Control/BottomRight

# --- PANELS ---
@onready var panel_pause: Control = $PanelPause
@onready var panel_game_over: Control = $PanelGameOver
#endregion

@export var sfx_click: AudioStream
var is_game_over: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Setup Awal Panel
	panel_pause.visible = false
	panel_game_over.visible = false
	ult_cooldown_ui.value = 0 
	
	btn_pause.focus_mode = Control.FOCUS_NONE
	btn_ultimate.focus_mode = Control.FOCUS_NONE
	
	btn_pause.pressed.connect(toggle_pause)
	btn_ultimate.pressed.connect(_on_ultimate_pressed)
	
	# --- KONEKSI SINYAL PANEL PAUSE ---
	# Pastikan nama node tombol di dalam PanelPause sesuai dengan ini:
	# BtnResume, BtnRestart, BtnSettings, BtnQuit
	var p_pause = $PanelPause/Center/HBoxContainer
	if p_pause.has_node("BtnResume"): 
		p_pause.get_node("BtnResume").pressed.connect(toggle_pause)
	if p_pause.has_node("BtnRestart"): 
		p_pause.get_node("BtnRestart").pressed.connect(restart_game)
	if p_pause.has_node("BtnSettings"): 
		p_pause.get_node("BtnSettings").pressed.connect(buka_settings)
	if p_pause.has_node("BtnQuit"): 
		p_pause.get_node("BtnQuit").pressed.connect(kembali_ke_menu)
		
	# --- KONEKSI SINYAL PANEL GAME OVER ---
	var p_over = $PanelGameOver/Center
	if p_over.has_node("BtnQuit"):
		p_over.get_node("BtnQuit").pressed.connect(kembali_ke_menu)
	
	if passive_grid:
		for child in passive_grid.get_children():
			child.visible = false

func _process(delta: float) -> void:
	if Global.is_in_gameplay and not is_game_over:
		var w = Global.total_play_time
		var m = int(w / 60)
		var s = int(w) % 60
		label_timer.text = "%02d:%02d" % [m, s]
		label_kill.text = str(Global.kill_count)

#region UPDATE VISUAL DARI PLAYER
func update_hp_ui(current: float, max_hp: float) -> void:
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = current
		if current < max_hp * 0.3: hp_bar.modulate = Color.RED
		else: hp_bar.modulate = Color.WHITE

func update_xp_ui(current: int, target: int) -> void:
	if xp_bar:
		xp_bar.max_value = target
		xp_bar.value = current

func update_level_ui(lvl: int) -> void:
	if label_level: label_level.text = str(lvl)

func update_dash_ui(current_charge: float, max_charge: float, is_exhausted: bool) -> void:
	if dash_bar:
		dash_bar.max_value = max_charge
		dash_bar.value = current_charge
		if is_exhausted: dash_bar.modulate = Color(1, 0, 0)
		else: dash_bar.modulate = Color(1, 1, 1)

func animate_dash_recharge(slot_index: int, progress: float) -> void:
	if dash_bar: dash_bar.value = float(slot_index) + progress

func update_ultimate_cooldown(time_left: float, max_time: float) -> void:
	if ult_cooldown_ui:
		if time_left > 0:
			ult_cooldown_ui.max_value = max_time
			ult_cooldown_ui.value = time_left
			btn_ultimate.disabled = true
			btn_ultimate.modulate = Color(0.5, 0.5, 0.5)
		else:
			ult_cooldown_ui.value = 0
			btn_ultimate.disabled = false
			btn_ultimate.modulate = Color(1, 1, 1)

# --- LOGIKA ICON PASIF (SMART) ---
func add_or_update_passive_icon(icon_path: String, current_level: int) -> void:
	if not passive_grid: return
	
	for slot in passive_grid.get_children():
		if slot.visible and slot.texture and slot.texture.resource_path == icon_path:
			_update_slot_label(slot, current_level)
			return
	
	for slot in passive_grid.get_children():
		if not slot.visible:
			slot.visible = true
			if ResourceLoader.exists(icon_path):
				slot.texture = load(icon_path)
			
			_update_slot_label(slot, current_level)
			return 

func _update_slot_label(slot: TextureRect, level: int) -> void:
	var label = slot.get_node_or_null("LvlLabel")
	if label:
		if level >= 3:
			label.text = "Max"
			label.modulate = Color(1, 0.8, 0)
		else:
			label.text = str(level)
			label.modulate = Color.WHITE
#endregion

#region PANEL LOGIC (NAVIGASI)
func toggle_pause() -> void:
	if is_game_over: return
	
	var tree = get_tree()
	tree.paused = not tree.paused
	panel_pause.visible = tree.paused
	
	if sfx_click: AudioManager.play_sfx(sfx_click)

func restart_game() -> void:
	mainkan_klik()
	get_tree().paused = false # Unpause dulu sebelum pindah
	
	# Restart logic pake Global biar data kereset bersih
	if Global.temp_starting_map != "":
		Global.start_new_game(Global.temp_starting_map)
	else:
		get_tree().reload_current_scene()

func buka_settings() -> void:
	mainkan_klik()
	var settings_scene = load("res://UI/settings.tscn")
	if settings_scene:
		var settings_instance = settings_scene.instantiate()
		settings_instance.is_popup_mode = true # Mode popup biar ada tombol back close
		add_child(settings_instance)

func kembali_ke_menu() -> void:
	mainkan_klik()
	get_tree().paused = false # Unpause
	get_tree().change_scene_to_file("res://UI/main_menu.tscn")

func tampilkan_game_over() -> void:
	is_game_over = true
	panel_game_over.visible = true
	# Game over logic lain (seperti stop musik) udah dihandle di pemain.gd

func tutup_tirai() -> void:
	if has_node("TiraiHitam"):
		var tirai = $TiraiHitam
		tirai.visible = true
		var tween = create_tween()
		tween.tween_property(tirai, "modulate:a", 1.0, 1.0).from(0.0)
		await tween.finished

func mainkan_klik() -> void:
	if sfx_click: AudioManager.play_sfx(sfx_click)
#endregion

#region INPUT HANDLER
func _on_ultimate_pressed() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("use_ultimate"):
		player.use_ultimate()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"): # ESC
		toggle_pause()
	elif event.is_action_pressed("ultimate"): # F
		_on_ultimate_pressed()
#endregion
