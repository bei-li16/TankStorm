extends Control

const QuantityFormat = preload("res://scripts/quantity_format.gd")
const ConstructionList = preload("res://scripts/construction_list.gd")
var construction_list
const ResearchList = preload("res://scripts/research_list.gd")
var research_list
const RestSummary = preload("res://scripts/rest_summary.gd")

const GOLD = Color("d7b776")
const TEXT = Color("ebe7dc")
const MUTED = Color("949e96")
const GREEN = Color("8fba86")
const RED = Color("de8771")
const PANEL = Color("131c1d")
const LINE = Color("394544")
const RES = ["iron", "oil", "lead", "titanium", "crystal", "gold"]
const CLASSES = ["tank", "tank_destroyer", "spg", "rocket"]
# Match the six ignitions already recorded in rocket_fire.wav; one clip per action.
const ROCKET_LAUNCH_OFFSETS = [0.0, 0.075, 0.16, 0.245, 0.33, 0.42]
const NAV = [["base", "基地", "COMMAND"], ["army", "编队", "FORMATION"], ["campaign", "战役", "CAMPAIGN"], ["world", "世界", "OPERATIONS"], ["commander", "指挥官", "COMMANDER"], ["reports", "战报", "ARCHIVE"]]
var s: Dictionary = {}
var info: Dictionary = {}
var catalog: Dictionary = {}
var textures: Dictionary = {}
var warm_key := ""
var warm_resume_at := 0.0
var warm_queue := ["district_resources","district_industry","worldmap","district_command",
	"tank-tiers","tank_core7","battle_tank","battle_rocket","battle_spg","battle_tank_destroyer",
	"combat_fx","destruction_fx","battle_wrecks","battle_terrain","battle_edges"]
const Terrain = preload("res://scripts/terrain.gd")
const Ambient = preload("res://scripts/ambient.gd")
var ambient
var ground_texture: Texture2D
var battle_environment := "battle_terrain"
var ground_layers: Array = []
var ground_meshes
var view_token = ""
const PROFILE_OPS = ["new", "copy", "load", "import", "restore"]
var uncertain_profile_op = ""
var audio_state = -1
var displayed_screen = ""
var displayed_panel = ""
var district_building = "hq"
var campaign_chapter_page = 0
var core_chapter_page = 0
var navigation_history: Array = []
var rest_hours = 8
var rest_input: LineEdit
var rest_summary: Control
var font: SystemFont
var bold: SystemFont
var latin: SystemFont
var http: HTTPRequest
var port = 0
var token = ""
var pid = -1
var ready_path = ""
var save_root = ""
var waiting = false
var requests: Array = []
var current_request: Dictionary = {}
var startup = 0.0
var poll = 0.0
var clock = 0.0
var fatal = ""
var screen = "base"
var inventory_category = "all"
var inventory_class = "all"
var inventory_owned = false
var inventory_page = 0
var settlement_visible = true
var settlement_reward_page = 0
var research_branch = "economy"
var selected_tech = "resourceOutput"
var hover = ""
var buttons: Array = []
var toast = ""
var toast_until = 0.0
var selected_building = "hq"
var selected_class = 0
var tier = 1
var quantity = 10
var quantity_input: LineEdit
var production_mode = "produce"
var selected_factory = "factory"
var repair_unit = "tank_t1"
var repair_page = 0
var repair_history = false
var reserve_page = 0
var campaign_mode = "stage"
var selected_dungeon = 0
var attribute_scope = "unit"
var battle_clock = 0.0
var battle_aims: Dictionary = {}
var battle_volley: Array = []
var battle_shots: Array = []
var battle_pending_impacts: Array = []
var battle_impact_played = false
var battle_last_destruction_sound = -10.0
var battle_visual_end = 0.0
var battle_craters: Array = []
var battle_interval = 1.05
var battle_sprite_meta: Dictionary = {}
var pending_hit = false
var sprite_meta: Dictionary = {}
var selected_slot = 0
var draft: Array = []
var deployment: Dictionary = {}
var deployment_backup: Dictionary = {}
var deployment_retry: Dictionary = {}
var deployment_pending = false
var deployment_enemy = false
var dirty = false
var drag_slot = -1
var selected_stage = 0
var leadership_attempts = 1
var leadership_history_page = 0
var selected_site = "site-0"
var map_zoom = 1.0
var map_center = Vector2(16, 16)
var map_drag = false
const MAP_RECT = Rect2(65, 250, 896, 500)
var report: Dictionary = {}
var battle_armies: Array = []
var battle_index = 0
var battle_time = 0.0
var battle_speed = 1.0
var battle_paused = false
var last_hit: Dictionary = {}
var hit_time = 0.0
var report_page = 0
var save_page = 0
var quest_page = 0
var queue_page = 0
var dispatch_selected = "building"
var base_panel = "dispatch"
var base_build_page = 0
var dispatch_tab = "orders"
var prestige_page = 0
var dispatch_repair_limit = -1
var dispatch_repair_unit = ""
var march_page = 0
var battle_deaths: Dictionary = {}
var saves: Array = []
var dialog_mode = ""
var text_dialog: ConfirmationDialog
var confirm_dialog: ConfirmationDialog
var pending_action: Dictionary = {}
var pending_request: Dictionary = {}
var details_dialog: AcceptDialog
var details_text: TextEdit
var name_input: LineEdit
var file_dialog: FileDialog
var export_path = ""
var muted = false
var shutting_down := false
var player: AudioStreamPlayer
var battle_audio: Dictionary = {}
var battle_voices: Array[AudioStreamPlayer] = []
var battle_audio_events: Array = []
var suppress_battle_audio = false
var ui_scale = 1.0
var audio_volume = 0.75
var settings_advanced = false
var focus_id = ""
var details_key = ""
var details_scroll = {}
var library_category = "all"
var library_query = ""
var library_selected = "initiative"
var library_page = 0
var library_scroll = {}
var library_rendered = ""
var library_render_generation = 0
var library_restore_pending = false
var library_scale = 0.0
var library_search: LineEdit
var library_reader: RichTextLabel
var library_origin = "base"
var library_battle_paused = false
var completion_marks = {}
var progress_report = {}
var reserve_class = "all"
var reserve_tier = 0
var reserve_filter = "owned"
var reserve_sort = false
var compare_unit = ""
var map_resource = "all"
var map_level = 0
var map_intel = "all"
var battle_labels: Array[Rect2] = []
var manufacture_quantity = 10
var repair_limit = -1
var report_rows: Array = []
var report_type = "all"
var report_result = "all"
var rest_preview = {}
var preset_index = 0
var test_mode = false
var measure_frames = false
var frame_times: Array = []

func _ready():
	get_window().title="坦克风云 · 经典归来 v"+str(ProjectSettings.get_setting("application/config/version"))+" · 构建 "+str(ProjectSettings.get_setting("application/config/build_date","未知"))
	Engine.max_fps = 60
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	DisplayServer.window_set_min_size(Vector2i(1120, 630))
	get_viewport().size_changed.connect(_map_resized)
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "Arial"])
	bold = SystemFont.new()
	bold.font_names = font.font_names
	bold.font_weight = 700
	latin = SystemFont.new()
	latin.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Arial"])
	var ui_theme = Theme.new()
	ui_theme.default_font = font
	ui_theme.default_font_size = 20
	theme = ui_theme
	_apply_field_theme()
	test_mode = "--smoke" in OS.get_cmdline_user_args()
	# Overlap the rules process cold start with UI initialization.
	_start_runtime()
	_warm_assets()
	_asset("base")
	_asset("resources")
	sprite_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites.json"))
	battle_sprite_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/battle-sprites.json"))
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ambient = Ambient.new()
	ambient.host = self
	ambient.hide()
	add_child(ambient)
	http = HTTPRequest.new()
	# Poll localhost on the worker, not once per frame for each HTTP phase.
	# request_completed and the single-flight command queue stay on the main thread.
	http.use_threads = true
	http.timeout = 12.0
	add_child(http)
	http.request_completed.connect(_response)
	_setup_dialogs()
	_setup_library()
	var prefs = ConfigFile.new()
	if not test_mode and prefs.load("user://preferences.cfg") == OK:
		muted = prefs.get_value("audio", "muted", false)
		audio_volume = clampf(prefs.get_value("audio", "volume", 0.75), 0, 1)
		ui_scale = clampf(prefs.get_value("display", "text_scale", 1.0), 1, 1.2)
		rest_hours = clampi(int(prefs.get_value("play", "rest_hours", 8)),1,720)
	rest_input.text = str(rest_hours)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, audio_volume)))
	player = AudioStreamPlayer.new()
	add_child(player)
	for cls in CLASSES:
		for phase in ["fire", "impact"]:
			var key = cls + "_" + phase
			battle_audio[key] = load("res://assets/audio/" + key + ".wav")
	battle_audio["vehicle_destroyed"] = load("res://assets/audio/vehicle_destroyed.wav")
	# Separate pools keep a salvo launch or several wreck blasts from stealing its hit sound.
	for i in range(16):
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		battle_voices.append(voice)
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(_request_quit)
	if test_mode:
		if "--battle-preview" in OS.get_cmdline_user_args() or "--v06-preview" in OS.get_cmdline_user_args() or "--v07-preview" in OS.get_cmdline_user_args():
			_battle_preview()
		else:
			_smoke_test()

func _warm_assets():
	# One outstanding job. Never stall the first base frame for a vehicle atlas.
	if not warm_key.is_empty():
		var path = "res://assets/" + warm_key + ".png"
		var status = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			textures[warm_key] = ResourceLoader.load_threaded_get(path)
		warm_key = ""
	# Avoid starting the next atlas upload during the first facility interaction.
	if screen == "base" and base_panel == "construction" and clock < warm_resume_at: return
	while not warm_queue.is_empty():
		var key = warm_queue.pop_front()
		if textures.has(key): continue
		if ResourceLoader.load_threaded_request("res://assets/" + key + ".png","Texture2D") == OK:
			warm_key = key
			break

func _request_quit(code: int = 0) -> void:
	if shutting_down: return
	shutting_down = true
	process_mode = Node.PROCESS_MODE_DISABLED
	# stop() detaches playback on the main thread, but the mixer may still own
	# the final WAV reference. Keep pumping frames until those references go away.
	var pending = _release_audio()
	var deadline = Time.get_ticks_msec() + 1000
	while pending.any(func(ref): return ref.get_ref() != null):
		if Time.get_ticks_msec() >= deadline:
			push_warning("Audio shutdown timed out on " + AudioServer.get_driver_name())
			break
		await get_tree().process_frame
	get_tree().quit(code)

func _release_audio() -> Array:
	var pending = battle_audio.values().map(func(stream): return weakref(stream))
	_stop_battle_audio()
	for voice in battle_voices:
		voice.stream = null
	battle_audio.clear()
	if player and player.stream:
		pending.append(weakref(player.stream))
		player.stop()
		player.stream = null
	return pending

func _exit_tree():
	# Consume an outstanding threaded request even when the player quits during boot.
	if not warm_key.is_empty():
		ResourceLoader.load_threaded_get("res://assets/" + warm_key + ".png")
		warm_key = ""
	_stop_battle_audio()
	if player: player.stop()

func _asset(key: String) -> Texture2D:
	if textures.has(key): return textures[key]
	if sprite_meta.has(key):
		var data = sprite_meta[key]
		var sprite = AtlasTexture.new()
		sprite.atlas = _asset(data.atlas)
		sprite.region = Rect2(data.rect[0], data.rect[1], data.rect[2], data.rect[3])
		sprite.filter_clip = true
		textures[key] = sprite
	else:
		var path = "res://assets/" + key + ".png"
		if not ResourceLoader.exists(path): return null
		if key == warm_key:
			textures[key] = ResourceLoader.load_threaded_get(path)
			warm_key = ""
		else:
			textures[key] = load(path)
	return textures[key]

func _start_runtime():
	save_root = OS.get_environment("APPDATA").path_join("TankStormClassic/saves")
	if test_mode:
		save_root = ProjectSettings.globalize_path("user://smoke-" + str(OS.get_process_id()))
	DirAccess.make_dir_recursive_absolute(save_root)
	ready_path = save_root.path_join("ready-%d-%d.json" % [OS.get_process_id(),Time.get_ticks_usec()])
	token = Crypto.new().generate_random_bytes(24).hex_encode()
	var base = OS.get_executable_path().get_base_dir()
	if OS.has_feature("editor"):
		base = ProjectSettings.globalize_path("res://../release/development")
	var runtime = base.path_join("runtime/node.exe")
	var bridge = base.path_join("rules/bridge.cjs")
	if not FileAccess.file_exists(runtime) or not FileAccess.file_exists(bridge):
		fatal = "缺少游戏运行文件。请保留 TankStorm 文件夹的完整内容。"
		return
	pid = OS.create_process(runtime, PackedStringArray([bridge, "--serve", save_root, ready_path, token, str(OS.get_process_id())]), false)
	if pid < 0:
		fatal = "无法启动本地游戏规则，请检查游戏文件是否完整。"

func _setup_dialogs():
	quantity_input = LineEdit.new()
	quantity_input.position = Vector2(748, 465)
	quantity_input.size = Vector2(112, 42)
	quantity_input.max_length = 5
	quantity_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	quantity_input.text = str(quantity)
	quantity_input.placeholder_text = "数量"
	quantity_input.add_theme_color_override("font_color", TEXT)
	quantity_input.add_theme_color_override("caret_color", GOLD)
	var quantity_style = StyleBoxFlat.new()
	quantity_style.bg_color = Color("0d1818")
	quantity_style.border_color = GOLD
	quantity_style.set_border_width_all(1)
	quantity_input.add_theme_stylebox_override("normal", quantity_style)
	quantity_input.add_theme_stylebox_override("focus", quantity_style)
	quantity_input.text_changed.connect(func(value): quantity = int(value) if value.is_valid_int() and int(value) >= 0 and int(value) <= 10000 else 0)
	quantity_input.text_changed.connect(func(_value): queue_redraw())
	add_child(quantity_input)
	rest_input = LineEdit.new()
	rest_input.position = Vector2(894,750)
	rest_input.size = Vector2(93,42)
	rest_input.max_length = 3
	rest_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	rest_input.text = str(rest_hours)
	rest_input.placeholder_text = "小时"
	rest_input.add_theme_stylebox_override("normal",quantity_style)
	rest_input.add_theme_stylebox_override("focus",quantity_style)
	rest_input.text_changed.connect(func(value):
		if value.is_valid_int() and int(value)>=1 and int(value)<=720:
			rest_hours=int(value)
			_save_preferences())
	rest_input.text_submitted.connect(func(_value):_action("restCustom"))
	add_child(rest_input)
	construction_list = ConstructionList.new()
	construction_list.host = self
	add_child(construction_list)
	construction_list.hide()
	research_list = ResearchList.new()
	research_list.host = self
	add_child(research_list)
	research_list.hide()
	rest_summary = RestSummary.new()
	rest_summary.host = self
	add_child(rest_summary)
	text_dialog = ConfirmationDialog.new()
	text_dialog.title = "指挥官档案"
	text_dialog.min_size = Vector2i(460, 160)
	text_dialog.ok_button_text = "确认"
	text_dialog.cancel_button_text = "取消"
	name_input = LineEdit.new()
	name_input.max_length = 16
	name_input.placeholder_text = "输入指挥官名称（1–16 字）"
	name_input.custom_minimum_size = Vector2(430, 44)
	text_dialog.add_child(name_input)
	text_dialog.confirmed.connect(_text_confirmed)
	add_child(text_dialog)
	file_dialog = FileDialog.new()
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = PackedStringArray(["*.json ; 坦克风云存档"])
	file_dialog.use_native_dialog = true
	file_dialog.file_selected.connect(_file_selected)
	add_child(file_dialog)
	confirm_dialog = ConfirmationDialog.new()
	confirm_dialog.title = "确认操作"
	confirm_dialog.ok_button_text = "确认执行"
	confirm_dialog.cancel_button_text = "取消"
	confirm_dialog.min_size = Vector2i(550, 210)
	confirm_dialog.confirmed.connect(_confirm_action)
	confirm_dialog.canceled.connect(_cancel_action)
	add_child(confirm_dialog)
	details_dialog = AcceptDialog.new()
	details_dialog.title = "行动详情"
	details_dialog.ok_button_text = "关闭"
	details_text = TextEdit.new()
	details_text.editable = false
	details_text.add_theme_color_override("font_readonly_color", TEXT)
	var paper = StyleBoxFlat.new()
	paper.bg_color = PANEL
	paper.border_color = LINE
	paper.set_border_width_all(1)
	paper.content_margin_left = 18
	paper.content_margin_right = 18
	paper.content_margin_top = 14
	paper.content_margin_bottom = 14
	details_text.add_theme_stylebox_override("read_only", paper)
	details_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	details_text.custom_minimum_size = Vector2(1000, 580)
	details_dialog.add_child(details_text)
	add_child(details_dialog)
	for dialog in [details_dialog, text_dialog, confirm_dialog]:
		dialog.theme = theme
		dialog.get_ok_button().custom_minimum_size = Vector2(140, 42)
	details_dialog.visibility_changed.connect(func():
		if not details_dialog.visible and details_key != "": details_scroll[details_key] = details_text.scroll_vertical)

func _confirm(command_data: Dictionary, message: String):
	# Resource spending is explicitly one-click; preserve confirmations for destructive edits.
	if command_data.get("type","") in ["upgrade","facilityUpgrade","accelerate","research","produce","refit","repair","repairAll","buyBooks","leadership"]:
		if not _command_pending(): command(command_data)
		return
	pending_request = {}
	pending_action = command_data
	confirm_dialog.dialog_text = message
	confirm_dialog.reset_size()
	confirm_dialog.popup_centered(Vector2i(550,210))

func _confirm_action():
	if not pending_request.is_empty():
		request(pending_request)
		pending_request = {}
	elif not pending_action.is_empty():
		command(pending_action)
		pending_action = {}
	confirm_dialog.hide()

func _cancel_action():
	pending_request = {}
	pending_action = {}

func _switch_request(payload: Dictionary):
	if dirty:
		pending_action = {}
		pending_request = payload
		confirm_dialog.dialog_text = "当前编队有未保存的编辑。\n继续将放弃这些编辑并切换存档；已经保存的游戏进度会保留。\n若要保留编辑，请取消后按 F5 保存。"
		confirm_dialog.popup_centered()
	else:
		request(payload)

func _details(title: String, value: String):
	if details_dialog.visible and details_key != "":
		details_scroll[details_key] = details_text.scroll_vertical
	details_key = title + ":" + str(value.hash())
	details_dialog.title = title
	details_text.text = value
	details_text.set_caret_line(0)
	details_text.set_caret_column(0)
	details_text.scroll_horizontal = 0
	details_text.scroll_vertical = details_scroll.get(details_key, 0)
	details_dialog.popup_centered()
	details_text.set_deferred("scroll_vertical", details_scroll.get(details_key, 0))

func _cost_text(cost, multiplier = 1):
	var parts: Array[String] = []
	for r in RES:
		if cost.get(r, 0) > 0:
			parts.append(catalog.resourceNames[r] + " " + _amount(cost[r] * multiplier))
	return "、".join(parts)

func _process(delta):
	_sync_battle_audio()
	if screen != displayed_screen or base_panel != displayed_panel or (clock < toast_until and clock + delta >= toast_until):
		queue_redraw()
	clock += delta
	quantity_input.visible = (screen in ["factory", "repair"] or (screen == "queues" and dispatch_tab == "arrange" and dispatch_selected in ["factory","factory2","refit","repair"])) and not s.is_empty() and not _modal_open()
	rest_input.visible = screen=="base" and not s.is_empty() and not _modal_open()
	_library_sync()
	construction_list.sync()
	research_list.sync()
	quantity_input.position = Vector2(748, 465) if screen == "factory" else Vector2(1100, 584) if screen == "queues" else Vector2(1121, 445)
	if measure_frames:
		frame_times.append(delta * 1000.0)
	if s.is_empty(): queue_redraw()
	if port == 0 and fatal == "":
		startup += delta
		if FileAccess.file_exists(ready_path):
			var marker = JSON.new()
			if marker.parse(FileAccess.get_file_as_string(ready_path)) == OK and marker.data is Dictionary:
				var data = marker.data
				if data.get("error") is String and not data.error.is_empty():
					fatal = data.error
					# Only consume our own failed handshake, never the other game's lock.
					DirAccess.remove_absolute(ready_path)
				elif data.get("pid") == pid and data.get("port") is float and data.port >= 1 and data.port <= 65535 and data.port == floor(data.port):
					port = int(data.port)
					request({"op": "boot"})
		if port == 0 and fatal == "" and startup > 30:
			fatal = "基地响应超时，请检查运行文件后重试。"
	if not warm_queue.is_empty() or not warm_key.is_empty(): _warm_assets()
	if port > 0 and not s.is_empty():
		poll += delta
		if poll >= 1.0 and not waiting and requests.is_empty():
			poll = 0
			request({"op": "tick"})
	if screen == "battle" and not report.is_empty() and not battle_paused and not _battle_done():
		_battle_step(delta)

func _expand_enemies(pack):
	if not pack.has("enemyProfiles"): return
	for group in [pack.stages, pack.dungeons]:
		for level in group:
			var enemy_army: Array = level.enemy.army
			for i in range(enemy_army.size()):
				var row: Array = enemy_army[i]
				var stack: Dictionary = pack.enemyProfiles[int(row[0])].duplicate()
				stack.slot = row[1]
				stack.count = row[2]
				stack.totalHp = row[3]
				enemy_army[i] = stack
	pack.erase("enemyProfiles")

func request(payload: Dictionary):
	if shutting_down: return
	# Bind writes when enqueued. A lost load reply must not redirect an old
	# formation or purchase to whichever profile the server has since opened.
	if not s.is_empty() and payload.op not in ["boot","tick","list"]:
		if not uncertain_profile_op.is_empty():
			if not deployment_retry.is_empty() and payload.get("id","")==deployment_retry.id:
				deployment_pending = false
			toast_message("正在核对当前存档，请稍后重试")
			return
		if not payload.has("expectedSaveId"): payload.expectedSaveId = s.id
	payload.prestigePage=prestige_page
	if waiting:
		requests.append(payload)
		return
	waiting = true
	payload.viewToken = view_token
	if deployment.get("command",{}).get("mission","") == "gather":
		payload.capacityTarget = deployment.command.targetId
	payload.compactEnemies = true
	http.timeout = 60.0 if payload.op in ["boot","import","load","restore","export"] else 12.0
	current_request = payload
	if payload.op != "tick": queue_redraw()
	var err = http.request("http://127.0.0.1:" + str(port) + "/rpc", PackedStringArray(["Content-Type: application/json", "Authorization: Bearer " + token]), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		waiting = false
		view_token = ""
		if not deployment_retry.is_empty() and payload.get("id","")==deployment_retry.id:
			deployment_pending = false
		if s.is_empty(): fatal = "本地运行时连接失败。"
		toast_message("本地运行时连接失败，请重新启动游戏")

func _command_pending():
	# Background resource polling must not swallow a mouse click.
	return (waiting and current_request.get("op", "") != "tick") or requests.any(func(r):return r.get("op", "") == "command")

func command(data: Dictionary):
	request({"op": "command", "command": data, "id": Crypto.new().generate_random_bytes(12).hex_encode()})

func _response(result, _code, _headers, body):
	queue_redraw()
	var deployment_reply = not deployment_retry.is_empty() and current_request.get("id", "") == deployment_retry.id
	if deployment_reply:
		deployment_pending = false
	waiting = false
	var data = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS and not body.is_empty() else null
	if result != HTTPRequest.RESULT_SUCCESS or not data is Dictionary:
		view_token = ""
		if current_request.op in PROFILE_OPS:
			uncertain_profile_op = current_request.op
			requests.clear()
			requests.append({"op":"list"})
			deployment_pending = false
		var reason = "本地响应超时" if result == HTTPRequest.RESULT_TIMEOUT else "本地连接中断"
		if s.is_empty(): fatal = reason + "，请重试。"
		toast_message(reason + ("，请在存档列表核对导入结果" if current_request.op=="import" else "，请核对操作结果"))
	elif not data.get("ok", false):
		toast_message(data.get("error", "操作未完成"))
		if s.is_empty():
			fatal = data.get("error", "存档加载失败")
	else:
		if data.get("patch",false):
			data.state = s.merged(data.state,true)
			data.info = info.merged(data.info,true)
		var switched = not s.is_empty() and s.id != data.state.id
		var reset_profile = switched or current_request.op in PROFILE_OPS or uncertain_profile_op == "restore"
		uncertain_profile_op = ""
		view_token = data.get("viewToken","")
		_notify_progress(s, data.state)
		s = data.state
		info = data.info
		if data.has("coreBudget"): _show_core_budget(data.coreBudget)
		if screen == "repair": _validate_repair_quantity(false)
		if screen=="queues" and dispatch_selected=="repair": _validate_dispatch_repair(false)
		if data.has("restPreview"):
			rest_preview = data.restPreview
			_confirm({"type":"rest","minutes":rest_preview.minutes},_rest_preview_text())
		if not report.is_empty() and report.mode == "world":
			for archived in s.reports:
				if archived.id == report.id: report.transport = archived.get("transport", {})
		if data.has("progress"):
			progress_report = data.progress
			rest_summary.show_summary(self,progress_report)
		if deployment_reply:
			deployment = {}
			deployment_backup = {}
			deployment_retry = {}
			dirty = false
			draft = info.usable.duplicate(true)
			if current_request.get("command",{}).get("type") == "march": screen = "world"
		if data.has("catalog"):
			catalog = data.catalog
			_expand_enemies(catalog)
			draft = info.usable.duplicate(true)
			toast_message("指挥官，欢迎归队。点击基地建筑开始建设。")
		if data.has("saves"):
			saves = data.saves
		if data.get("formationSaved", false) or current_request.op == "autoFormation" or reset_profile or (current_request.op == "command" and current_request.command.type in ["formation", "presetLoad"]):
			dirty = false
			draft = info.usable.duplicate(true)
		if current_request.op == "boot" or reset_profile:
			if reset_profile:
				requests.clear()
				pending_request = {}
				pending_action = {}
				report = {}
				if screen == "battle": screen = "base"
				if switched and current_request.op not in PROFILE_OPS:
					toast_message("已重新同步存档 · " + s.nickname)
			navigation_history.clear()
			construction_list.scroll_vertical=0
			construction_list.update_key=""
			research_list.scroll_vertical=0
			research_list.update_key=""
			rest_summary.hide()
			base_panel = "dispatch"
			dispatch_selected = "building"
			queue_page = 0
			_snapshot_reports()
			rest_preview = {}
			progress_report = {}
			deployment = {}
			deployment_backup = {}
			deployment_retry = {}
			deployment_pending = false
			if screen == "deployment":
				screen = "campaign"
			selected_site = s.world[0].id
			save_page = 0
			report_page = 0
			map_center = Vector2(s.home.x, s.home.y)
		if not data.get("message", "").is_empty() and not data.has("report"):
			toast_message(data.message)
		if data.has("presetLoad"): _show_preset_load(data.presetLoad)
		if not data.get("recovered", "").is_empty():
			toast_message(data.recovered)
		if data.has("report"):
			open_report(data.report, data.get("settlement", {}))
			if current_request.get("summaryOnly", false):
				_seek_battle_end()
		if data.has("text") and not export_path.is_empty():
			var temporary = export_path + "." + Crypto.new().generate_random_bytes(8).hex_encode() + ".tmp"
			var f = FileAccess.open(temporary, FileAccess.WRITE)
			if f:
				f.store_string(data.text)
				f.flush()
				var error = f.get_error()
				f.close()
				if error == OK:
					error = DirAccess.rename_absolute(temporary, export_path)
				if error == OK:
					toast_message("存档已导出：" + export_path.get_file())
				else:
					DirAccess.remove_absolute(temporary)
					toast_message("导出写入失败，原有文件保留，请选择其他位置")
			else:
				toast_message("无法写入该目录，请选择其他位置")
			export_path = ""
		if screen == "army" and not dirty:
			draft = info.usable.duplicate(true)
	if not requests.is_empty():
		request(requests.pop_front())

func toast_message(message: String):
	queue_redraw()
	toast = message
	toast_until = clock + 5

func _gui_input(event):
	if event is InputEventMouseButton: queue_redraw()
	if rest_summary.visible: return
	if deployment_pending:
		return
	if screen == "world" and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			map_drag = event.pressed and MAP_RECT.has_point(event.position)
		elif event.pressed and MAP_RECT.has_point(event.position):
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_map_zoom(1.25)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_map_zoom(0.8)
	if event is InputEventMouseMotion:
		var old_hover = hover
		if screen == "world" and map_drag:
			map_center -= event.relative / (MAP_RECT.size / 32.0 * map_zoom)
			_map_clamp()
		hover = ""
		for b in buttons:
			if b.rect.has_point(event.position):
				hover = b.id
		if old_hover!=hover or map_drag: queue_redraw()
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hover != "" else Control.CURSOR_ARROW
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_slot = -1
			for i in range(buttons.size() - 1, -1, -1):
				var b = buttons[i]
				if b.rect.has_point(event.position) and b.enabled:
					if b.id.begins_with("slot:"):
						drag_slot = int(b.data)
					_action(b.id, b.data)
					break
				elif b.rect.has_point(event.position) and not b.enabled:
					_disabled_help(b.id, b.data)
					break
		elif drag_slot >= 0:
			for b in buttons:
				if b.id.begins_with("slot:") and b.rect.has_point(event.position) and int(b.data) != drag_slot:
					var temp = draft[drag_slot]
					draft[drag_slot] = draft[int(b.data)]
					draft[int(b.data)] = temp
					dirty = true
					break
			drag_slot = -1

func _unhandled_key_input(event):
	queue_redraw()
	if rest_summary.visible: return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if text_dialog.visible or confirm_dialog.visible or details_dialog.visible or file_dialog.visible:
		return
	if event.keycode == KEY_F1 and not s.is_empty():
		_navigate("library")
		return
	if screen == "library" and event.ctrl_pressed and event.keycode == KEY_F:
		library_search.grab_focus()
		library_search.select_all()
		return
	if event.keycode == KEY_TAB:
		var entries = buttons.filter(func(b): return b.enabled)
		if not entries.is_empty():
			var index = -1
			for i in range(entries.size()):
				if entries[i].id == focus_id: index = i
			focus_id = entries[posmod(index + (-1 if event.shift_pressed else 1), entries.size())].id
		return
	elif event.keycode == KEY_ENTER and focus_id != "":
		for b in buttons:
			if b.id == focus_id and b.enabled:
				_action(b.id, b.data)
				break
		return
	elif event.keycode == KEY_N and screen == "battle":
		_step_action()
		return
	if event.keycode == KEY_F11:
		_toggle_fullscreen()
	elif event.keycode == KEY_F5 and not s.is_empty() and not _command_pending():
		_action("save")
	elif event.keycode == KEY_ESCAPE:
		if screen == "base" and base_panel in ["facility", "construction", "research"]: base_panel = "dispatch"
		elif screen=="base": _navigate("settings")
		else: _go_back()
	elif event.keycode == KEY_Q and not s.is_empty():
		_navigate("queues")
	elif event.keycode == KEY_I and not s.is_empty():
		_navigate("inventory")
	elif event.keycode == KEY_SPACE and screen == "battle":
		battle_paused = not battle_paused
	elif event.keycode >= KEY_1 and event.keycode < KEY_1 + NAV.size():
		_navigate(NAV[event.keycode - KEY_1][0])

func _go_back():
	if screen=="deployment":
		_action("deploymentCancel")
		return
	if not navigation_history.is_empty():
		var previous=navigation_history.pop_back()
		_navigate(previous.screen,false)
		district_building=previous.district_building
		selected_factory=previous.selected_factory
		production_mode=previous.production_mode
		base_panel=previous.get("base_panel","dispatch")
	else:
		var fallback={"factory":"industry","repair":"industry","research":"command_zone","commandTraining":"commander","leadHistory":"commandTraining","prestige":"commander","doctrine":"army","presets":"army","intel":"world"}
		if screen=="research": district_building="lab"
		_navigate(library_origin if screen=="library" else fallback.get(screen,"base"),false)
	queue_redraw()

func _return_button():
	var names={"base":"主基地","industry":"工业区","resources":"资源区","command_zone":"指挥科研区","commander":"指挥官","world":"世界地图","army":"编队","deployment":"战前编队","factory":"生产车间","research":"科研树","repair":"维修车间","inventory":"资源一览","attributes":"属性一览","campaign":"战役","battle":"战斗","queues":"作业调度","commandTraining":"统率培养","leadHistory":"升级记录"}
	var parent=navigation_history.back().screen if not navigation_history.is_empty() else "industry" if screen in ["factory","repair"] else "command_zone" if screen=="research" else "base"
	_button("goBack","← 返回"+names.get(parent,"上页"),Rect2(1342,111,220,47))

func _navigate(target, remember=true):
	queue_redraw()
	if deployment_pending:
		return
	if screen == "library": _library_remember()
	if target == "library" and screen != "library":
		library_origin = screen
		if screen == "battle":
			library_battle_paused = battle_paused
			battle_paused = true
	if screen == "library" and target == "battle": battle_paused = library_battle_paused
	if not deployment.is_empty() and target not in ["deployment", "doctrine", "library"]:
		draft = deployment_backup.get("draft", info.usable).duplicate(true)
		dirty = deployment_backup.get("dirty", false)
		deployment = {}
		deployment_backup = {}
		deployment_retry = {}
	if screen == "army" and dirty:
		toast_message("未保存的编队已保留，返回编队后可继续编辑")
	if screen == "factory": manufacture_quantity = quantity
	var previous_screen = screen
	if remember and target!=screen and screen!="battle":
		navigation_history.append({"screen":screen,"district_building":district_building,"selected_factory":selected_factory,"production_mode":production_mode,"base_panel":base_panel})
		if navigation_history.size()>32: navigation_history.pop_front()
	screen = target
	if target == "industry" and previous_screen == "factory": district_building = selected_factory
	if target == "industry" and previous_screen == "repair": district_building = "repair"
	if target == "base" and previous_screen != "base": base_panel = "dispatch"
	if target == "queues" and previous_screen != "queues":
		queue_page = 0
		if previous_screen in ["factory", "industry"]: dispatch_selected = selected_factory
		elif previous_screen in ["repair", "research"]: dispatch_selected = previous_screen
		elif previous_screen == "world": dispatch_selected = "expeditions"
	if screen == "factory" and previous_screen != "factory": _set_quantity(manufacture_quantity)
	if screen=="prestige" and previous_screen!="prestige":
		prestige_page=int((info.prestige.level-1)/10)
		request({"op":"tick"})
	if screen == "campaign" and previous_screen != "campaign": campaign_chapter_page=int(selected_stage/96)
	if screen == "campaign" and previous_screen != "campaign": core_chapter_page=int(selected_dungeon/80)
	if screen == "reports":
		_snapshot_reports()
		report_page = 0
	focus_id = ""
	completion_marks.erase(target)
	if screen == "army" and not dirty:
		draft = info.usable.duplicate(true)
	if screen == "settings":
		request({"op": "list"})
	if screen == "repair":
		repair_page = 0
		repair_history = false
		if s.damaged.get(repair_unit, 0) == 0 and info.unitStats[repair_unit].repairing==0:
			for u in catalog.unitList:
				if s.damaged.get(u.unitId, 0) > 0:
					repair_unit = u.unitId
					break
			if s.damaged.get(repair_unit,0)==0:
				for j in info.jobs:
					if j.kind=="repair" and not j.waiting:
						repair_unit=j.target
						break
		_validate_repair_quantity(true)

func _action(id, data = null):
	if shutting_down: return
	queue_redraw()
	if id=="retryStartup" and s.is_empty() and not waiting:
		fatal = ""
		startup = 0
		if pid <= 0 or not OS.is_process_running(pid):
			port = 0
			_start_runtime()
		elif port > 0:
			request({"op":"boot"})
		return
	if deployment_pending:
		return
	_sound(false)
	if _library_action(id, data): return
	if _district_action(id, data): return
	if id.begins_with("resource:"):
		inventory_category = "materials"
		_navigate("inventory")
		return
	if _experience_action(id, data):
		return
	if id.begins_with("basePanel:"):
		base_panel = str(data)
	elif id.begins_with("dispatchSelect:") or id.begins_with("dispatchOpen:"):
		dispatch_selected = str(data)
		if dispatch_selected=="repair": _validate_dispatch_repair(true)
		elif dispatch_selected in ["factory","factory2","refit"]: _set_quantity(clampi(manufacture_quantity,1,int(catalog.productionBatchLimit)))
		queue_page = 0
		dispatch_tab = "arrange" if dispatch_selected == "building" else "orders"
		if id.begins_with("dispatchOpen:"):
			if screen == "base" and dispatch_selected in ["building","research"]:
				base_panel = "construction" if dispatch_selected=="building" else "research"
				if base_panel == "construction": warm_resume_at = clock + 0.4
			else: _navigate("queues")
	elif id == "dispatchDestination":
		_dispatch_destination()
	elif id.begins_with("dispatchProject:"):
		_dispatch_project(data)
	elif id.begins_with("dispatchMarch:"):
		for i in range(s.marches.size()):
			if s.marches[i].id == data:
				selected_site = s.marches[i].targetId
				march_page = int(i / 2)
				map_resource = "all"
				map_level = 0
				map_intel = "all"
				var target = _site()
				map_center = Vector2(target.x + 0.5, target.y + 0.5)
				_navigate("world")
				break
	elif id.begins_with("nav:"):
		if id=="nav:regionHome" and not navigation_history.is_empty() and navigation_history.back().screen=="base" and navigation_history.back().get("base_panel","")=="construction": _go_back()
		else: _navigate(data)
	elif id.begins_with("facility:"):
		selected_factory = str(data)
		production_mode = "refit" if selected_factory == "refit" else "produce"
		_navigate("factory")
	elif id.begins_with("facilityUpgrade:"):
		if data == "factory":
			command({"type": "upgrade", "building": "factory"})
		else:
			command({"type": "facilityUpgrade", "facility": data})
	elif id.begins_with("repairUnit:"):
		repair_unit = str(data)
		_validate_repair_quantity(true)
	elif id == "repairFilter":
		repair_history = not repair_history
		repair_page = 0
	elif id == "repairPrev" or id == "repairNext":
		repair_page = maxi(0, repair_page + (-1 if id == "repairPrev" else 1))
	elif id == "repairMax":
		_set_quantity(int(info.unitStats[repair_unit].repair.max))
	elif id == "repairStart":
		command({"type": "repair", "unitId": repair_unit, "count": quantity})
	elif id == "repairOpen":
		repair_unit = _unit_id()
		_navigate("repair")
	elif id.begins_with("building:"):
		selected_building = data
		base_panel = "facility"
	elif id == "rootLogin" or id == "rootPassword":
		_text_prompt(id, "")
	elif id == "rootLogout":
		request({"op": "rootLogout"})
	elif id == "rootRecharge":
		_text_prompt("rootRecharge", "960")
	elif id == "vipDaily":
		command({"type": "vipDaily"})
	elif id == "queuePrev":
		queue_page = maxi(0, queue_page - 1)
	elif id == "queueNext":
		queue_page += 1
	elif id == "marchNext":
		march_page = (march_page + 1) % maxi(1, ceili(s.marches.size() / 2.0))
	elif id == "upgrade":
		command({"type": "upgrade", "building": selected_building})
	elif id.begins_with("cancel:") or id.begins_with("accelerate:"):
		var j = _find_job(data)
		if not j.is_empty():
			if id.begins_with("cancel:"):
				var refund = _cost_text(j.unitCost, j.total - j.completed)
				if j.has("coreCost"):
					refund += "、" + catalog.coreNames[j.coreCost.id] + " ×%d" % (j.total - j.completed)
				if j.has("sourceUnitId"):
					refund += "、" + catalog.units[j.sourceUnitId].name + " ×%d" % (j.total - j.completed)
				_confirm({"type": "cancel", "kind": j.kind, "seq": int(j.seq)}, "取消剩余 %d 项作业？\n已完成部分保留，返还：%s。" % [j.total - j.completed, refund])
			else:
				_confirm({"type": "accelerate", "kind": j.kind, "seq": int(j.seq)}, "立即完成此项目？\n" + ("VIP 免费完成。" if j.acceleration == 0 else "预计消耗 %d 金币，执行时按剩余时间结算。" % j.acceleration))
	elif id.begins_with("class:"):
		selected_class = int(data)
	elif id.begins_with("tier:"):
		tier = int(data)
	elif id.begins_with("quantity:"):
		_set_quantity(int(data))
	elif id == "quantityMax":
		_set_quantity(int(_factory_quote().max))
	elif id.begins_with("productionMode:"):
		production_mode = data
		selected_factory = "refit" if data == "refit" else "factory" if selected_factory == "refit" else selected_factory
	elif id == "qtyminus":
		_set_quantity(maxi(1, quantity - 1))
	elif id == "qtyplus":
		_set_quantity(mini(int(catalog.productionBatchLimit) if screen=="factory" or (screen=="queues" and dispatch_selected!="repair") else 10000, quantity + 1))
	elif id == "produce" or id == "repair":
		command({"type": production_mode if id == "produce" else "repair", "unitId": _unit_id(), "count": quantity, "facility": "refit" if production_mode == "refit" else selected_factory})
	elif id == "reserveNext":
		reserve_page = (reserve_page + 1) % maxi(1,ceili(_reserve_entries().size() / 6.0))
	elif id == "reservePrev":
		reserve_page = maxi(0, reserve_page - 1)
	elif id.begins_with("campaignMode:"):
		campaign_mode = data
	elif id == "enemyAttributes":
		_enemy_attributes(data)
	elif id.begins_with("dungeon:"):
		selected_dungeon = int(data)
	elif id == "dungeonAttack" or id == "dungeonTraining":
		_begin_deployment({"type": "dungeon", "dungeonId": catalog.dungeons[selected_dungeon].id, "training": id == "dungeonTraining"})
	elif id.begins_with("researchBranch:"):
		research_branch = str(data)
		for node in catalog.researchTree:
			if node.branch == research_branch:
				selected_tech = node.id
				break
	elif id.begins_with("techSelect:"):
		selected_tech = str(data)
	elif id.begins_with("research:"):
		command({"type": "research", "tech": data})
	elif id.begins_with("slot:"):
		selected_slot = int(data)
		# Keep the chosen reserve vehicle for repeated deployment into other slots.
		# _draw_replacement recalculates the shared stock for the newly selected slot.
	elif id.begins_with("assign:"):
		_assign(data)
	elif id == "slotclear":
		draft[selected_slot] = null
		dirty = true
	elif id == "slotminus" or id == "slotplus":
		if draft[selected_slot] != null:
			var st = draft[selected_slot]
			if id == "slotminus":
				st.count = maxi(1, int(st.count) - 1)
			else:
				st.count = mini(_free_for_slot(st.unitId), mini(info.leadership, st.count + 1))
			dirty = true
	elif id == "capacityReturn":
		if screen == "deployment" and deployment.get("command",{}).get("mission","") == "gather":
			focus_id = id
			if deployment.command.get("returnAtCapacity",false):
				deployment.command.erase("returnAtCapacity")
			else:
				deployment.command.returnAtCapacity = true
	elif id == "deploymentConfirm":
		_confirm_deployment()
	elif id == "deploymentCancel":
		_navigate("world" if deployment.command.type=="march" else "campaign")
	elif id == "deploymentEnemy":
		deployment_enemy = not deployment_enemy
	elif id == "slotmax":
		if draft[selected_slot] != null:
			_assign(draft[selected_slot].unitId)
	elif id == "slotcount":
		if draft[selected_slot] != null:
			_text_prompt("formationCount", str(int(draft[selected_slot].count)))
	elif id == "formationSave":
		command({"type": "formation", "slots": draft})
	elif id == "formationAuto":
		if screen == "deployment":
			draft = info.suggestedFormation.duplicate(true)
			dirty = true
		else:
			dirty = false
			request({"op": "autoFormation"})
	elif id == "presetSave":
		if dirty:
			toast_message("请先保存当前编队，再保存预设")
		else:
			_text_prompt("preset", "新编队 " + str(s.presets.size() + 1))
	elif id.begins_with("presetLoad:"):
		if screen == "deployment":
			var allocation = info.presetLoads[int(data)]
			draft = allocation.formation.duplicate(true)
			dirty = true
			_show_preset_load(allocation)
		elif dirty:
			_confirm({"type": "presetLoad", "index": data}, "载入预设将替换当前未保存的编队草稿。\n车辆不会消耗；需要保留草稿时，请取消并先保存编队。")
		else:
			command({"type": "presetLoad", "index": data})
	elif id.begins_with("stage:"):
		selected_stage = int(data)
	elif id == "attack" or id == "training":
		_begin_deployment({"type": "battle", "stage": selected_stage, "training": id == "training"})
	elif id.begins_with("reportSummary:"):
		request({"op": "report", "id": data, "summaryOnly": true})
	elif id == "battlePause":
		battle_paused = not battle_paused
	elif id == "battleSpeed":
		battle_speed = 2.0 if battle_speed == 1.0 else 4.0 if battle_speed == 2.0 else 1.0
	elif id == "battleSkip":
		_seek_battle_end()
	elif id == "battleSettlement":
		settlement_visible = true
	elif id == "battleField":
		settlement_visible = false
	elif id == "rewardPrev" or id == "rewardNext":
		settlement_reward_page = maxi(0, settlement_reward_page + (-1 if id == "rewardPrev" else 1))
	elif id.begins_with("inventoryCategory") :
		inventory_category = data
		inventory_page = 0
		_navigate("inventory")
	elif id.begins_with("inventoryClass") :
		inventory_class = data
		inventory_page = 0
	elif id == "inventoryOwned":
		inventory_owned = not inventory_owned
		inventory_page = 0
	elif id == "inventoryPrev" or id == "inventoryNext":
		inventory_page = maxi(0, inventory_page + (-1 if id == "inventoryPrev" else 1))
	elif id.begins_with("inventoryItem") :
		_inventory_details(data)
	elif id == "battleReplay":
		open_report(report)
	elif id == "battleDetails":
		_report_details()
	elif id == "coreDungeons":
		campaign_mode = "dungeon"
		_navigate("campaign")
	elif id == "unitGuide":
		_unit_guide()
	elif id=="goBack": _go_back()
	elif id=="restCustom":
		if not rest_input.text.is_valid_int() or int(rest_input.text)<1 or int(rest_input.text)>720:
			toast_message("请输入 1—720 的整数小时")
			return
		rest_hours=int(rest_input.text)
		_save_preferences()
		command({"type":"rest","minutes":rest_hours*60})
	elif id.begins_with("rest:"):
		command({"type":"rest","minutes":int(data)})
	elif id.begins_with("site:") or id.begins_with("siteLevel:"):
		selected_site = data
	elif id == "mapSearch":
		_text_prompt("coordinate", "%d,%d" % [_site().x, _site().y])
	elif id == "mapHome":
		map_center = Vector2(s.home.x + 0.5, s.home.y + 0.5)
		_map_clamp()
	elif id == "mapSelected":
		map_center = Vector2(_site().x + 0.5, _site().y + 0.5)
		_map_clamp()
	elif id == "mapZoomIn" or id == "mapZoomOut":
		_map_zoom(1.5 if id == "mapZoomIn" else 1.0 / 1.5)
	elif id == "scout":
		command({"type": "scout", "targetId": selected_site})
	elif id == "gather" or id == "raid":
		_begin_world_deployment(id)
	elif id.begins_with("recall:"):
		_confirm({"type": "recall", "marchId": data}, "召回此部队？\n仅携带已经采到的物资；回到基地后才会入库。")
	elif id == "leadership" or id == "skill" or id == "initiativeSkill" or id == "extraFireSkill" or id == "daily":
		command({"type": id})
	elif id.begins_with("claim:"):
		command({"type": "claim", "questId": data})
	elif id == "questNext":
		quest_page = (quest_page + 1) % 2
	elif id.begins_with("report:"):
		request({"op": "report", "id": data})
	elif id == "reportsNext":
		report_page = mini(report_page + 1, maxi(0, ceili(_filtered_reports().size()/5.0)-1))
	elif id == "reportsPrev":
		report_page = maxi(0, report_page - 1)
	elif id == "savesNext":
		save_page = mini(save_page + 1, maxi(0, int(ceil(saves.size() / 7.0)) - 1))
	elif id == "savesPrev":
		save_page = maxi(0, save_page - 1)
	elif id == "save":
		if screen == "deployment":
			toast_message("战前编队将在确认出战时保存")
			return
		var payload = {"op": "save"}
		if dirty:
			payload.formation = draft.duplicate(true)
		request(payload)
	elif id == "rename" or id == "new" or id == "copy":
		_text_prompt(id, s.nickname if id == "rename" else (s.nickname.substr(0, 13) + "·副本") if id == "copy" else "新指挥官")
	elif id == "export" or id == "import":
		if id == "export" and dirty:
			toast_message("编队尚未保存，请先按 F5 保存，再导出完整进度")
			return
		file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if id == "export" else FileDialog.FILE_MODE_OPEN_FILE
		file_dialog.title = "导出存档" if id == "export" else "导入存档（新存档槽）"
		file_dialog.current_file = "TankStorm-" + s.nickname.validate_filename() + "-" + s.id.substr(0, 8) + ".json" if id == "export" else ""
		dialog_mode = id
		file_dialog.popup_centered(Vector2i(900, 600))
	elif id == "restore":
		dialog_mode = "restore"
		name_input.hide()
		text_dialog.title = "恢复备份"
		text_dialog.dialog_text = "恢复最近一次操作前的备份？当前进度将回退。" + ("\n未保存的编队编辑也会被放弃。" if dirty else "")
		text_dialog.popup_centered()
	elif id.begins_with("load:"):
		_switch_request({"op": "load", "id": data})
	elif id == "fullscreen":
		_toggle_fullscreen()
	elif id == "sound":
		muted = not muted
		_save_preferences()
	elif id == "savefolder":
		OS.shell_open(save_root)

func _text_prompt(mode, value):
	dialog_mode = mode
	text_dialog.dialog_text = ""
	name_input.show()
	name_input.secret = mode in ["rootLogin", "rootPassword"]
	name_input.max_length = 64 if name_input.secret else 8 if mode == "rootRecharge" else 16
	text_dialog.title = "定位坐标（0—31）" if mode == "coordinate" else "指挥官档案"
	name_input.placeholder_text = "输入 X,Y，例如 17,16" if mode == "coordinate" else "输入名称"
	if mode.begins_with("root"):
		text_dialog.title = {"rootLogin": "root 管理 · 输入密码", "rootPassword": "设置新的 root 密码（8–64 字符）", "rootRecharge": "模拟充值金币（1–10000000）"}[mode]
		name_input.placeholder_text = "输入密码" if name_input.secret else "金币数量"
	if mode == "formationCount":
		text_dialog.title = "调整阵位 %d 数量" % (selected_slot + 1)
		name_input.placeholder_text = "输入 1—%d" % mini(info.leadership, _free_for_slot(draft[selected_slot].unitId))
		name_input.max_length = 16
	name_input.text = value
	text_dialog.popup_centered()
	name_input.grab_focus()
	name_input.select_all()

func _text_confirmed():
	if dialog_mode == "formationCount":
		if draft[selected_slot] == null:
			return
		var limit = mini(info.leadership, _free_for_slot(draft[selected_slot].unitId))
		if not name_input.text.is_valid_int() or int(name_input.text) < 1 or int(name_input.text) > limit:
			toast_message("请输入 1—%d 的整数；受统率和可用库存限制" % limit)
			return
		draft[selected_slot].count = int(name_input.text)
		dirty = true
	elif dialog_mode in ["rootLogin", "rootPassword"]:
		request({"op": dialog_mode, "password": name_input.text})
		name_input.text = ""
	elif dialog_mode == "rootRecharge":
		if name_input.text.is_valid_int():
			command({"type": "vipRecharge", "gold": int(name_input.text)})
		else:
			toast_message("请输入整数金币数量")
	elif dialog_mode == "new":
		_switch_request({"op": "new", "nickname": name_input.text, "seed": randi_range(1, 2147483647)})
	elif dialog_mode == "copy":
		var payload = {"op": "copy", "nickname": name_input.text}
		if dirty:
			payload.formation = draft.duplicate(true)
		request(payload)
	elif dialog_mode == "rename":
		command({"type": "rename", "nickname": name_input.text})
	elif dialog_mode == "preset":
		command({"type": "presetSave", "name": name_input.text})
	elif dialog_mode == "presetRename": command({"type":"presetRename","index":preset_index,"name":name_input.text})
	elif dialog_mode == "restore":
		request({"op": "restore"})
	elif dialog_mode == "coordinate":
		_locate_coordinates(name_input.text)

func _map_clamp():
	var half = 16.0 / map_zoom
	map_center = map_center.clamp(Vector2(half, half), Vector2(32 - half, 32 - half))

func _map_zoom(factor):
	map_zoom = clampf(map_zoom * factor, 1.0, 3.0)
	_map_clamp()

func _locate_coordinates(value):
	var parts = value.replace("，", ",").replace(" ", "").split(",")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		toast_message("请输入 0—31 范围内的 X,Y 坐标")
		return
	var target = Vector2(int(parts[0]), int(parts[1]))
	if target.x < 0 or target.y < 0 or target.x > 31 or target.y > 31:
		toast_message("坐标必须在 0—31 之间")
		return
	map_zoom = maxf(2.0, map_zoom)
	map_center = target + Vector2(0.5, 0.5)
	_map_clamp()
	for site in s.world:
		if Vector2(site.x, site.y) == target:
			selected_site = site.id
			toast_message("已定位：" + site.name)
			return
	toast_message("已定位到空地；右侧仍显示之前选中的目标")

func _map_point(pos: Vector2):
	return MAP_RECT.get_center() + (pos - map_center) * (MAP_RECT.size / 32.0 * map_zoom)

func _file_selected(path):
	if dialog_mode == "export":
		export_path = path
		request({"op": "export"})
	else:
		var f = FileAccess.open(path, FileAccess.READ)
		if not f or f.get_length() > 256000000:
			toast_message("无法读取文件，或存档超过 256 MB")
			return
		_switch_request({"op": "import", "text": f.get_as_text()})
		f.close()

func _toggle_fullscreen():
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _show_preset_load(allocation):
	toast_message(allocation.message)
	if allocation.shortage<=0: return
	var lines=["预设「%s」：计划 %d 辆，实际加载 %d 辆。"%[allocation.name,allocation.requested,allocation.loaded],"原保存预设保持不变；仅调整本次编队。", "", "阵位 / 战车 / 原计划 → 本次可用"]
	for row in allocation.reductions:
		var reason=[]
		if row.stockShortage>0: reason.append("待命库存缺 %d"%row.stockShortage)
		if row.capShortage>0: reason.append("超过当前单格上限 %d"%row.capShortage)
		lines.append("%d号 · %s · %d → %d（%s）"%[row.slot,catalog.units[row.unitId].name,row.requested,row.loaded,"、".join(reason)])
	lines.append("\n按1→6号阵位依次分配，同型号共享可用库存；库存为零的阵位留空。\n出征预留、待修和维修中的车辆不计入可用数量。加载不会扣除车辆。\n补足库存后重新加载，即可恢复原预设数量；只有主动覆盖预设才改写方案。")
	if allocation.loaded==0: lines.append("\n当前没有可出战的车辆，请先生产、维修或等待远征归队。")
	_details("编队已按可用数量加载", "\n".join(lines))

func _begin_deployment(battle_command: Dictionary):
	if _command_pending() or not deployment.is_empty():
		return
	var target = catalog.stages[int(battle_command.stage)] if battle_command.type == "battle" else catalog.dungeons[selected_dungeon]
	deployment_backup = {"draft": draft.duplicate(true), "dirty": dirty}
	deployment = {"command": battle_command.duplicate(true), "title": target.name, "enemy": target.formation.duplicate(true)}
	deployment.guardTech = int(target.get("guardTech", 0))
	deployment.attributes = target.enemy.duplicate(true)
	draft = draft.duplicate(true) if dirty else info.usable.duplicate(true)
	dirty = true
	deployment_retry = {}
	deployment_enemy = false
	selected_slot = 0
	reserve_page = 0
	toast_until = 0
	screen = "deployment"

func _deployment_problem():
	if deployment.get("command",{}).get("returnAtCapacity",false) and not _has_capacity_plan(deployment.command.targetId):
		return "正在核对矿点仓容，请稍候。"
	var totals = {}
	var count = 0
	for st in draft:
		if st == null:
			continue
		if st.count < 1 or st.count > info.leadership or st.count != int(st.count):
			return "每格需部署 1—%d 辆战车，请调整数量。" % info.leadership
		totals[st.unitId] = totals.get(st.unitId, 0) + st.count
		count += st.count
	for id in totals:
		if totals[id] > s.available.get(id, 0):
			return catalog.units[id].name + "可用库存不足，请调整编队。"
	return "请至少部署一辆战车，再确认出战。" if count == 0 else ""

func _confirm_deployment():
	if deployment.is_empty() or deployment_pending or _command_pending():
		return
	var problem = _deployment_problem()
	if problem != "":
		toast_message(problem)
		return
	var battle_command = deployment.command.duplicate(true)
	battle_command.formation = draft.duplicate(true)
	if deployment_retry.is_empty() or JSON.stringify(deployment_retry.command) != JSON.stringify(battle_command):
		deployment_retry = {"op": "command", "command": battle_command, "id": Crypto.new().generate_random_bytes(12).hex_encode()}
	deployment_pending = true
	request(deployment_retry.duplicate(true))

func _free_for_slot(unit):
	var free = int(s.available[unit])
	for i in range(6):
		if i != selected_slot and draft[i] != null and draft[i].unitId == unit:
			free -= int(draft[i].count)
	return maxi(0, free)

func _assign(unit):
	var n = mini(int(info.leadership), _free_for_slot(unit))
	if n <= 0:
		toast_message("该战车没有可分配库存，请先生产或调整其他阵位")
		return
	draft[selected_slot] = {"unitId": unit, "count": n}
	dirty = true

func _unit_id():
	return CLASSES[selected_class] + "_t" + str(tier)

func _set_quantity(value):
	quantity = clampi(value, 0, int(catalog.productionBatchLimit) if screen=="factory" or (screen=="queues" and dispatch_selected!="repair") else 10000)
	quantity_input.text = str(quantity)

func _validate_repair_quantity(reset):
	var maximum = int(info.unitStats[repair_unit].repair.max)
	if reset: _set_quantity(mini(10,maximum))
	elif maximum != repair_limit: _set_quantity(clampi(quantity,1,maximum) if maximum>0 else 0)
	repair_limit = maximum

func _sound(_shot: bool):
	if shutting_down or muted:
		return
	if player.stream:
		player.play()
		return
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var duration = 0.055
	var bytes = PackedByteArray()
	bytes.resize(int(22050 * duration) * 2)
	for i in range(int(bytes.size() / 2.0)):
		var t = float(i) / 22050.0
		var v = (sin(t * TAU * 800) * 0.5 + randf_range(-0.5, 0.5) * 0.1) * exp(-t * 65)
		bytes.encode_s16(i * 2, int(v * 5000))
	wav.data = bytes
	var audio = player
	audio.stream = wav
	audio.play()


# Classified, read-only reference. Scroll positions belong to article IDs, not dialogs.
func _setup_library():
	library_search = LineEdit.new()
	library_search.position = Vector2(280, 201)
	library_search.size = Vector2(1090, 42)
	library_search.placeholder_text = "搜索机制、属性或关键词，如：闪避、先手、全部修复"
	library_search.max_length = 120
	library_search.add_theme_font_size_override("font_size", 19)
	library_search.text_changed.connect(func(value):
		library_query = value
		library_page = 0
		_library_filter_changed())
	library_search.gui_input.connect(func(event):
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_ESCAPE:
				library_search.release_focus()
				library_search.accept_event()
			elif event.keycode == KEY_F1:
				library_search.release_focus()
				library_search.accept_event())
	add_child(library_search)
	library_search.hide()
	library_reader = RichTextLabel.new()
	library_reader.position = Vector2(666, 342)
	library_reader.size = Vector2(868, 421)
	library_reader.bbcode_enabled = true
	library_reader.selection_enabled = true
	library_reader.focus_mode = Control.FOCUS_ALL
	library_reader.add_theme_font_override("normal_font", font)
	library_reader.add_theme_font_override("bold_font", bold)
	library_reader.add_theme_color_override("default_color", TEXT)
	library_reader.add_theme_constant_override("line_separation", 7)
	add_child(library_reader)
	library_reader.hide()

func _library_entries():
	return catalog.get("fieldLibrary", {}).get("entries", [])

func _library_entry(id):
	for entry in _library_entries():
		if entry.id == id: return entry
	return {}

func _library_filtered():
	var result = []
	var words = library_query.to_lower().replace("\t", " ").replace("\n", " ").split(" ", false)
	for entry in _library_entries():
		if library_category != "all" and entry.category != library_category: continue
		var haystack = entry.title + " " + entry.summary + " " + entry.keywords
		for section in entry.sections: haystack += " " + section.title + " " + section.text
		var matches = true
		for word in words:
			if not word in haystack.to_lower():
				matches = false
				break
		if matches: result.append(entry)
	return result

func _library_remember():
	if library_rendered != "" and not library_restore_pending:
		library_scroll[library_rendered] = library_reader.get_v_scroll_bar().value

func _library_choose(id):
	_library_remember()
	library_selected = id
	var index = _library_filtered().find(_library_entry(id))
	if index >= 0: library_page = int(index / 7.0)
	library_rendered = ""
	_library_sync()

func _library_filter_changed():
	queue_redraw()
	var rows = _library_filtered()
	if rows.is_empty(): _library_choose("")
	elif not rows.any(func(row): return row.id == library_selected): _library_choose(rows[0].id)
	else: library_page = int(rows.find(_library_entry(library_selected)) / 7.0)

func _library_restore(id, position_y, generation):
	await get_tree().process_frame
	await get_tree().process_frame
	if library_rendered == id and library_render_generation == generation:
		library_reader.get_v_scroll_bar().value = position_y
		library_restore_pending = false

func _library_sync():
	var visible_now = screen == "library" and not s.is_empty()
	library_search.visible = visible_now
	library_reader.visible = visible_now and library_selected != ""
	if not visible_now: return
	if library_scale != ui_scale:
		_library_remember()
		library_scale = ui_scale
		library_reader.add_theme_font_size_override("normal_font_size", roundi(20 * ui_scale))
		library_reader.add_theme_font_size_override("bold_font_size", roundi(21 * ui_scale))
		library_rendered = ""
	if library_selected == library_rendered: return
	var entry = _library_entry(library_selected)
	if entry.is_empty(): return
	var parts: Array[String] = ["[color=#d7b776]" + entry.summary + "[/color]\n"]
	for section in entry.sections:
		parts.append("[b][color=#d7b776]" + section.title + "[/color][/b]\n" + section.text + "\n")
	var position_y = library_scroll.get(entry.id, 0)
	library_render_generation += 1
	library_restore_pending = true
	library_reader.text = "\n".join(parts)
	# Never display the previous article's offset while the new text lays out.
	library_reader.get_v_scroll_bar().value = 0
	library_rendered = entry.id
	_library_restore(entry.id, position_y, library_render_generation)

func _library_action(id, data):
	id = str(id).split(":")[0]
	if id == "libraryCategory":
		library_category = data
		library_page = 0
		focus_id = ""
		_library_filter_changed()
	elif id == "libraryEntry":
		_library_choose(data)
	elif id == "libraryRelated":
		library_category = "all"
		library_search.text = ""
		library_query = ""
		_library_choose(data)
		library_page = int(_library_filtered().find(_library_entry(data)) / 7.0)
	elif id == "libraryClear":
		library_search.text = ""
		library_query = ""
		library_page = 0
		_library_filter_changed()
	elif id == "libraryPrev": library_page = maxi(0, library_page - 1)
	elif id == "libraryNext": library_page = mini(int((_library_filtered().size() - 1) / 7.0), library_page + 1)
	elif id == "libraryTop": library_reader.get_v_scroll_bar().value = 0
	elif id == "libraryGo":
		if library_selected == "cores": campaign_mode = "dungeon"
		elif library_selected == "campaign": campaign_mode = "stage"
		elif library_selected == "defense":
			research_branch="combat"
			selected_tech="defense"
		_navigate(data)
	else: return false
	return true

func _draw_library():
	_title("战地图书馆", "FIELD LIBRARY  /  游戏机制与作战手册")
	_text("%s · %d 篇机制 · 公式 / 示例 / 入口"%[catalog.fieldLibrary.get("edition","当前单机规则"),_library_entries().size()], Vector2(615, 148), 17, GOLD)
	_text("检索机制", Vector2(55, 229), 22, TEXT, true)
	_button("libraryClear", "清空搜索", Rect2(1384, 201, 176, 42))
	var categories = [{"id":"all","name":"全部内容"}] + catalog.fieldLibrary.categories
	for i in range(categories.size()):
		var category = categories[i]
		var count = _library_entries().filter(func(entry): return category.id == "all" or entry.category == category.id).size()
		_button("libraryCategory:" + category.id, category.name + "  " + str(count), Rect2(40, 265 + i * 58, 220, 46), category.id, library_category == category.id)
	var rows = _library_filtered()
	library_page = clampi(library_page, 0, maxi(0, int((rows.size()-1)/7.0)))
	for i in range(7):
		var index = library_page * 7 + i
		if index >= rows.size(): break
		var entry = rows[index]
		var rect = Rect2(280, 265 + i * 73, 340, 63)
		_panel(rect, Color("344032") if entry.id == library_selected else Color("182421"), GOLD if entry.id == library_selected else LINE)
		_text(entry.title, rect.position + Vector2(16, 28), 18, TEXT, true)
		var category_name = ""
		for category in categories:
			if category.id == entry.category: category_name = category.name
		_small(category_name + "  ·  " + str(entry.sections.size()) + " 节", rect.position + Vector2(16, 51), 14, GOLD)
		_hit("libraryEntry:" + entry.id, rect, entry.id)
	_panel(Rect2(640, 265, 920, 514), PANEL, LINE)
	var entry = _library_entry(library_selected)
	if entry.is_empty():
		_text("没有匹配的条目", Vector2(668, 310), 26, GOLD, true)
		_text("尝试减少关键词，或选择「全部内容」。", Vector2(668, 365), 21, TEXT)
	else:
		_text(entry.title, Vector2(666, 308), 27, TEXT, true)
		_button("libraryTop", "回到顶部", Rect2(1406, 280, 128, 33))
		draw_line(Vector2(666, 324), Vector2(1534, 324), LINE)
		for i in range(mini(2, entry.related.size())):
			var related = _library_entry(entry.related[i])
			_button("libraryRelated:" + related.id, related.title, Rect2(640 + i * 289, 795, 278, 31), related.id)
		_button("libraryGo", entry.destination.label + " →", Rect2(1226, 795, 334, 31), entry.destination.page, true)
	_text("%d 条 · %d / %d 页" % [rows.size(), library_page+1, maxi(1, ceili(rows.size()/7.0))], Vector2(55, 784), 16, GOLD)
	_small("F1 打开 · Ctrl+F 搜索", Vector2(40, 817), 14, MUTED)
	_button("libraryPrev", "上一页", Rect2(280, 795, 164, 31), null, false, library_page > 0)
	_button("libraryNext", "下一页", Rect2(456, 795, 164, 31), null, false, (library_page+1)*7 < rows.size())

func _draw():
	displayed_screen = screen
	displayed_panel = base_panel
	ambient.visible = screen=="base" and not s.is_empty()
	ambient.on_map = screen=="world"
	var show_ground = screen=="battle" and not report.is_empty() and not (_battle_done() and settlement_visible and report.has("summary"))
	for layer in ground_layers: layer.visible = show_ground
	buttons.clear()
	if not show_ground: draw_rect(Rect2(0, 0, 1600, 900), Color("091112"))
	if screen == "qa_atlas" and test_mode:
		for cls in range(4):
			for t in range(1, 8):
				var p = Vector2(10 + (t - 1) * 227, 15 + cls * 217)
				var id = CLASSES[cls] + "_t" + str(t)
				_image(id, Rect2(p, Vector2(218, 181)))
				_text(catalog.units[id].name, p + Vector2(10, 205), 17, TEXT)
		return
	if s.is_empty():
		_loading()
		return
	if screen == "battle":
		_draw_battle()
	else:
		_header()
		match screen:
			"base": _draw_base()
			"factory": _draw_factory()
			"industry": _draw_industry()
			"resources": _draw_resource_zone()
			"command_zone": _draw_district_scene("command")
			"prestige": _draw_prestige()
			"inventory": _draw_inventory()
			"attributes": _draw_attributes()
			"library": _draw_library()
			"repair": _draw_repair()
			"army", "deployment": _draw_army()
			"objectives": _draw_objectives()
			"presets": _draw_presets()
			"research": _draw_research()
			"campaign": _draw_campaign()
			"world": _draw_world()
			"intel": _draw_intel()
			"commander": _draw_commander()
			"commandTraining": _draw_command_training()
			"leadHistory": _draw_leadership_history()
			"reports": _draw_reports()
			"settings": _draw_settings()
			"restReport": _draw_rest_report()
			"doctrine": _draw_doctrine()
			"vip": _draw_vip()
			"queues": _draw_queues()
		if screen in ["research","factory","repair","queues","inventory","attributes","library","settings","vip","commandTraining","leadHistory","objectives","presets","doctrine","intel","prestige","commander"]: _return_button()
		_navbar()
	for entry in buttons:
		if entry.id==focus_id: draw_rect(entry.rect.grow(-2),GOLD,false,2)
		if entry.id == hover and not entry.enabled and toast_until <= clock and entry.id != "produce":
			var reason = _disabled_reason(entry.id, entry.data)
			if reason != "":
				_panel(Rect2(260, 778, 1080, 50), Color("242c25"), GOLD)
				_fit_text(reason + "  ·  点击查看解决入口", Vector2(279, 810), 1042, 17, TEXT)
			break
	if hover.begins_with("resource:"):
		var resource = hover.trim_prefix("resource:")
		_panel(Rect2(355,87,1070,40 if resource=="gold" else 105),Color("25322b"),GOLD)
		_text(catalog.resourceNames[resource] + " · 精确可用 " + QuantityFormat.exact(s.wallet[resource]),Vector2(484,114),18,TEXT)
		if resource!="gold":
			var ratio = float(s.wallet[resource])/maxf(1,info.capacity)
			_fit_text("自产容量 "+QuantityFormat.exact(info.capacity)+" · 已用 %.1f%% · "%[ratio*100]+("满仓暂停自产，采集归队超量丢弃" if ratio>=1 else "点击查看产量、订单占用与运输中物资"),Vector2(375,146),1030,17,GOLD if ratio>=1 else TEXT)
			var ledger=info.protection.resources[resource]
			_fit_text("白色标尺：保护线 %.2f%% · 绿色保护 %s · 橙色可掠夺 %s（额度 %s）"%[info.protection.bps/100.0,_amount(ledger.protectedStock),_amount(ledger.lootable),_amount(ledger.limit)],Vector2(375,176),1030,17,GOLD)
	if toast_until > clock and toast != "":
		# The gap below the resource bar stays clear of page actions and base dispatch tabs.
		var w = minf(800, maxf(360, font.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, int(14*ui_scale)).x + 40))
		_panel(Rect2((1600 - w) / 2, 83, w, 19), Color("25322b"), GOLD)
		_fit_text(toast, Vector2((1600 - w) / 2 + 20, 98), w-40, 14, TEXT)
	if _modal_open() and not rest_summary.visible: draw_rect(Rect2(0,0,1600,900),Color(0.01,0.025,0.02,0.65))

func _modal_open():
	return (is_instance_valid(rest_summary) and rest_summary.visible) or (is_instance_valid(details_dialog) and details_dialog.visible) or (is_instance_valid(confirm_dialog) and confirm_dialog.visible) or (is_instance_valid(text_dialog) and text_dialog.visible)

func _fit_text(value, pos: Vector2, width: float, size_px=18, color=TEXT, heavy=false):
	var face = bold if heavy else font
	var px = maxi(14,int(round(size_px*ui_scale))) if size_px<=22 else size_px
	var text = str(value)
	while px>14 and face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width: px-=1
	if face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		while text.length()>0 and face.get_string_size(text+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width: text=text.left(-1)
		text+="…"
	draw_string(face,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _text(value, pos: Vector2, size_px = 18, color = TEXT, heavy = false):
	var actual_size = maxi(14, int(round(size_px * ui_scale))) if size_px <= 22 else size_px
	draw_string(bold if heavy else font, pos, str(value), HORIZONTAL_ALIGNMENT_LEFT, -1, actual_size, color)

func _small(value, pos: Vector2, size_px = 13, color = MUTED):
	draw_string(font if str(value).length() != str(value).to_utf8_buffer().size() else latin, pos, str(value), HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(13, size_px), color)

func _panel(r: Rect2, color = PANEL, border = LINE):
	draw_rect(r, color)
	draw_rect(r, border, false, 1)
	draw_line(r.position + Vector2(1, 1), r.position + Vector2(r.size.x - 1, 1), border.lightened(0.1), 1)
	for p in [r.position + Vector2(5, 5), r.end - Vector2(5, 5)]:
		draw_circle(p, 1.5, border)

func _button(id: String, label: String, r: Rect2, data = null, active = false, enabled = true):
	var c = Color("334039") if hover == id else Color("222e2b")
	if active:
		c = Color("766341") if hover == id else Color("615338")
	if not enabled:
		c = Color("182122")
	_panel(r, c, GOLD if active and enabled else LINE)
	var text_color = TEXT if enabled else Color("a2aaa1")
	var text_size = int(round(18 * ui_scale))
	while text_size > 14 and font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x > r.size.x - 16:
		text_size -= 1
	var tw = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
	draw_string(font, Vector2(r.position.x + (r.size.x - tw) / 2, r.position.y + r.size.y / 2 + text_size * 0.35), label, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size, text_color)
	if focus_id == id:
		draw_rect(r.grow(-3), GOLD, false, 2)
	buttons.append({"id": id, "rect": r, "data": data, "enabled": enabled})

func _hit(id: String, r: Rect2, data = null):
	buttons.append({"id": id, "rect": r, "data": data, "enabled": true})

func _image(name, r: Rect2, color = Color.WHITE, flip = false):
	if catalog.get("units", {}).has(name) and battle_sprite_meta.has(name + "_sw"):
		var meta = battle_sprite_meta[name + "_sw"]
		var factor = [0.53, 0.61, 0.69, 0.77, 0.85, 0.93, 1.0][int(name.right(1)) - 1]
		var fit = minf(r.size.x / meta.rect[2], r.size.y / meta.rect[3]) * factor
		var sz = Vector2(meta.rect[2], meta.rect[3]) * fit
		var origin = r.position + Vector2((r.size.x - sz.x) * 0.5, (r.size.y - sz.y) * 0.7)
		_draw_sprite_polygon(meta, origin, Vector2.ZERO, fit, color)
		return
	var tex = _asset(name)
	if not tex: return
	var ratio = minf(r.size.x / tex.get_width(), r.size.y / tex.get_height())
	var sz = tex.get_size() * ratio
	var dest = Rect2(r.position + (r.size - sz) / 2, sz)
	if flip:
		dest.size.x *= -1
	draw_texture_rect(tex, dest, false, color)

func _cover(name, r: Rect2, color = Color.WHITE):
	var tex = _asset(name)
	if not tex: return
	var ratio = maxf(r.size.x / tex.get_width(), r.size.y / tex.get_height())
	var source = Rect2((tex.get_size() - r.size / ratio) / 2, r.size / ratio)
	draw_texture_rect_region(tex, r, source, color)

func _icon(index: int, r: Rect2):
	if textures.has("resources"):
		var tex = textures.resources
		var cell = Vector2(tex.get_width() / 3.0, tex.get_height() / 2.0)
		draw_texture_rect_region(tex, r, Rect2(Vector2(index % 3, int(index / 3.0)) * cell, cell))
	else:
		draw_circle(r.get_center(), r.size.x * 0.25, GOLD)

func _bar(r: Rect2, value: float, color = GREEN):
	draw_rect(r.grow(1), Color("76857e"))
	draw_rect(r, Color("394b48"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(value, 0, 1), r.size.y)), color)

func _stock_bar(r: Rect2, value: float):
	var threshold = float(info.protection.bps) / 10000.0
	var filled = clampf(value, 0, 1)
	_bar(r, minf(filled, threshold), GREEN)
	if filled > threshold:
		draw_rect(Rect2(r.position + Vector2(r.size.x * threshold, 0), Vector2(r.size.x * (filled-threshold), r.size.y)), Color("d99b60"))
	var marker = r.position + Vector2(r.size.x * threshold, 0)
	draw_line(marker-Vector2(0,3),marker+Vector2(0,r.size.y+3),Color("142321"),4)
	draw_line(marker-Vector2(0,3),marker+Vector2(0,r.size.y+3),TEXT,2)

func _amount(value):
	return QuantityFormat.compact(value)

func _time(ms):
	var seconds = maxi(0, int(ceil(float(ms) / 1000.0)))
	if seconds >= 86400:
		var minutes = ceili(seconds/60.0)
		return "%d天 %02d:%02d" % [int(minutes/1440.0),int(minutes/60.0)%24,minutes%60]
	return "%02d:%02d:%02d" % [int(seconds / 3600.0), int(seconds / 60.0) % 60, seconds % 60] if seconds >= 3600 else "%02d:%02d" % [int(seconds / 60.0), seconds % 60]

func _resource_color(resource, value, spending = true):
	return RED if spending and s.wallet[resource] < value else TEXT

func _cost(cost, pos: Vector2, multiplier = 1, spending = true):
	var x = pos.x
	for i in range(6):
		var value = int(cost.get(RES[i], 0)) * multiplier
		if value <= 0:
			continue
		_icon(i, Rect2(x, pos.y - 21, 32, 32))
		_text(_amount(value), Vector2(x + 35, pos.y + 2), 16, _resource_color(RES[i],value,spending))
		x += 100 if value < 10000 else 120

func _title(title, subtitle, compact = false):
	_small(subtitle, Vector2(40, 105 if compact else 115), 13, GOLD)
	_text(title, Vector2(40, 145 if compact else 158), 32, TEXT, true)
	draw_line(Vector2(40, 181), Vector2(1560, 181), LINE)

func _loading():
	_cover("base", Rect2(0, 0, 1600, 900), Color(0.4, 0.43, 0.39))
	draw_rect(Rect2(0, 0, 1600, 900), Color(0.025, 0.04, 0.04, 0.5))
	_small("T A N K S T O R M   /   C L A S S I C", Vector2(570, 340), 20, GOLD)
	_text("坦 克 风 云", Vector2(565, 425), 66, TEXT, true)
	_text("经 典 归 来", Vector2(665, 477), 24, GOLD)
	_text("正在接通基地指挥系统……" if fatal == "" else fatal, Vector2(480, 590), 20, TEXT)
	if fatal != "":
		_button("retryStartup","重新连接基地",Rect2(685,614,230,46),null,true,not waiting)
	else:
		_bar(Rect2(530, 630, 540, 3), minf(0.95, startup / 6.0), GOLD)

func _header():
	_panel(Rect2(0, 0, 1600, 82), Color("111a1b"), Color("4a5044"))
	_text("构建 "+str(ProjectSettings.get_setting("application/config/build_date","未知")),Vector2(28,43),12,MUTED)
	_text("坦克风云 v"+str(ProjectSettings.get_setting("application/config/version")), Vector2(28, 25), 18, GOLD, true)
	_button("nav:inventory", "资源一览  I", Rect2(28, 51, 159, 26), "inventory", screen == "inventory")
	draw_line(Vector2(203, 16), Vector2(203, 65), LINE)
	for i in range(6):
		var x = 222 + i * 172
		_icon(i, Rect2(x, 14, 53, 53))
		_hit("resource:" + RES[i], Rect2(x, 9, 168, 61), RES[i])
		_text(catalog.resourceNames[RES[i]], Vector2(x + 57, 14), 12, MUTED)
		_small(_amount(s.wallet[RES[i]]), Vector2(x + 57, 37), 23, GOLD if i == 5 else TEXT)
		if i<5:
			var fullness=float(s.wallet[RES[i]])/maxf(1,info.capacity)
			_stock_bar(Rect2(x+57,43,107,5),fullness)
			_small(("超仓 " if fullness>1 else "满仓 " if fullness==1 else "")+"/ "+_amount(info.capacity),Vector2(x+57,62),11,GOLD if fullness>=1 else MUTED)
			_fit_text(("暂停 · " if fullness>=1 else "+")+_amount(info.rates[RES[i]])+"/时",Vector2(x+4,79),160,14,GOLD if fullness>=1 else GREEN)
	_button("nav:settings", "存档 / 设置", Rect2(1395, 20, 172, 43), "settings", screen == "settings")
	_small("LV.%02d" % int(info.level), Vector2(1282, 36), 21, GOLD)
	_button("nav:vip", "VIP %d" % info.vip.level, Rect2(1270, 43, 99, 28), "vip", screen == "vip")

func _navbar():
	_panel(Rect2(0, 836, 1600, 64), Color("10191a"), Color("596052"))
	for i in range(NAV.size()):
		var x = 32 + i * 238
		var active = screen == NAV[i][0] or (i==0 and screen in ["resources","industry","command_zone","factory","repair","research"])
		if active:
			draw_rect(Rect2(x, 837, 218, 62), Color("32372b"))
			draw_rect(Rect2(x, 837, 218, 3), GOLD)
		elif hover == "nav:" + NAV[i][0]:
			draw_rect(Rect2(x, 837, 218, 62), Color("202b29"))
		_small("0" + str(i + 1), Vector2(x + 13, 868), 18, GOLD if active else MUTED)
		_text(NAV[i][1], Vector2(x + 49, 865), 19, TEXT if active else MUTED, active)
		if completion_marks.has(NAV[i][0]) or (i==0 and ["factory","research","repair"].any(func(p):return completion_marks.has(p))): draw_circle(Vector2(x+196,852),4,GOLD)
		_small(NAV[i][2], Vector2(x + 49, 884), 9, MUTED)
		_hit("nav:" + NAV[i][0], Rect2(x, 836, 218, 64), NAV[i][0])
	_small("F11", Vector2(1503, 866), 13, GOLD)
	_text("全屏", Vector2(1503, 887), 12, MUTED)
	_hit("fullscreen", Rect2(1485, 837, 100, 60))

func _draw_base():
	_cover("base", Rect2(0, 82, 1190, 754), Color(0.87, 0.89, 0.82))
	# Soft perimeter shade preserves scene detail beneath the command overlay.
	for i in range(70):
		draw_rect(Rect2(0, 82 + i, 1190, 1), Color(0.02, 0.05, 0.05, 0.7 * (1.0 - i / 70.0)))
	_small("FORWARD OPERATING BASE  /  SECTOR 16.16", Vector2(32, 111), 13, GOLD)
	_text("指挥官，欢迎归队", Vector2(31, 151), 28, TEXT, true)
	var goal = info.progression.next.title + " · " + info.progression.next.condition
	var destination = info.progression.next.page
	_panel(Rect2(24, 747, 750, 49), Color(0.045, 0.075, 0.07, 0.96), LINE)
	_fit_text("下一目标  " + goal, Vector2(39, 777), 718, 16, GOLD)
	_hit("nav:objective", Rect2(24, 747, 750, 49), destination)
	if not progress_report.is_empty(): _button("lastProgress","上次休整结算",Rect2(30,617,290,39))
	_panel(Rect2(790,739,365,90), Color(0.045,0.075,0.07,0.91), LINE)
	_text("休整小时",Vector2(807,777),17,TEXT)
	_button("restCustom","休整",Rect2(1000,750,137,42),null,true,not _command_pending())
	_fit_text("1—720 小时 · 推进生产、研究与远征",Vector2(807,817),330,14,GOLD)
	_button("nav:industry", "工业区 · 制造 / 改装", Rect2(350, 617, 225, 39), "industry")
	_button("nav:repair", "维修车间 · 待修 %d" % info.repairSummary.damaged, Rect2(590, 617, 225, 39), "repair", info.repairSummary.damaged > 0)
	_button("nav:objectives","成长目标 / 挑战荣誉",Rect2(800,102,337,44),"objectives")
	_button("nav:library","战地图书馆  F1",Rect2(480,102,300,44),"library")
	_scene_pin("district:hq", "指挥中心", Vector2(590,245), "建设 / 统筹", "hq", false)
	_scene_pin("district:research", "科研中心", Vector2(267,350), "科技 / 指挥学院", "research", false)
	_scene_pin("district:industry", "工业区", Vector2(942,367), "制造 / 改装 / 维修", "industry", false)
	_scene_pin("district:resources", "资源区", Vector2(305,485), "五类资源 / 仓储", "resources", false)
	_panel(Rect2(1190, 82, 410, 754), Color("111b1c"), LINE)
	_button("basePanel:dispatch", "作业调度", Rect2(1206, 96, 180, 38), "dispatch", base_panel in ["dispatch","construction","research"])
	_button("basePanel:facility", "设施详情", Rect2(1396, 96, 188, 38), "facility", base_panel == "facility")
	if base_panel == "construction":
		_draw_base_construction()
		return
	if base_panel == "research":
		_draw_base_research()
		return
	if base_panel == "dispatch":
		_draw_base_dispatch()
		return
	var b = selected_building
	var level = int(s.buildings[b])
	_text(catalog.buildingNames[b], Vector2(1216, 174), 29, TEXT, true)
	_small("LEVEL %02d" % level, Vector2(1218, 200), 17, GOLD)
	var descriptions = {
		"hq": ["基地的心脏。提升指挥中心等级，", "解锁更先进的设施与装甲部队。"],
		"factory": ["工厂 6 / 14 级开放二、三阶", "60 级开放七阶，继续升级提高效率。"],
		"lab": ["每一次技术突破，", "都会成为战场上的优势。"],
		"warehouse": ["提高资源自然产出的储存上限，", "守住基地的战略储备。"]}
	var lines = descriptions.get(b, ["稳定的物资产出，", "是装甲部队继续前进的保障。"])
	for i in range(lines.size()):
		_text(lines[i], Vector2(1218, 221 + i * 27), 17, MUTED)
	draw_line(Vector2(1218, 274), Vector2(1570, 274), LINE)
	if level>=int(catalog.MAX_LEVEL):
		_text("设施已满级 · 当前收益",Vector2(1218,307),22,GOLD,true)
		var benefit = "其他建筑可提升至 120 级" if b=="hq" else "七阶制造 · 本厂效率 +100%" if b=="factory" else "开放全部现有科研等级" if b=="lab" else "自产容量 %s / 每种资源"%_amount(info.capacity) if b=="warehouse" else "本资源产出 %s / 时"%_amount(info.rates.get(b,0))
		_text(benefit,Vector2(1218,350),18,TEXT)
		_text("下一目标："+info.progression.next.title,Vector2(1218,391),17,MUTED)
		_button("nav:objectives","查看成长计划",Rect2(1218,433,350,44),"objectives",true)
	else:
		_text("升级至 Lv.%02d" % (level + 1), Vector2(1218, 304), 18, GOLD)
		var cost = info.buildingCosts[b].duplicate()
		var crystal_cost = cost.get("crystal", 0)
		cost.erase("crystal")
		_cost(cost, Vector2(1216, 340))
		if b == "lab": _cost({"crystal": crystal_cost}, Vector2(1216, 380))
		_text("预计耗时  " + _eta(info.buildingTimes[b]), Vector2(1218, 418), 20, GOLD)
		var blocked = info.blocks.get(b, "")
		_button("upgrade", "开始升级" if blocked == "" else blocked, Rect2(1218, 433, 350, 44), null, true, blocked == "" and not _command_pending())
	_upgrade_progress(b,Vector2(1218,484),350)
	if b == "factory" or b == "lab":
		_button("nav:facility", "进入战车工厂" if b == "factory" else "进入科研中心", Rect2(1218, 523, 350, 36), "factory" if b == "factory" else "research")
	_button("basePanel:back", "返回作业调度 · 全部工位", Rect2(1218, 782, 350, 35), "dispatch")
	_button("upgradeBenefits", "查看升级收益与解锁 →", Rect2(1218,568,350,27),b)
	_draw_dispatch_station(_dispatch_station("research" if b == "lab" else "factory" if b == "factory" else "building"), Rect2(1218, 682, 350, 75), true)

func _find_job(data):
	for j in info.jobs:
		if (data is Dictionary and int(j.seq) == int(data.seq)) or (data is String and j.kind == data and not j.waiting):
			return j
	return {}

func _job(kind, pos: Vector2, width = 480):
	var q = info.queues[kind]
	var titles = {"building": "建设", "production": "生产", "research": "科研", "repair": "维修"}
	var j = _find_job(kind)
	var title = "%s %d/%d" % [titles[kind], q.active, q.slots]
	if q.waitingSlots > 0:
		title += " · 待 %d/%d" % [q.waiting, q.waitingSlots]
	_draw_job_card(j, pos, width, title)

func _draw_job_card(j, pos: Vector2, width, title):
	_panel(Rect2(pos, Vector2(width, 101)), Color("182222"), LINE)
	_text(title, pos + Vector2(13, 23), 14, GOLD)
	if j.is_empty():
		_text("待命中", pos + Vector2(13, 58), 17, MUTED)
		return
	var name = catalog.buildingNames.get(j.target, catalog.techNames.get(j.target, {"factory2": "第二坦克工厂", "refit": "改装工厂"}.get(j.target, "")))
	if catalog.units.has(j.target):
		name = catalog.units[j.target].name
	_text(name + ("  %d/%d" % [j.completed, j.total] if j.total > 1 else ""), pos + Vector2(13, 48), 15)
	_small(_time(j.remainingMs), pos + Vector2(width - 92, 24), 16, GREEN)
	if j.waiting:
		_text("预计 " + _time(j.waitMs) + " 后开工", pos + Vector2(13, 69), 13, MUTED)
	else:
		var fraction = clampf(1-maxf(0,j.dueAt-s.now)/j.duration,0,1)
		_bar(Rect2(pos.x + 13, pos.y + 60, width - 26, 3), (j.completed+fraction)/maxf(1,j.total), GREEN)
	_button("cancel:" + str(int(j.seq)), "取消", Rect2(pos.x + 13, pos.y + 74, 58, 23), {"seq": j.seq}, false, not _command_pending())
	if not j.waiting:
		_button("accelerate:" + str(int(j.seq)), "免费完成" if j.acceleration == 0 else "%d 金币完成" % j.acceleration, Rect2(pos.x + width - 146, pos.y + 74, 134, 23), {"seq": j.seq}, false, s.wallet.gold >= j.acceleration and not _command_pending())

func _draw_queues():
	_title("基地作业调度", "OPERATIONS / WORKSTATIONS")
	_button("nav:vip", "VIP %d · 工位容量" % info.vip.level, Rect2(1050, 111, 242, 47), "vip")
	var groups = _dispatch_groups()
	for i in range(groups.size()):
		_draw_dispatch_station(groups[i], Rect2(40, 207+i*79, 345, 73), false)
	_text("Q 打开调度 · Esc 返回基地", Vector2(42, 799), 16, MUTED)
	var station = _dispatch_station(dispatch_selected)
	_panel(Rect2(406, 207, 1156, 104), Color("17251f"), GOLD.darkened(0.45))
	_text(station.name, Vector2(427, 243), 26, TEXT, true)
	_text("工作 %d/%d · %s" % [station.active, station.slots, _dispatch_wait_label(station)], Vector2(427, 276), 18, GOLD)
	var finish = "尚未安排任务" if station.finishMs == null else ("全部预计归队 " if station.id == "expeditions" else "全部完成还需 ") + _time(station.finishMs)
	_dispatch_text(finish, Vector2(873, 236), 667, 18, GREEN)
	_button("dispatchDestination", "前往" + ("工业区解锁" if station.block != "" else "设施详情" if station.id == "building" else station.name), Rect2(1170, 258, 365, 39), null, true)
	_button("dispatchTab:orders","工作与等待订单",Rect2(406,326,292,36),"orders",dispatch_tab=="orders")
	if station.id!="expeditions": _button("dispatchTab:arrange","直接安排 / 升级",Rect2(714,326,302,36),"arrange",dispatch_tab=="arrange")
	if dispatch_tab=="arrange" and station.id!="expeditions":
		_draw_dispatch_arrange(station)
		return
	var rows=station.rows
	var pages=maxi(1,ceili(rows.size()/4.0))
	queue_page=clampi(queue_page,0,pages-1)
	if rows.is_empty():
		_panel(Rect2(406,375,1156,378))
		_text("当前没有订单",Vector2(441,445),30,TEXT,true)
		_fit_text(station.block if station.block!="" else "使用“直接安排”就地提交，也可前往目标页面查看完整详情。",Vector2(441,492),1070,21,GOLD)
		_fit_text("等待位是已经扣料、尚未开工的订单；与待修库存不是同一个数量。",Vector2(441,537),1070,18,MUTED)
	for i in range(mini(4,rows.size()-queue_page*4)):
		var row=rows[queue_page*4+i]
		var rect=Rect2(406,375+i*98,1156,91)
		if station.id=="expeditions": _draw_dispatch_march(row,rect)
		else: _draw_dispatch_job(row,rect,queue_page*4+i+1-int(station.active))
	_fit_text("整批交付进度 · 旧档超额等待单保留，降至3单以下可继续提交" if station.id!="expeditions" else "前往阶段按所选采集方案估算，战损、矿量和仓容会改变归队时间。",Vector2(427,791),790,16,MUTED)
	_button("queuePrev","上一页",Rect2(1243,791,130,35),null,false,queue_page>0)
	_button("queueNext","%d/%d 下一页"%[queue_page+1,pages],Rect2(1387,791,174,35),null,false,queue_page<pages-1)
	if station.id=="expeditions": _button("expeditionHistory","归队记录",Rect2(406,797,204,30))

func _dispatch_groups():
	return info.dispatch.stations + [info.dispatch.expeditions]

func _dispatch_station(id):
	for station in _dispatch_groups():
		if station.id == id: return station
	return info.dispatch.stations[0]

func _dispatch_text(value, pos: Vector2, width, size_px = 17, color = TEXT):
	var px = maxi(14, int(round(size_px*ui_scale)))
	var text_value = str(value)
	if font.get_string_size(text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
		while text_value.length() > 0 and font.get_string_size(text_value + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
			text_value = text_value.left(text_value.length()-1)
		text_value += "…"
	draw_string(font, pos, text_value, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)

func _dispatch_wait_label(station):
	if station.block != "": return station.block
	if station.waitingSlots > 0: return "等待 %d/%d" % [station.waiting, station.waitingSlots]
	return "无等待队列"

func _draw_dispatch_station(station, rect: Rect2, on_base):
	var id = ("dispatchOpen:" if on_base else "dispatchSelect:") + station.id
	var active = not on_base and station.id == dispatch_selected
	var color = GREEN if station.active > 0 else GOLD if station.damaged > 0 else MUTED
	_panel(rect, Color("29382c") if active or hover == id else Color("172322"), GOLD if active or hover == id else LINE)
	draw_rect(Rect2(rect.position, Vector2(3, rect.size.y)), color)
	var p = rect.position + Vector2(12, 0)
	_dispatch_text(station.name, p+Vector2(0, 23), 191, 17, TEXT)
	_dispatch_text(("工作 %d/%d" % [station.active, station.slots]) if station.active > 0 else station.status, p+Vector2(202, 23), rect.size.x-225, 15, color)
	var current = station.block if station.block != "" else "待修 %d 辆 · 尚未安排" % station.damaged if station.damaged > 0 else "空闲 · 点击安排作业"
	if station.active > 0:
		if station.id == "expeditions": current = "最近预计归队 " + _time(station.nextMs)
		else:
			var next = station.rows[0]
			for j in station.rows:
				if not j.waiting and j.remainingMs < next.remainingMs: next = j
			current = next.name + " · " + _time(station.nextMs)
	_dispatch_text(current, p+Vector2(0, 45), rect.size.x-24, 15, color)
	var queue_label = _dispatch_wait_label(station)
	if station.id == "expeditions": queue_label = "采集 / 突袭 · 点击查看各队阶段"
	elif station.block != "": queue_label = "点击查看解锁与建设入口"
	elif station.waiting > 0: queue_label += " · 下项 " + station.rows[station.active].name
	elif station.id == "repair": queue_label += " · 待修 %d 辆" % station.damaged
	elif station.id == "building": queue_label = "%d 个并行施工位 · 点击展开" % station.slots
	_dispatch_text(queue_label, p+Vector2(0, 65), rect.size.x-24, 14, GOLD if station.waiting > 0 else MUTED)
	_hit(id, rect, station.id)

func _draw_base_dispatch():
	_text("全基地作业", Vector2(1210, 174), 27, TEXT, true)
	_dispatch_text("工作 %d 项 · 等待 %d 项 · 点击逐级展开" % [info.dispatch.active, info.dispatch.waiting], Vector2(1210, 201), 375, 16, GOLD)
	var groups = _dispatch_groups()
	for i in range(groups.size()): _draw_dispatch_station(groups[i], Rect2(1207, 216+i*81, 377, 75), true)
	_button("nav:dispatchAll", "展开调度中心  Q", Rect2(1207, 792, 377, 31), "queues")

func _dispatch_destination():
	var station = _dispatch_station(dispatch_selected)
	if station.id == "building":
		_navigate("base")
		base_panel = "facility"
	elif station.block != "": _navigate("industry")
	elif station.get("kind", "") == "production": _action("facility:"+station.id, station.id)
	else: _navigate(station.page)

func _dispatch_project(j):
	if j.kind == "building":
		if catalog.buildingNames.has(j.target):
			_navigate("base")
			selected_building = j.target
			base_panel = "facility"
		else: _navigate("industry")
	elif j.kind == "research":
		selected_tech = j.target
		for node in catalog.researchTree:
			if node.id == j.target: research_branch = node.branch
		_navigate("research")
	elif j.kind == "repair":
		repair_unit = j.target
		_navigate("repair")
	else:
		selected_class = CLASSES.find(catalog.units[j.target].classId)
		tier = int(catalog.units[j.target].tier)
		_action("facility:"+j.get("facility", "factory"), j.get("facility", "factory"))

func _draw_dispatch_job(j, rect: Rect2, order):
	_panel(rect, Color("172322"), LINE)
	var p = rect.position + Vector2(15, 0)
	var status = "等待 #%d" % order if j.waiting else "施工中" if j.kind == "building" else "研究中" if j.kind == "research" else "作业中"
	_dispatch_text(status + " · " + j.name, p+Vector2(0, 28), 677, 20, GOLD if j.waiting else TEXT)
	_dispatch_text("距完成 " + _time(j.remainingMs), p+Vector2(729, 28), 394, 18, GREEN)
	var detail = "预计 " + _time(j.waitMs) + " 后开工" if j.waiting else "已交付 %d / %d 辆" % [j.completed, j.total] if j.kind in ["production", "repair"] else "本项目进度 %d%%" % int(j.progress*100)
	_dispatch_text(detail, p+Vector2(0, 61), 635, 17, MUTED)
	_bar(Rect2(p.x, p.y+79, 653, 5), j.progress, GOLD if j.waiting else GREEN)
	_button("dispatchProject:"+str(int(j.seq)), "查看项目", Rect2(p.x+681, p.y+49, 129, 34), j)
	_button("cancel:"+str(int(j.seq)), "取消", Rect2(p.x+823, p.y+49, 85, 34), {"seq": j.seq}, false, not _command_pending())
	if not j.waiting: _button("accelerate:"+str(int(j.seq)), "免费完成" if j.acceleration == 0 else "%s 金币完成" % _amount(j.acceleration), Rect2(p.x+921, p.y+49, 204, 34), {"seq": j.seq}, false, s.wallet.gold >= j.acceleration and not _command_pending())

func _draw_dispatch_march(m, rect: Rect2):
	_panel(rect, Color("172322"), LINE)
	var p = rect.position+Vector2(15, 0)
	var mode = " · 按仓容返航" if m.get("returnAtCapacity",false) else ""
	_dispatch_text(m.name + " · " + m.targetName + " [%d,%d] · " % [m.x, m.y] + m.phaseName + mode, p+Vector2(0, 27), 732, 19, TEXT)
	_dispatch_text("预计归队 " + _time(m.returnMs), p+Vector2(762, 27), 360, 18, GREEN)
	_dispatch_text("本段 " + _time(m.phaseMs) + " · %d 辆 · 携带 %s / %s" % [m.count, _amount(m.held), _amount(m.capacity)], p+Vector2(0, 60), 750, 17, GOLD)
	_bar(Rect2(p.x, p.y+78, 737, 5), m.progress, GREEN)
	_button("dispatchMarch:"+m.id, "定位队伍", Rect2(p.x+774, p.y+47, 171, 38), m.id)
	_button("recall:"+m.id, "返航中" if m.phase == "returning" else "召回", Rect2(p.x+958, p.y+47, 164, 38), m.id, false, m.phase != "returning" and not _command_pending())

func _draw_vip():
	_title("指挥官特权", "VIP  /  OFFLINE BENEFITS")
	var v = info.vip
	_text("VIP %d" % v.level, Vector2(42, 248), 42, GOLD, true)
	_text("累计模拟充值 %d 金币" % v.paidGold, Vector2(229, 233), 20, TEXT)
	_text("已达到最高特权" if v.nextThreshold == null else "距离 VIP %d 还需 %d 金币" % [v.level + 1, v.nextThreshold - v.paidGold], Vector2(229, 265), 16, MUTED)
	_panel(Rect2(40, 292, 981, 469))
	var xs = [57, 137, 291, 417, 557, 701, 845]
	var labels = ["等级", "累计金币", "建筑并行", "工作 / 等待", "行军上限", "免费完成", "每日金币"]
	for i in range(xs.size()):
		_text(labels[i], Vector2(xs[i], 324), 16, GOLD)
	_fit_text("各厂 / 科研 / 维修", Vector2(407, 346), 143, 12, MUTED)
	for i in range(catalog.vipLevels.size()):
		var row = catalog.vipLevels[i]
		var y = 371 + i * 34
		if i == int(v.level):
			draw_rect(Rect2(48, y - 23, 965, 32), Color("344132"))
		var values = ["V%d" % i, str(int(row.threshold)), str(int(row.building)), "1 + %d 等待" % row.waiting, str(int(row.marches)), "%d 分钟" % row.freeMinutes, str(int(row.dailyGold))]
		for c in range(xs.size()):
			_text(values[c], Vector2(xs[c], y), 16, TEXT if i <= v.level else MUTED)
	_panel(Rect2(1046, 202, 514, 559), Color("15201e"), GOLD.darkened(0.5))
	_text("当前特权", Vector2(1070, 241), 26, GOLD, true)
	var perks = ["生产速度 +%d%% · 改装速度 +%d%%" % [v.production, v.refit], "科研速度 +%d%% · 行军速度 +%d%%" % [v.research, v.marchSpeed], "战役经验 +%d%% · 仓储容量 +%d%%" % [v.xp, v.storage], "整批作业 / 采集余时 ≤ %d 分钟自动完成" % v.freeMinutes]
	for i in range(perks.size()):
		_text(perks[i], Vector2(1070, 282 + i * 33), 16, TEXT)
	_button("vipDaily", "领取每日 VIP 补给 · %d 金币" % v.dailyGold, Rect2(1068, 407, 470, 43), null, true, v.dailyAvailable and not _command_pending())
	draw_line(Vector2(1068, 474), Vector2(1536, 474), LINE)
	if settings_advanced:
		_text("root · 本机管理", Vector2(1070, 511), 24, TEXT, true)
		_text("仅模拟充值，无真实付款。金币及 VIP 随存档保存。", Vector2(1070, 544), 15, MUTED)
		_text("当前档案：" + s.nickname, Vector2(1070, 575), 17, GOLD)
		if info.rootUnlocked:
			_button("rootRecharge", "输入模拟充值金币", Rect2(1068, 600, 470, 44), null, true, not _command_pending())
			_button("rootPassword", "修改密码", Rect2(1068, 660, 220, 39))
			_button("rootLogout", "锁定 root", Rect2(1300, 660, 238, 39))
		else:
			_button("rootLogin", "输入密码解锁 root", Rect2(1068, 600, 470, 44), null, true)
			_text("初始密码见随游戏附带的 README。", Vector2(1070, 682), 15, MUTED)
	else:
		_text("本机管理入口位于设置 → 高级。",Vector2(1070,530),19,MUTED)
		_text("免费时长不抵扣往返行军。",Vector2(1070,583),20,GOLD)
	_text("VIP 保留建造位与加速福利；各厂、科研、维修固定 1 工作 + 3 等待，不随 VIP 变化。", Vector2(43, 797), 15, MUTED)
	_button("nav:queues", "查看作业队列", Rect2(1275, 781, 284, 37), "queues")

func _draw_sprite_polygon(meta, origin: Vector2, pivot: Vector2, scale_value: float, color = Color.WHITE):
	var tex = _asset(meta.atlas)
	if not meta.has("outline"):
		var silhouette = PackedVector2Array()
		var uv = PackedVector2Array()
		var atlas_size = tex.get_size()
		for point in meta.hull:
			var local = Vector2(point[0], point[1])
			silhouette.append(local)
			uv.append((local + Vector2(meta.rect[0], meta.rect[1])) / atlas_size)
		meta.outline = silhouette
		meta.uv = uv
	draw_set_transform(origin - pivot * scale_value, 0, Vector2.ONE * scale_value)
	draw_colored_polygon(meta.outline, color, meta.uv, tex)
	draw_set_transform(Vector2.ZERO)

func _unit_recipe(quote, title, pos: Vector2, width=575):
	_panel(Rect2(pos,Vector2(width,69)),Color("111b1b"),LINE)
	_fit_text(title+" · 单辆 "+_time(quote.duration),pos+Vector2(10,23),width-20,16,GOLD)
	if quote.sourceUnitId == "" and title.begins_with("改装"):
		_text("I 阶无原型车，无法改装",pos+Vector2(10,53),15,MUTED)
		return
	var index=0
	for resource in RES:
		if quote.unitCost.get(resource,0)<=0: continue
		var x=pos.x+9+index*94
		_icon(RES.find(resource),Rect2(x,pos.y+35,25,25))
		_fit_text(_amount(quote.unitCost[resource]),Vector2(x+27,pos.y+55),65,15,TEXT)
		index+=1
	if quote.has("coreCost"):
		_core_icon(quote.coreCost.id,Rect2(pos.x+width-108,pos.y+34,28,28))
		_text("×1",pos+Vector2(width-76,55),15,GOLD)

func _draw_factory():
	var facility = "refit" if production_mode=="refit" else selected_factory
	var factory = info.facilities[facility]
	_title(factory.name+" · Lv.%d"%factory.level, "BASE / INDUSTRY / WORKSHOP")
	_fit_text("独立车间 · 1个工作位 + 3个等待位",Vector2(829,147),493,18,GOLD)
	for i in range(4):
		_button("class:" + str(i), catalog.classNames[CLASSES[i]], Rect2(40 + i * 284, 200, 269, 60), i, selected_class == i)
	for t in range(1, 8):
		var gate = int(catalog.units[CLASSES[selected_class]+"_t"+str(t)].unlock.factoryLevel)
		_button("tier:" + str(t), ["I 轻型", "II 中型", "III 重型", "IV 进阶", "V 主力", "VI 核心", "VII 精密"][t - 1]+" ·%d级"%gate, Rect2(40 + (t - 1) * 163, 278, 150, 42), t, tier == t)
	var u = catalog.units[_unit_id()]
	var effective = info.unitStats[u.unitId]
	var quote = _factory_quote()
	_panel(Rect2(40, 339, 615, 434), Color("162020"), LINE)
	_text("第 %d 阶 · %s工厂 %d 级解锁" % [tier,"改装及制造" if production_mode=="refit" else "本",u.unlock.factoryLevel], Vector2(60, 365), 16, GOLD)
	_text(u.name, Vector2(60, 400), 27, TEXT, true)
	if production_mode=="refit" and quote.sourceUnitId!="":
		for side in range(2):
			var id=quote.sourceUnitId if side==0 else u.unitId
			var st=info.unitStats[id]
			var p=Vector2(60+side*293,412)
			_image(id,Rect2(p,Vector2(270,121)))
			_fit_text(catalog.units[id].name+" · "+("消耗原车" if side==0 else "产出新车")+" ×%d"%quantity,p+Vector2(0,144),278,15,TEXT)
			_fit_text("攻 %d / 生命 %d / 防御 %d"%[st.attack,st.hp,st.defense],p+Vector2(0,166),278,15,GOLD)
	else:
		_image(u.unitId, Rect2(105, 406, 488, 173))
	_fit_text("攻击 %s · 生命 %s · 防御 %s · 载重 %s" % [_amount(effective.attack),_amount(effective.hp),_amount(effective.defense),_amount(effective.load)], Vector2(60, 600), 575,18,GOLD)
	var manufacture_facility=selected_factory if selected_factory!="refit" else "factory2" if info.facilities.factory2.level>info.facilities.factory.level else "factory"
	var manufacture_quote=effective.produce2 if manufacture_facility=="factory2" else effective.produce
	_unit_recipe(manufacture_quote,"制造 / %s Lv.%d"%["二厂" if manufacture_facility=="factory2" else "一厂",info.facilities[manufacture_facility].level],Vector2(60,615))
	_unit_recipe(effective.refit,"改装 / 改装厂 Lv.%d / 原车×1"%info.facilities.refit.level,Vector2(60,694))
	_panel(Rect2(677, 339, 496, 434), Color("101a1b"), LINE)
	_text("低阶改装订单" if production_mode=="refit" else "新车制造订单",Vector2(696,378),23,TEXT,true)
	var blocked = quote.block!="" or quote.busy or quantity<=0 or quantity>quote.max
	var note = _disabled_reason("produce",null) if blocked else "本厂等级、科技和 VIP 共同决定单辆工时"
	_fit_text(note,Vector2(696,403),457,15,RED if blocked else MUTED)
	_text("待命 %d   出征 %d   待修 %d" % [s.available[u.unitId], effective.marching, s.damaged[u.unitId]], Vector2(696,430),16,GOLD)
	_text("本单数量（1—%d辆）"%catalog.productionBatchLimit,Vector2(696,454),15,MUTED)
	_button("qtyminus", "−", Rect2(696,465,40,42))
	_button("qtyplus", "+", Rect2(872,465,40,42))
	_fit_text("材料可供 %d 辆"%quote.max,Vector2(928,492),228,16,GOLD)
	for i in range(3):
		var preset=[50,100,500][i]
		_button("quantity:"+str(i),str(preset),Rect2(696+i*116,520,105,39),preset,quantity==preset)
	_button("quantityMax","MAX",Rect2(1044,520,109,39))
	var no_refit=production_mode=="refit" and quote.sourceUnitId==""
	if no_refit:
		_text("I阶无低阶原型，请选择II阶以上车辆",Vector2(696,589),17,MUTED)
	else:
		_fit_text("整批工时 %s · %d辆"%[_time(quote.duration*quantity),quantity],Vector2(696,585),457,20,TEXT,true)
		_fit_text("等待 %s · VIP减免后工时 %s"%[_time(quote.waitMs),_eta(_effective_time(quote.duration*quantity))],Vector2(696,610),457,15,MUTED)
		_fit_text("队列已满 · 本厂全部订单还需 "+_time(quote.waitMs) if quote.busy else ("预计全部交付 " if not blocked else "满足条件后预计交付 ")+_eta(quote.waitMs+_effective_time(quote.duration*quantity)),Vector2(696,634),457,17,GOLD if blocked else GREEN)
		_cost({"iron":quote.unitCost.get("iron",0),"oil":quote.unitCost.get("oil",0),"lead":quote.unitCost.get("lead",0)},Vector2(696,662),quantity)
		_cost({"titanium":quote.unitCost.get("titanium",0),"crystal":quote.unitCost.get("crystal",0)},Vector2(696,695),quantity)
	if quote.has("coreCost"):
		var core_id=quote.coreCost.id
		_core_icon(core_id,Rect2(949,672,28,28))
		_fit_text("需 %s / 有 %s"%[_amount(quantity),_amount(s.arsenal.cores[core_id])],Vector2(985,696),168,15,GOLD if s.arsenal.cores[core_id]>=quantity else RED)
	var label=quote.block.split("（")[0] if quote.block!="" else "等待位已满" if quote.busy else "加入等待队列" if quote.waitMs>0 else ("开始改装" if production_mode=="refit" else "投入生产")
	_button("produce",label,Rect2(696,717,272,39),null,true,not blocked and not _command_pending())
	_button("repairOpen","维修车间",Rect2(981,717,172,39))
	_panel(Rect2(1202,199,360,574),Color("121c1d"),LINE)
	_text("本厂作业",Vector2(1224,237),22,TEXT,true)
	if factory.waiting>factory.waitingSlots:
		_fit_text("另有 %d 单 · 见作业调度"%(factory.waiting-factory.waitingSlots),Vector2(1337,237),207,14,GOLD)
	_facility_job(facility,Vector2(1218,259),327)
	var waiting=info.jobs.filter(func(j):return j.kind=="production" and j.get("facility","factory")==facility and j.waiting)
	for i in range(int(factory.waitingSlots)):
		var y = 374+i*52
		draw_rect(Rect2(1219,y,325,46),Color("192725") if i<waiting.size() else Color("15201f"))
		_small("0%d"%(i+1),Vector2(1228,y+29),16,GOLD if i<waiting.size() else MUTED)
		if i>=waiting.size():
			_fit_text("空闲等待位",Vector2(1261,y+29),268,15,MUTED)
			continue
		var job=waiting[i]
		_fit_text(catalog.units[job.target].name+" ×%d"%job.total,Vector2(1261,y+19),268,15,TEXT)
		_fit_text("预计交付 "+_time(job.remainingMs),Vector2(1261,y+39),268,14,GOLD)
	_text("核心储备 · 查看全部 →",Vector2(1224,559),18,GOLD)
	_hit("inventoryCategory",Rect2(1220,535,329,34),"cores")
	for i in range(2):
		var core_id=u.classId+"_core"+str(i+6)
		_core_icon(core_id,Rect2(1224,572+i*55,42,42))
		_fit_text(catalog.coreNames[core_id],Vector2(1276,595+i*55),204,15,TEXT)
		_fit_text("×"+_amount(s.arsenal.cores[core_id]),Vector2(1476,595+i*55), 70,17,GOLD)
	_fit_text("进度条：本批已交付 / 本批总量",Vector2(1224,690),316,15,MUTED)
	_fit_text("取消仅退未交付部分的材料、核心与原车",Vector2(1224,718),316,14,MUTED)
	_fit_text("其他车间：返回工业区选择对应建筑",Vector2(1224,747),316,15,GOLD)
	_button("nav:queues","全部作业调度",Rect2(310,786,270,33),"queues")
	_button("coreDungeons","核心副本",Rect2(40,786,125,33))
	_button("budget","成本计划",Rect2(176,786,120,33),null,false,tier>=6)
	if production_mode=="refit": _button("refitCompare","原车 → 目标 · 详细比较",Rect2(602,786,570,33))
	_button("unitGuide","兵种图鉴 / 克制 / 实际属性",Rect2(1202,786,360,33))

func _factory_quote():
	return info.unitStats[_unit_id()]["refit" if production_mode == "refit" else "produce2" if selected_factory == "factory2" else "produce"]

func _facility_job(id, pos: Vector2, width):
	var f = info.facilities[id]
	var current = {}
	for j in info.jobs:
		if j.kind == "production" and j.get("facility", "factory") == id and not j.waiting:
			current = j
			break
	_draw_job_card(current, pos, width, f.name + " · 等待 %d/%d" % [f.waiting, f.waitingSlots])

func _draw_industry():
	_draw_district_scene("industry")

func _draw_repair():
	_title("装甲维修车间", "RECOVERY  /  RETURN TO THE FRONT")
	var summary = info.repairSummary
	_repair_all_button(Rect2(680,111,640,47))
	if info.repairAll.count>0:
		var shortfall=_missing_resources(info.repairAll.cost)
		if shortfall!="": _fit_text(shortfall+" · 点击上方查看资源",Vector2(680,183),640,16,RED)
	var labels = ["等待维修", "维修作业中", "累计永久损失"]
	var values = [summary.damaged, summary.repairing, summary.destroyed]
	for i in range(3):
		var p = Vector2(40 + i * 319, 200)
		_panel(Rect2(p, Vector2(301, 64)))
		_text(labels[i], p + Vector2(17, 29), 16, MUTED)
		_text("%d 辆" % values[i], p + Vector2(17, 56), 23, RED if i == 2 else GOLD, true)
	var rows: Array = []
	for u in catalog.unitList:
		if s.damaged[u.unitId] > 0 or info.unitStats[u.unitId].repairing > 0 or (repair_history and s.destroyedUnits[u.unitId] > 0):
			rows.append(u)
	_button("repairFilter","全部战损记录 · 切换当前待修" if repair_history else "当前待修 / 维修中 · 查看历史",Rect2(40,274,325,28),null,not repair_history)
	_fit_text(("历史与当前共 %d 类" if repair_history else "当前需处理 %d 类")%rows.size()+" · 永久损失无法修复",Vector2(388,295),587,15,MUTED)
	var pages = maxi(1, ceili(rows.size() / 8.0))
	repair_page = mini(repair_page, pages - 1)
	if rows.is_empty():
		_panel(Rect2(40, 312, 938, 428), Color("14201e"))
		_image("tank_t1", Rect2(335, 338, 300, 189))
		_text("当前没有待修或维修中的车辆", Vector2(302, 575), 24, TEXT, true)
		_text("可切换历史记录；永久损失无法修复。", Vector2(285, 618), 17, MUTED)
	else:
		for i in range(mini(8, rows.size() - repair_page * 8)):
			var u = rows[repair_page * 8 + i]
			var p = Vector2(40 + (i % 2) * 477, 312 + int(i / 2.0) * 106)
			_panel(Rect2(p, Vector2(461, 99)), Color("28382b") if repair_unit == u.unitId else Color("14201e"), GOLD if repair_unit == u.unitId else LINE)
			_image(u.unitId, Rect2(p + Vector2(9, 9), Vector2(133, 80)))
			_text(u.name, p + Vector2(151, 30), 19, TEXT, true)
			_text("待修 %d    维修中 %d" % [s.damaged[u.unitId], info.unitStats[u.unitId].repairing], p + Vector2(151, 59), 16, GOLD)
			_text("累计永久损失 %d" % s.destroyedUnits[u.unitId], p + Vector2(151, 84), 14, MUTED)
			_hit("repairUnit:" + u.unitId, Rect2(p, Vector2(461, 99)), u.unitId)
	_button("repairPrev", "上一页", Rect2(40, 756, 145, 37), null, false, repair_page > 0)
	_button("repairNext", "%d / %d 下一页" % [repair_page + 1, pages], Rect2(200, 756, 195, 37), null, false, repair_page < pages - 1)
	_text("点击车型调整数量；MAX按当前材料计算。", Vector2(424, 782), 15, MUTED)
	_panel(Rect2(1003, 200, 559, 593), Color("101b1a"), LINE)
	var u = catalog.units[repair_unit]
	var quote = info.unitStats[repair_unit].repair
	_text(u.name, Vector2(1025, 239), 27, TEXT, true)
	_image(u.unitId, Rect2(1220, 246, 280, 133))
	_text("待修 %d 辆" % s.damaged[repair_unit], Vector2(1025, 288), 21, GOLD)
	_text("当前可修 %d" % quote.max, Vector2(1025, 323), 17, GREEN)
	_text("修复后回到待命库存", Vector2(1025, 354), 14, MUTED)
	_text("维修数量", Vector2(1025, 430), 17, MUTED)
	_button("qtyminus", "−", Rect2(1025, 445, 75, 42))
	_button("qtyplus", "+", Rect2(1252, 445, 75, 42))
	_button("repairMax", "全部可修 MAX", Rect2(1347, 445, 189, 42))
	var progress="已送修 %d 辆 · 进度见下方"%info.unitStats[repair_unit].repairing if info.unitStats[repair_unit].repairing>0 else "暂无可维修车辆"
	if s.damaged[repair_unit]>0: progress="预计完成 "+_eta(quote.waitMs+_effective_time(quote.duration*quantity))
	_fit_text(progress,Vector2(1025,518),511,23,TEXT)
	_fit_text("单辆 %s · 整批 %s · 等待 %s"%[_time(quote.duration),_time(quote.duration*quantity),_time(quote.waitMs)],Vector2(1025,544),511,15,MUTED)
	_fit_text("单辆材料："+_cost_text(quote.unitCost),Vector2(1025,395),511,15,GOLD)
	if s.damaged[repair_unit]>0: _cost(quote.unitCost, Vector2(1025, 578), quantity)
	_button("repairStart", "维修等待队列已满" if quote.busy else "暂无待修车辆" if s.damaged[repair_unit] == 0 else "开始修复 %d 辆" % quantity, Rect2(1025, 605, 511, 43), null, true, not quote.busy and quantity > 0 and quantity <= quote.max and not _command_pending())
	if s.damaged[repair_unit]>0 and (quote.busy or quantity<=0 or quantity>quote.max): _text(_disabled_reason("repairStart",null),Vector2(1025,666),15,RED)
	_job("repair", Vector2(1025, 671), 511)
	_text("正式战损：同型号合计 ×80% 向上取整可维修；其余永久损失。演习不消耗战车。", Vector2(43, 818), 16, MUTED)

func _formation_tactics(_formation, player_side):
	if player_side: return info.commanderStats
	if deployment.has("attributes") and not deployment.attributes.is_empty(): return deployment.attributes.commander
	var guard_tech = deployment.get("guardTech",0)
	return {"initiative":100+guard_tech*3,"extraFire":100+guard_tech*4}

func _draw_army():
	var deploying = screen == "deployment" and not deployment.is_empty()
	var gathering = deploying and deployment.command.get("mission","")=="gather"
	var estimate = _gather_estimate(_site(), draft, deployment.command.get("returnAtCapacity",false)) if gathering else {}
	_title("战前编队 · " + deployment.title if deploying else "作战编队", "PRE-BATTLE DEPLOYMENT  /  REVIEW · ADJUST · CONFIRM" if deploying else "BATTLE GROUP  /  SIX POSITION DOCTRINE",true)
	if deploying and deployment.command.type=="march":
		var transport_load=0
		for slot in draft:
			if slot!=null: transport_load+=slot.count*info.unitStats[slot.unitId].load
		if gathering:
			_fit_text("出征 %d 辆 · 空位 %d · 单格上限 %d"%[estimate.vehicles,draft.count(null),info.leadership],Vector2(618,139),449,17,TEXT)
		_button("departurePlan","本次总运力 %s · 行动计划"%_amount(transport_load),Rect2(1090,112,470,38),null,true)
	else:
		_text("单格上限  %d 辆" % int(info.leadership), Vector2(1360, 148), 19, GOLD)
	var own_stats = _formation_tactics(draft, true)
	_button("tacticRules","先手 / 二次开火规则",Rect2(1080,155,480,25))
	_button("powerDetails","战力 %s / 满编上限 %s"%[_amount(_formation_power(draft,true)),_amount(info.power.ceiling)],Rect2(535,201,321,28))
	_button("formationPower","最大战力",Rect2(298,201,110,28))
	_button("formationTier","最高兵阶",Rect2(417,201,110,28))
	if deploying:
		var enemy_stats = _formation_tactics(deployment.enemy, false)
		var chance = clampf(10 + (own_stats.extraFire - enemy_stats.extraFire) * 0.1, 0, 35)
		if deployment.get("unknown",false): _text("我方指挥官先手 %d · 二次开火 %d；敌情未知，出征可能遭遇战损。"%[own_stats.initiative,own_stats.extraFire],Vector2(43,175),17,GOLD)
		else:
			_text("我方指挥官先手 %d / 敌方 %d  ·  %s   |   二次开火 %d / %d  ·  我方 %.1f%%" % [own_stats.initiative, enemy_stats.initiative, "我方先攻" if own_stats.initiative >= enemy_stats.initiative else "敌方先攻", own_stats.extraFire, enemy_stats.extraFire, chance], Vector2(43, 175), 16, GOLD)
	else:
		_text("指挥官：先手 %d · 二次开火 %d（实际概率取决于对手）" % [own_stats.initiative, own_stats.extraFire], Vector2(43, 175), 13, GOLD)
	_text("前排  /  FRONT LINE", Vector2(47, 219), 16, GOLD)
	for i in range(6):
		var p = Vector2(40 + (i % 3) * 279, 236 + int(i / 3.0) * 243)
		var active = selected_slot == i
		_panel(Rect2(p, Vector2(265, 219)), Color("232e28") if active else Color("151f20"), GOLD if active else LINE)
		_small("0" + str(i + 1), p + Vector2(15, 28), 20, GOLD)
		var st = draft[i] if draft.size() == 6 else null
		_small("战力 "+_amount(info.power.units[st.unitId]*st.count) if st!=null else "空位",p+Vector2(116,27),14,GOLD)
		if st != null:
			var unit = catalog.units[st.unitId]
			var actual = info.unitStats[st.unitId]
			_image(unit.unitId, Rect2(p + Vector2(10, 28), Vector2(162, 86)))
			_text("×%d" % st.count, p+Vector2(187,77),24,GOLD,true)
			_text(unit.name, p+Vector2(14,127),19,TEXT,true)
			_fit_text("攻 %d · 生命 %d · 防 %d" % [actual.attack,actual.hp,actual.defense],p+Vector2(14,153),238,15,GOLD)
			_fit_text("总生命 %s · 载重 %s" % [_amount(actual.hp*st.count),_amount(actual.load*st.count)],p+Vector2(14,179),238,15,TEXT)
			_fit_text({"tank":"逐列1–3发","tank_destroyer":"对列单体","spg":"对列1–2发","rocket":"固定6发"}[unit.classId]+" · 对"+{"tank":"火箭","tank_destroyer":"坦克","spg":"歼击","rocket":"火炮"}[unit.classId]+" +25%",p+Vector2(14,204),238,14,MUTED)
		else:
			_small("+", p + Vector2(112, 117), 44, LINE.lightened(0.3))
			_text("选择右侧战车部署", p + Vector2(52, 179), 15, MUTED)
		_hit("slot:" + str(i), Rect2(p, Vector2(265, 219)), i)
	_text("后排  /  SUPPORT LINE", Vector2(47, 473), 14, GOLD)
	if deploying:
		_button("formationAuto", "自动满编", Rect2(40, 725, 148, 44))
		_button("slotclear", "清空阵位", Rect2(202, 725, 141, 44))
		_button("slotminus", "−", Rect2(357, 725, 53, 44))
		_button("slotplus", "+", Rect2(424, 725, 53, 44))
		_button("slotcount", "输入数量", Rect2(491, 725, 162, 44), null, false, draft[selected_slot] != null)
		_button("slotmax", "MAX", Rect2(667, 725, 190, 44), null, false, draft[selected_slot] != null)
		var problem = _deployment_problem()
		_button("deploymentCancel", "← 返回世界" if deployment.command.type=="march" else "← 返回战役", Rect2(40, 783, 215, 42))
		var mission_text="演习 · 无战损" if deployment.command.training else "远征 · 返城后入库" if deployment.command.type=="march" else "正式出战 · 结算战损"
		var warning=false
		if gathering:
			warning=estimate.excess>0 or (estimate.limited and estimate.amount==0)
			mission_text="预计入库 %s · 溢出 %s"%[_amount(estimate.store),_amount(estimate.excess)] if estimate.excess>0 else "预计入库 "+_amount(estimate.store)
			if estimate.limited and estimate.amount==0: mission_text="预计空载 · 仍会交战"
			if estimate.pending: mission_text="正在核对仓容…"
		_fit_text(mission_text, Vector2(267, 810), 291, 16, RED if warning else GOLD)
		_button("deploymentConfirm", "正在出战…" if deployment_pending else "确认出征" if deployment.command.type=="march" else "确认演习" if deployment.command.training else "确认出战", Rect2(569, 783, 288, 42), null, true, problem == "" and not deployment_pending and not _command_pending())
		if problem!="": _text(problem,Vector2(43,777),13,RED)
	else:
		_button("formationAuto", "自动满编", Rect2(40, 725, 147, 47))
		_button("formationSave", "保存编队" + (" *" if dirty else ""), Rect2(201, 725, 167, 47), null, true, not _command_pending())
		_button("presetSave", "保存预设", Rect2(382, 725, 144, 47))
		_button("slotclear", "清空阵位", Rect2(540, 725, 141, 47))
		_button("slotminus", "−", Rect2(695, 725, 55, 47))
		_button("slotplus", "+", Rect2(762, 725, 55, 47))
		_button("slotcount","输入数量",Rect2(40,787,143,35),null,false,draft[selected_slot]!=null)
		_button("slotmax","补齐本格",Rect2(196,787,142,35),null,false,draft[selected_slot]!=null)
		_button("nav:doctrine","六格攻击图解",Rect2(350,787,209,35),"doctrine")
		_button("nav:inventory","完整库存口径",Rect2(573,787,245,35),"inventory")
	_panel(Rect2(906, 199, 654, 631 if gathering else 596), Color("111b1c"), LINE)
	if gathering: _draw_capacity_return(estimate)
	_text("敌军部署" if deploying and deployment_enemy else "待命装甲", Vector2(929, 236), 24, TEXT, true)
	if deploying:
		_button("deploymentEnemy", "返回待命部队" if deployment_enemy else "查看敌军部署", Rect2(1097, 215, 179, 36), null, deployment_enemy)
	if deploying and deployment_enemy:
		_button("enemyAttributes","敌军加成属性",Rect2(1300,215,242,36),deployment.get("attributes",{}))
		_mini_formation(deployment.enemy, Vector2(925, 283), Vector2(194, 170))
		_text("过期情报仅供参考；建议重新侦察。" if deployment.get("stale",false) else "先核对敌方阵位，再安排己方前后排。", Vector2(929, 682), 17, RED if deployment.get("stale",false) else GOLD)
		_text("坦克横排 · 歼击单体 · 火炮纵列 · 火箭全体", Vector2(929, 716), 16, MUTED)
		if deployment.get("unknown",false): _text("守军未知；这里不显示实时隐藏部队。",Vector2(929,646),20,RED,true)
		if not deployment.get("unknown",false):
			var own_hp = 0
			var enemy_hp = 0
			for st in draft:
				if st!=null: own_hp += info.unitStats[st.unitId].hp * st.count
			for st in deployment.get("attributes",{}).get("army",[]):
				enemy_hp += st.hp * st.count
			_text("我方 / 已知敌方生命 %s / %s · %s" % [_amount(own_hp),_amount(enemy_hp),"承伤储备偏低" if own_hp<enemy_hp else "需结合克制判断"],Vector2(929,646),17,RED if own_hp<enemy_hp else GOLD)
		_text("确认后出发行军，到达才交战；物资返城后入库。" if deployment.command.type=="march" else "确认后立即进入战斗，返回不产生战损。", Vector2(929, 751), 16, MUTED)
		return
	var entries = _reserve_entries()
	var pages = maxi(1,ceili(entries.size()/6.0))
	reserve_page = mini(reserve_page,pages-1)
	_button("reserveClass",catalog.classNames.get(reserve_class,"全部兵种"),Rect2(925,264,155,35))
	_button("reserveTier","全部阶级" if reserve_tier==0 else "阶级 %d"%reserve_tier,Rect2(1090,264,132,35))
	_button("reserveFilter",{"owned":"有待命","all":"全部型号","damaged":"有待修"}[reserve_filter],Rect2(1232,264,148,35))
	_button("reserveSort","数量 ↓" if reserve_sort else "阶级 ↑",Rect2(1390,264,152,35))
	for i in range(mini(6,entries.size()-reserve_page*6)):
		var u=entries[reserve_page*6+i]
		var p=Vector2(925+(i%3)*207,313+int(i/3.0)*102)
		_panel(Rect2(p,Vector2(195,92)),Color("253a2d") if compare_unit==u.unitId else Color("192322"),GOLD if compare_unit==u.unitId else LINE)
		_image(u.unitId,Rect2(p+Vector2(3,1),Vector2(104,52)))
		_text("%d"%s.available[u.unitId],p+Vector2(128,35),23,GOLD)
		_text(u.name,p+Vector2(9,68),15)
		_text("待修 %d"%s.damaged[u.unitId],p+Vector2(9,87),13,MUTED)
		_hit("selectReserve",Rect2(p,Vector2(195,92)),u.unitId)
	_button("reservePrev","上一页",Rect2(1285,217,108,38),null,false,reserve_page>0)
	_button("reserveNext","%d/%d 下一页"%[reserve_page+1,pages],Rect2(1400,217,144,38),null,false,pages>1)
	_draw_replacement(Rect2(925,531,617,207))
	for i in range(s.presets.size()):
		_button("presetLoad:"+str(i),s.presets[i].name.substr(0,6),Rect2(925+i*122,750,114,34),i)
	var total=0
	var occupied=0
	for slot in draft:
		if slot!=null:
			total+=slot.count
			occupied+=1
	if not deploying or deployment.command.type!="march":
		_text("已编 %d 辆 · 空缺 %d 格 · 编入不另扣库存"%[total,6-occupied],Vector2(929,818),14,MUTED)
	if not deploying: _button("nav:presets","预设管理",Rect2(1390,785,154,29),"presets")
	elif deployment.command.type=="march" and not gathering:
		_button("departurePlan","出征 %d 辆 · 空位 %d · 单格上限 %d / 行动计划"%[total,6-occupied,info.leadership],Rect2(925,784,618,36))

func _affordable(cost):
	for id in cost:
		if s.wallet.get(id, 0) < cost[id]:
			return false
	return true

func _core_texture(id):
	return id if id.ends_with("7") else "core_" + id.trim_suffix("_core6")

func _core_icon(id, rect: Rect2):
	var advanced = id.ends_with("7")
	_image(_core_texture(id), rect)
	var badge = Rect2(rect.position + Vector2(rect.size.x - 25, rect.size.y - 16), Vector2(26, 16))
	draw_rect(badge, Color("393321") if advanced else Color("173329"))
	draw_rect(badge, GOLD if advanced else GREEN, false, 1)
	_small("VII" if advanced else "VI", badge.position + Vector2(3, 12), 12, GOLD if advanced else GREEN)

func _item_icon(id, rect: Rect2):
	if "_core" in id:
		_core_icon(id, rect)
	elif id in RES:
		_icon(RES.find(id), rect)
	else:
		_image(id, rect)

func _inventory_entries():
	var entries: Array = []
	for item in info.inventory:
		if inventory_category != "all" and item.category != inventory_category:
			continue
		if inventory_category in ["cores", "vehicles"] and inventory_class != "all" and item.get("classId", "") != inventory_class:
			continue
		if inventory_owned and item.quantity + item.get("reserved", 0) + item.get("incoming", 0) + item.get("producing", 0) <= 0:
			continue
		entries.append(item)
	return entries

func _draw_inventory():
	_title("资源一览", "DEPOT  /  MATERIALS · CORES · VEHICLES · COMMAND")
	_button("nav:attributes","属性 / 战力一览",Rect2(1040,111,282,47),"attributes")
	var categories = [["all", "全部"], ["materials", "矿产 / 金币"], ["cores", "改装核心"], ["vehicles", "战车库存"], ["items", "指挥官物品"]]
	for i in range(categories.size()):
		_button("inventoryCategory:" + categories[i][0], categories[i][1], Rect2(40 + i * 250, 201, 233, 43), categories[i][0], inventory_category == categories[i][0])
	_button("inventoryOwned", "仅显示持有" if inventory_owned else "显示零库存", Rect2(1300, 201, 260, 43), null, inventory_owned)
	if inventory_category in ["cores", "vehicles"]:
		var classes = ["all"] + CLASSES
		for i in range(classes.size()):
			_button("inventoryClass:" + classes[i], "全部车系" if i == 0 else catalog.classNames[classes[i]], Rect2(40 + i * 177, 258, 161, 32), classes[i], inventory_class == classes[i])
	else:
		_text("可用库存不含已投入订单的材料；战车总量包含待命、出征、待修与改装中的原车。", Vector2(42, 282), 15, MUTED)
	var entries = _inventory_entries()
	var pages = maxi(1, int(ceil(entries.size() / 12.0)))
	inventory_page = mini(inventory_page, pages - 1)
	for i in range(mini(12, entries.size() - inventory_page * 12)):
		var item = entries[inventory_page * 12 + i]
		var pos = Vector2(40 + (i % 4) * 386, 308 + int(i / 4.0) * 150)
		var color = GOLD if item.quantity > 0 else MUTED
		_panel(Rect2(pos, Vector2(362, 134)), Color("172321"), GOLD.darkened(0.65) if item.category == "cores" and item.tier == 7 else LINE)
		_item_icon(item.icon, Rect2(pos + Vector2(12, 17), Vector2(88, 72)))
		_text(item.name, pos + Vector2(113, 32), 18, TEXT, true)
		_small(_amount(item.quantity), pos + Vector2(113, 62), 26, color)
		if item.category == "vehicles":
			_text("待命 %d · 出征 %d · 待修 %d" % [item.available, item.marching, item.damaged], pos + Vector2(15, 98), 14, MUTED)
			_text("维修 %d · 改装 %d · 待产 %d" % [item.repairing, item.refitting, item.producing], pos + Vector2(15, 121), 14, MUTED)
		elif item.category == "materials":
			_text("订单占用 %s · 运输中 %s" % [_amount(item.reserved), _amount(item.incoming)], pos + Vector2(15, 101), 14, MUTED)
			_text("可用金币" if item.id == "gold" else "自产 %s / 时 · 容量 %s" % [_amount(info.rates[item.id]), _amount(info.capacity)], pos + Vector2(15, 123), 13, GOLD)
		elif item.category == "cores":
			_text("VI 阶改装 / 制造材料" if item.tier == 6 else "VII 阶精密制造材料", pos + Vector2(15, 101), 14, GOLD)
			_text("订单占用 %s · 点击查看来源" % _amount(item.reserved), pos + Vector2(15, 123), 13, MUTED)
		else:
			_text(item.description, pos + Vector2(15, 108), 14, MUTED)
		_hit("inventoryItem:" + item.id, Rect2(pos, Vector2(362, 134)), item.id)
	if entries.is_empty():
		_text("当前筛选下没有物品，可切换分类或显示零库存。", Vector2(492, 480), 23, MUTED)
	_text("共 %d 项 · K千 / M百万 / G十亿 / T万亿 · 点击查看精确值" % entries.size(), Vector2(42, 796), 16, MUTED)
	_button("inventoryPrev", "上一页", Rect2(1122, 771, 130, 43), null, false, inventory_page > 0)
	_text("%d / %d" % [inventory_page + 1, pages], Vector2(1290, 799), 19, GOLD)
	_button("inventoryNext", "下一页", Rect2(1405, 771, 155, 43), null, false, inventory_page < pages - 1)

func _inventory_details(id):
	for item in info.inventory:
		if item.id != id:
			continue
		var lines: Array[String] = [item.name, "库存数量：" + _amount(item.quantity) + "（精确值 " + QuantityFormat.exact(item.quantity) + "）", ""]
		if item.category == "vehicles":
			lines.append("待命 %d / 出征 %d / 待修 %d / 维修中 %d / 改装占用 %d" % [item.available, item.marching, item.damaged, item.repairing, item.refitting])
			lines.append("待产 %d（尚未完成，不计入现有总量）；累计永久损失 %d（不计入现有总量）。" % [item.producing, item.destroyed])
			lines.append("前往工厂制造或改装，前往维修车间修复战损。编队只是预设，不重复扣除待命库存。")
		elif item.category == "cores":
			lines.append("可用 %d / 已投入订单 %d。取消未完成订单时，核心按剩余数量退回。" % [item.quantity, item.reserved])
			for d in catalog.dungeons:
				for drop in d.drops:
					if drop.id==id: lines.append("主线 %02d %s：首通 %d，重复 %d—%d（等概率整数）。"%[d.index+1,d.name,drop.first,drop.min,drop.max])
			lines.append("用途：制造或改装对应车系的 %d 阶战车，每辆 1 个。VI 与 VII 阶核心不能通用。" % item.tier)
		elif item.category == "materials":
			lines.append("可用 %d / 订单占用 %d / 运输中 %d。" % [item.quantity, item.reserved, item.incoming])
			lines.append("订单占用已从钱包扣除；运输中物资回城才可使用。两者不重复计入可用库存。")
			if item.id != "gold":
				var protection=info.protection.resources[item.id]
				lines.append("仓储保护 %.2f%% · 保护额度 %s\n当前受保护 %s / 可被掠夺 %s。金币与道具不在掠夺范围。"%[protection.bps/100.0,_amount(protection.limit),_amount(protection.protectedStock),_amount(protection.lootable)])
				lines.append("每小时自产 %d，仓储上限 %d。奖励可超过自产仓储上限；满仓时暂停自产。" % [info.rates[item.id], info.capacity])
				lines.append("资源统筹 +%.1f%% / 本资源专精 +%.1f%%，两项相加；仓储科技 +%.1f%%。"%[info.researchQuotes.resourceOutput.effectCurrent,info.researchQuotes[item.id+"Output"].effectCurrent,info.researchQuotes.storage.effectCurrent])
				lines.append("空仓至满仓约 %.1f 小时；1—120级统一增长曲线，详情见图书馆。"%(float(info.capacity)/maxf(1,info.rates[item.id])))
		else:
			lines.append(item.description + "，详情见指挥官页面。")
		_details("资源详情 / " + item.name, "\n".join(lines))
		return

func _settlement_rewards():
	var rewards: Array = []
	if report.mode == "training":
		return rewards
	var wallet = report.get("transport",{}).get("cargo",report.rewards) if report.mode=="world" else report.rewards
	for id in RES:
		if wallet.get(id, 0) > 0:
			rewards.append({"name": catalog.resourceNames[id], "icon": id, "count": wallet[id], "cargo": report.mode == "world"})
	for id in report.get("coreRewards", {}):
		if report.coreRewards[id] > 0:
			rewards.append({"name": catalog.coreNames[id], "icon": id, "count": report.coreRewards[id], "cargo": false})
	var growth = report.get("growth", {})
	for entry in [["xp", "经验"], ["prestige", "声望"], ["books", "统率书"], ["skillPoints", "技能点"]]:
		if growth.get(entry[0], 0) > 0:
			rewards.append({"name": entry[1], "icon": "growth:"+entry[0], "count": growth[entry[0]], "cargo": false})
	return rewards

func _cargo_label():
	return report.get("transport", {}).get("label", "历史战时装运记录 · 旧档无入库凭据")

func _draw_settlement():
	var summary = report.summary
	_cover(_battle_environment(), Rect2(0, 0, 1600, 900), Color(0.22, 0.26, 0.23))
	_panel(Rect2(25, 22, 1550, 95), Color("16231e"), GOLD.darkened(0.35))
	_text(("演习胜利" if report.mode == "training" else "作战胜利") if report.winner == 0 else ("演习失利" if report.mode == "training" else "行动受挫"), Vector2(49, 78), 37, GOLD if report.winner == 0 else RED, true)
	_fit_text(report.title, Vector2(328, 66), 826, 28, TEXT, true)
	var outcome = "第 %d 回合结束 · %s先手，超时判负" % [report.rounds,"我方" if report.tactics.firstSide==0 else "敌方"] if report.get("endReason","")=="round-limit" else "战后结算  /  %d 回合" % report.rounds
	_text(outcome + " · " + ("演习记录 · 未扣兵" if report.mode == "training" else "已自动结算"), Vector2(330, 95), 15, MUTED)
	_button("nav:inventory", "资源一览", Rect2(1370, 43, 179, 47), "inventory")
	_button("battleField", "查看战场", Rect2(1180,43,176,47))
	_text("本次所得" if report.mode != "training" else "演习不发放资源或成长奖励", Vector2(42, 150), 19, GOLD, true)
	if report.mode == "world":
		_text(_cargo_label(), Vector2(325, 150), 15, MUTED)
	var rewards = _settlement_rewards()
	var pages = maxi(1, int(ceil(rewards.size() / 10.0)))
	settlement_reward_page = mini(settlement_reward_page, pages - 1)
	if pages > 1:
		_button("rewardPrev", "←", Rect2(1286, 127, 56, 30), null, false, settlement_reward_page > 0)
		_text("%d / %d" % [settlement_reward_page + 1, pages], Vector2(1370, 150), 16, GOLD)
		_button("rewardNext", "→", Rect2(1473, 127, 70, 30), null, false, settlement_reward_page < pages - 1)
	for i in range(mini(10, rewards.size() - settlement_reward_page * 10)):
		var reward = rewards[settlement_reward_page * 10 + i]
		var p = Vector2(40 + (i % 5) * 308, 167 + int(i / 5.0) * 71)
		_panel(Rect2(p, Vector2(288, 61)), Color("192721"), LINE)
		_reward_icon(reward.icon, Rect2(p + Vector2(8, 6), Vector2(47, 47)))
		_fit_text(reward.name, p + Vector2(63, 24), 213, 16, TEXT)
		_small("+" + _amount(reward.count), p + Vector2(63, 51), 23, GOLD)
		_fit_text(("已入库" if report.get("transport", {}).get("status") == "returned" else "装运中") if reward.cargo else "已结算", p + Vector2(222, 49),58,14,MUTED)
		_hit("rewardInfo:"+str(i),Rect2(p,Vector2(288,61)),reward)
	if rewards.is_empty():
		_panel(Rect2(40, 167, 1520, 132), Color("131e1b"), LINE)
		_text("本场没有奖励。" if report.mode != "training" else "仅推演战术，实际部队与库存保持不变。", Vector2(70, 238), 23, MUTED)
	for side in range(2):
		var team = summary.teams[side]
		var p = Vector2(40 + side * 775, 321)
		_panel(Rect2(p, Vector2(745, 381)), Color("12221c") if side == 0 else Color("251c18"), GREEN.darkened(0.4) if side == 0 else RED.darkened(0.4))
		_text("我方作战统计" if side == 0 else "敌方作战统计", p + Vector2(20, 34), 24, GREEN if side == 0 else RED, true)
		_text("出战 %d   生还 %d   损失 %d" % [team.sent, team.survived, team.lost], p + Vector2(21, 66), 19, TEXT)
		_text("有效伤害  " + _amount(team.damage), p + Vector2(21, 99), 26, GOLD, true)
		var columns = [327, 407, 484, 586]
		_text("阵位 / 战车", p + Vector2(20, 132), 14, MUTED)
		for i in range(4):
			_text(["出战", "生还", "损失", "有效伤害"][i], p + Vector2(columns[i], 132), 14, MUTED)
		for i in range(team.rows.size()):
			var row = team.rows[i]
			var y = 155 + i * 31
			_small(str(int(row.slot)), p + Vector2(20, y + 15), 15, GOLD)
			_image(row.unitId, Rect2(p + Vector2(42, y - 7), Vector2(64, 30)))
			_text(row.name, p + Vector2(111, y + 15), 15, TEXT)
			var values = [row.sent, row.survived, row.lost, row.damage]
			for col in range(4):
				_small(_amount(values[col]) if col==3 else str(int(values[col])), p + Vector2(columns[col], y + 15), 17, RED if col == 2 and row.lost > 0 else GOLD if col == 3 else TEXT)
		_fit_text("暴击 %d · 未命中 %d · 溢出伤害 %s · 精确值见详细战报" % [team.critical, team.miss, _amount(maxi(0, team.nominal - team.damage))], p + Vector2(21, 366),701,15,MUTED)
	_panel(Rect2(40, 717, 1520, 78), Color("16201d"), LINE)
	_text("演习损失 %d 辆 · 实际扣除 0 辆" % summary.teams[0].lost if report.mode == "training" else "我方损失 %d 辆  ·  可维修 %d 辆  ·  永久损失 %d 辆" % [summary.teams[0].lost, summary.repairable, summary.destroyed], Vector2(61, 748), 22, GOLD, true)
	var hints=summary.get("feedback",[])
	_fit_text(hints[0] if not hints.is_empty() else "历史回放不会再次发奖。",Vector2(62,779),763,17,MUTED)
	_fit_text("仓库待修 %d · 本单可送修 %d 辆"%[info.repairSummary.damaged,info.repairAll.count] if info.repairSummary.damaged>0 else "当前暂无待修车辆",Vector2(850,748),344,16,GOLD)
	if info.repairSummary.damaged>0:
		_fit_text(_repair_material_text() if info.repairAll.count>0 else "维修队列已满",Vector2(850,778),344,15,TEXT)
	_button("battleAdvice","战术建议",Rect2(1210,731,142,42))
	_button("battleAdvanced","高级详情",Rect2(1370,731,171,42))
	var next=_next_battle_target()
	var actions=[["battleDetails","详细战报",null],["battleReplay","回放",null],["nav:army","补兵 / 编队","army"],["nav:repair","维修车间","repair"],["repairAll","批量送修",null],["rematch","再次挑战",null],["nav:campaign","返回世界" if report.mode=="world" else "返回战役","world" if report.mode=="world" else "campaign"],["battleNext","下一关",next] if not next.is_empty() else ["nav:objectives","成长目标","objectives"]]
	for i in range(actions.size()): _button(actions[i][0],actions[i][1],Rect2(40+i*192,818,176,49),actions[i][2],i==7,_repair_all_ready() if actions[i][0]=="repairAll" else not _command_pending() if actions[i][0] in ["rematch","battleNext"] else true)

func _next_battle_target():
	if report.get("winner",1)!=0 or report.get("mode","") in ["training","world"]: return {}
	var target=report.get("target",{})
	if target.get("type","")=="battle":
		var index=int(target.stage)+1
		if index<catalog.stages.size() and info.stageStatus[index].unlocked: return {"type":"battle","stage":index}
	elif target.get("type","")=="dungeon":
		for i in range(catalog.dungeons.size()-1):
			if catalog.dungeons[i].id==target.dungeonId and info.dungeonStatus[i+1].block=="": return {"type":"dungeon","dungeonId":catalog.dungeons[i+1].id}
	return {}

func _reward_icon(id,rect):
	if not id.begins_with("growth:"):
		_item_icon(id,rect)
		return
	var kind=id.trim_prefix("growth:")
	var color={"xp":GREEN,"prestige":GOLD,"books":Color("a4bdc7"),"skillPoints":Color("c7a4d5")}[kind]
	var p=rect.position
	var scale=rect.size.x/48.0
	draw_rect(rect.grow(-3*scale),Color("101a19"))
	draw_rect(rect.grow(-3*scale),color.darkened(0.4),false,1.0)
	if kind=="books":
		for x in [10,25]:
			draw_rect(Rect2(p+Vector2(x,12)*scale,Vector2(13,25)*scale),color.darkened(0.3))
			for y in [18,23,28]: draw_line(p+Vector2(x+3,y)*scale,p+Vector2(x+10,y)*scale,color,1.5)
	elif kind=="xp":
		for y in [17,26,35]: draw_polyline(PackedVector2Array([p+Vector2(12,y)*scale,p+Vector2(24,y-6)*scale,p+Vector2(36,y)*scale]),color,3,true)
	else:
		var points=PackedVector2Array()
		for i in range(10): points.append(rect.get_center()+Vector2.from_angle(-PI/2+i*PI/5)*(16 if i%2==0 else 7)*scale)
		draw_colored_polygon(points,color)
		if kind=="skillPoints": draw_circle(rect.get_center(),4*scale,PANEL)

func _effective_time(ms):
	return maxf(0, ms - info.vip.freeMinutes * 60000)

func _eta(ms):
	return "立即完成" if ms <= 0 else _time(ms)

func _tech_rect(node):
	return Rect2(52 + node.col * 340, (282 + node.row * 114) if node.branch=="combat" else (296 + node.row * 150), 282, 105)

func _draw_research():
	_title("科研技术树", "RESEARCH BUREAU  /  ECONOMY · INDUSTRY · LOGISTICS · COMBAT")
	_text("科研中心 Lv.%02d" % int(s.buildings.lab), Vector2(1070, 148), 19, GOLD)
	for i in range(catalog.researchBranches.size()):
		var branch = catalog.researchBranches[i]
		_button("researchBranch:" + branch.id, branch.name, Rect2(40 + i * 387, 199, 359, 48), branch.id, branch.id == research_branch)
	_panel(Rect2(40, 268, 1054, 480), Color("101a1b"), LINE)
	var nodes = {}
	for node in catalog.researchTree:
		nodes[node.id] = node
	# Connections are drawn behind nodes; arrowheads show progression direction.
	for node in catalog.researchTree:
		if node.branch != research_branch:
			continue
		for pre in info.researchQuotes[node.id].prerequisites:
			var parent = nodes[pre.id]
			if parent.branch != research_branch: continue
			var a = _tech_rect(parent).get_center() + Vector2(142, 0)
			var b = _tech_rect(node).get_center() - Vector2(142, 0)
			var tint = GREEN.darkened(0.4) if pre.current >= pre.level else LINE
			var mid = (a.x + b.x) * 0.5
			if parent.col == node.col:
				a = _tech_rect(parent).get_center() + Vector2(110, 52)
				b = _tech_rect(node).get_center() + Vector2(110, -52)
				draw_line(a, b, tint, 2, true)
			else:
				draw_polyline(PackedVector2Array([a, Vector2(mid, a.y), Vector2(mid, b.y), b]), tint, 2, true)
				draw_line(b, b + Vector2(-7, -5), tint, 2, true)
				draw_line(b, b + Vector2(-7, 5), tint, 2, true)
	for node in catalog.researchTree:
		if node.branch != research_branch:
			continue
		var rect = _tech_rect(node)
		var q = info.researchQuotes[node.id]
		var level = int(s.tech[node.id])
		var active = node.id == selected_tech
		var tint = GREEN if q.block == "" else MUTED
		_panel(rect, Color("343a2b") if active else Color("192625"), GOLD if active else LINE)
		_text(node.name, rect.position + Vector2(16, 30), 21, TEXT, true)
		_small("%02d / 120" % level, rect.position + Vector2(185, 29), 16, GOLD)
		_text("生命 +%d%% / 防御 +%d%%"%[s.tech.armorPlating*3,s.tech.armorPlating*2] if node.id=="armorPlating" else node.effect + " %.1f%%" % q.effectCurrent, rect.position + Vector2(16, 58), 14, MUTED)
		_bar(Rect2(rect.position + Vector2(16, 75), Vector2(133, 4)), level / float(catalog.MAX_LEVEL), GOLD)
		_text("已满级" if level == int(catalog.MAX_LEVEL) else "研究中 / 已排队" if q.duplicate else "可研究" if q.block == "" else "前置未满足", rect.position + Vector2(157, 89), 13, GOLD if q.duplicate else tint)
		_hit("techSelect:" + node.id, rect, node.id)
	var node = nodes[selected_tech]
	var q = info.researchQuotes[selected_tech]
	var level = int(s.tech[selected_tech])
	_panel(Rect2(1123, 268, 437, 480), Color("14201e"), GOLD.darkened(0.6))
	_text(node.name, Vector2(1146, 309), 28, TEXT, true)
	_text("Lv.%02d → %02d / 120" % [level, mini(int(catalog.MAX_LEVEL),level + 1)], Vector2(1147, 340), 19, GOLD)
	var effect_hint={"accuracy":"每级命中 +0.15个百分点", "evasion":"每级闪避 +0.2个百分点", "critical":"每级暴击率 +0.2个百分点", "criticalDamage":"每级+0.5百分点 · 基础暴击额外50%", "armorResistance":"每级抗暴 +0.1个百分点", "defense":"每级减伤评级+25 · 满级比例减伤23.08%", "armorPlating":"每级生命+3% · 基础防御+2%"}.get(selected_tech,node.effect)
	_fit_text(effect_hint, Vector2(1147, 373),392,16,MUTED)
	_fit_text(_research_gain_text(selected_tech,q),Vector2(1147,403),392,21,GOLD)
	_text("科研中心 %d 级 · 当前 %d" % [q.lab,s.buildings.lab], Vector2(1147, 439), 16, GREEN if s.buildings.lab >= q.lab else RED)
	if q.prerequisites.is_empty():
		_text("基础节点 · 无前置科技", Vector2(1147, 471), 16, GREEN)
	for i in range(q.prerequisites.size()):
		var pre = q.prerequisites[i]
		_text("%s %d 级 · 当前 %d" % [catalog.techNames[pre.id],pre.level,pre.current], Vector2(1147, 471 + i * 29), 16, GREEN if pre.current >= pre.level else RED)
		_hit("techSelect:" + pre.id, Rect2(1143,450+i*29,393,28),pre.id)
	if level>=int(catalog.MAX_LEVEL):
		_text("科技已满级 · 当前效果持续生效",Vector2(1147,557),19,GOLD)
		_text("可前往编队查看实际属性与战力。",Vector2(1147,601),17,MUTED)
	else:
		var research_cost = q.booked.unitCost if q.booked != null else q.unitCost
		_cost({"iron":research_cost.get("iron",0),"oil":research_cost.get("oil",0),"lead":research_cost.get("lead",0)}, Vector2(1146, 534))
		_cost({"titanium":research_cost.get("titanium",0),"crystal":research_cost.get("crystal",0)}, Vector2(1146, 567))
		_text("预计完成  " + _eta(q.booked.remainingMs if q.booked != null else q.waitMs + q.duration), Vector2(1147, 605), 21, TEXT, true)
		_text("原时长 " + _time(q.booked.rawRemainingMs if q.booked != null else q.rawDuration) + " · VIP 免 " + str(int(info.vip.freeMinutes)) + " 分钟", Vector2(1147, 632), 15, MUTED)
		_text("等待 " + _time(q.booked.waitMs if q.booked != null else q.waitMs) + " · 效果从完成时生效", Vector2(1147, 656), 15, MUTED)
	if q.booked!=null:
		_research_job_button(q.booked,Rect2(1145,671,393,49))
	else:
		_button("research:" + selected_tech, "已在队列中" if q.duplicate else "已达 120 级" if level>=int(catalog.MAX_LEVEL) else "前置条件未满足" if q.block != "" else "队列已满" if info.queues.research.full else "立即研究" if q.duration == 0 and q.waitMs == 0 else "加入研究计划", Rect2(1145, 671, 393, 49), selected_tech, true, not info.queues.research.full and not q.duplicate and q.block == "" and _affordable(q.unitCost) and not _command_pending())
	_hit("nav:lab",Rect2(1144,418,395,31),"base")
	_text("连线表示前置依赖；科技等级越高，所需前置等级也会提高。", Vector2(42, 782), 17, MUTED)
	_text("机动推进每级额外 +3 先手；精密弹道每级额外 +4 二次开火。出征后保留属性快照。", Vector2(42, 811), 15, MUTED)
	_button("nav:queues", "研究队列  %d 工作 / %d 等待 →" % [info.queues.research.active,info.queues.research.waiting], Rect2(1123, 771, 437, 47), "queues")

func _chapter_pager(id, page, pages):
	_button(id+"Prev","←",Rect2(1345,198,56,39),maxi(0,page-1),false,page>0)
	_fit_text("%d / %d"%[page+1,pages],Vector2(1415,224),78,17,GOLD)
	_button(id,"→",Rect2(1504,198,56,39),mini(pages-1,page+1),false,page<pages-1)

func _world_enemy_attributes(site_id):
	if not s.intel.has(site_id): return {}
	return {"army":info.knownGuardStats.get(site_id,[]),"commander":info.knownGuardCommanders[site_id],"stale":s.now-s.intel[site_id].at>=info.worldInterval,"scouted":true}

func _research_gain_text(id,q):
	if id=="armorPlating":
		var level=int(s.tech.armorPlating)
		var next_level=mini(level+1,int(catalog.MAX_LEVEL))
		return "生命 +%d%% → +%d%% · 防御 +%d%% → +%d%%"%[level*3,next_level*3,level*2,next_level*2]
	return "收益 %.1f%% → %.1f%%"%[q.effectCurrent,q.effectNext]

func _flat_defense(st):
	return st.get("defense",0) if st.has("baseDefense") or st.has("damageReduction") else 0

func _damage_reduction(st):
	var rating=st.get("damageReduction",0) if st.has("baseDefense") or st.has("damageReduction") else st.get("defense",0)
	return 100.0*rating/(10000+rating)

func _enemy_attribute_text(data):
	if data==null or data.is_empty(): return "守军属性未知。请先在世界地图侦察目标；未知不代表没有守军或没有加成。"
	var team=data.commander
	var own=info.commanderStats
	var chance=clampf(10+(team.extraFire-own.extraFire)*0.1,0,35)
	var lines: Array[String]=[]
	if data.get("scouted",false): lines.append("情报已过期，请重新侦察；以下仅为已知守军。" if data.get("stale",false) else "已侦察的守军属性；到达前敌军可能发生变化。")
	lines.append("【敌方指挥官 · 全军属性】")
	lines.append("先手 %d（我方 %d，%s）  |  连击 / 二次开火 %d（我方 %d）"%[team.initiative,own.initiative,"敌方先攻" if team.initiative>own.initiative else "我方先攻",team.extraFire,own.extraFire])
	lines.append("对当前我方的连击概率 %.1f%%；最多追加一次，追加攻击力为一半。"%chance)
	lines.append("先手和连击不绑定阵位，不随某组车辆阵亡而降低。")
	var stacks=data.army
	if stacks.is_empty():
		lines.append("\n当前已知阵位没有驻守车辆。")
		return "\n".join(lines)
	var mods=stacks[0]
	lines.append("\n【战斗属性 · 未计对手抵消与条件光环】")
	lines.append("攻击加成 +%.1f%%  |  命中加成 +%.1f%%  |  闪避 +%.1f%%"%[(mods.get("attackBonus",10000)-10000)/100.0,mods.accuracy/100.0,mods.evasion/100.0])
	lines.append("暴击率 %.1f%%（基础 %.1f%% + 加成 %.1f%%）  |  暴击额外伤害 +%.1f%%"%[(catalog.rules.battle.baseCritBps+mods.crit)/100.0,catalog.rules.battle.baseCritBps/100.0,mods.crit/100.0,(mods.get("critMultiplierBps",15000)-10000)/100.0])
	lines.append("抗暴装甲 %.1f%%  |  比例减伤 %.2f%%；车辆防御按各目标组存活数先抵扣攻击。"%[mods.armor/100.0,_damage_reduction(mods)])
	lines.append("基础命中 %.1f%%；实际命中、暴击需抵消目标闪避、抗暴，并受概率上限约束。"%(catalog.rules.battle.baseHitBps/100.0))
	lines.append("\n【各阵位 · 已计科技与成长，未计条件光环】")
	for st in stacks:
		var unit=catalog.units[st.unitId]
		lines.append("%d号 %s ×%d：攻击 %s / 单车生命 %s / 防御 %s（基础 %s） / 本组总防御 %s"%[st.slot,unit.name,st.count,_amount(st.attack*st.get("attackBonus",10000)/10000.0),_amount(st.hp),_amount(_flat_defense(st)),_amount(st.get("baseDefense",0)),_amount(_flat_defense(st)*ceili(st.totalHp/float(st.hp)))])
	lines.append("\n【在场车系光环 · 同系不叠加，全系阵亡后失效】")
	var classes=[]
	var descriptions={"tank":"全军攻击另乘 +%.1f%%","tank_destroyer":"全军暴击率 +%.1f%%","spg":"承受歼击车伤害减少 %.1f%%","rocket":"承受火箭车伤害减少 %.1f%%"}
	for st in stacks:
		if st.classId in classes: continue
		classes.append(st.classId)
		lines.append(catalog.classNames[st.classId]+"："+descriptions[st.classId]%(catalog.rules.battle.classProfiles[st.classId].aura.value/100.0))
	lines.append("克制额外倍率取决于具体攻击双方；上列加成不会重复叠加到面板属性。")
	return "\n".join(lines)

func _enemy_attributes(data):
	_details("敌军加成属性 / 战前情报",_enemy_attribute_text(data))

func _draw_campaign():
	if campaign_mode == "dungeon":
		_draw_dungeons()
		return
	var chapter=int(selected_stage/16)
	_title("钢铁远征 · "+catalog.chapters[chapter].name, "CAMPAIGN / CHAPTERS")
	_text("战役进度  %d / %d" % [s.cleared.size(),catalog.stages.size()], Vector2(43,179), 17, GOLD)
	_button("campaignMode:dungeon", "切换：核心副本", Rect2(1331,119,231,44), "dungeon")
	campaign_chapter_page=clampi(campaign_chapter_page,0,ceili(catalog.chapters.size()/6.0)-1)
	for n in range(6):
		var c=campaign_chapter_page*6+n
		if c>=catalog.chapters.size(): break
		_button("chapter:"+str(c),"%d  %s"%[c+1,catalog.chapters[c].name],Rect2(40+n*217,198,205,39),c,c==chapter)
	_chapter_pager("chapterPage",campaign_chapter_page,ceili(catalog.chapters.size()/6.0))
	for n in range(16):
		var i=chapter*16+n
		var p = Vector2(40 + (n % 4) * 214, 253 + int(n / 4.0) * 130)
		var cleared = info.stageStatus[i].cleared
		var unlocked = info.stageStatus[i].unlocked
		_panel(Rect2(p, Vector2(202, 117)), Color("343a2b") if selected_stage == i else Color("172222"), GOLD if selected_stage == i else LINE)
		_small("%d–%02d" % [chapter+1,n+1], p + Vector2(14, 31), 23, GOLD if unlocked else MUTED)
		_text("已占领" if cleared else "可挑战" if unlocked else "未解锁",p+Vector2(126,29),13,GREEN if cleared else MUTED)
		_text(catalog.stageNames[i].split(" · ")[-1], p + Vector2(14, 66), 20, TEXT if unlocked else MUTED, true)
		var f=catalog.stages[i].formation
		var lo=7
		var hi=1
		var troops=0
		for st in f:
			if st!=null:
				lo=mini(lo,catalog.units[st.unitId].tier)
				hi=maxi(hi,catalog.units[st.unitId].tier)
				troops+=st.count
		_text("%d—%d 阶 · %d 辆"%[lo,hi,troops],p+Vector2(14,97),14,MUTED)
		_hit("stage:" + str(i), Rect2(p, Vector2(202, 117)), i)
	_panel(Rect2(907, 253, 653, 550), Color("111b1c"), LINE)
	var stage = catalog.stages[selected_stage]
	_text(stage.name, Vector2(932, 294), 29, TEXT, true)
	_text(stage.hint.substr(0,29), Vector2(932, 329), 16, MUTED)
	_text(stage.hint.substr(29), Vector2(932, 354), 16, MUTED)
	_text("守军战力 "+_amount(_formation_power(stage.formation,false)), Vector2(932, 387), 18, GOLD)
	_button("enemyAttributes","敌军加成属性",Rect2(1352,362,182,32),stage.enemy)
	_mini_formation(stage.formation, Vector2(928, 403), Vector2(190, 88))
	var cleared=info.stageStatus[selected_stage].cleared
	var rewards=stage.repeatReward if cleared else stage.reward
	var growth=stage.repeatGrowth if cleared else stage.growth
	_fit_text("重复挑战 · 声望 +%d（首通一半） · 基础经验 +%d"%[growth.prestige,growth.xp] if cleared else "首通 · 技能点 +%d / 统率书 +%d / 声望 +%d"%[growth.skillPoints,growth.books,growth.prestige],Vector2(932,611),602,17,GOLD)
	_fit_text("仅资源与声望，经验正常获得" if cleared else "基础经验 +%d · 下列资源与金币一并结算"%growth.xp,Vector2(932,637),602,15,MUTED)
	_cost({"iron":rewards.iron,"oil":rewards.oil,"lead":rewards.lead},Vector2(929,660),1,false)
	_cost({"titanium":rewards.get("titanium",0),"crystal":rewards.crystal,"gold":rewards.gold},Vector2(929,701),1,false)
	_button("training", "战术演习 · 无战损", Rect2(929, 749, 270, 43), null, false, not _command_pending())
	var unlocked = info.stageStatus[selected_stage].unlocked
	_button("attack", "发起进攻", Rect2(1215, 749, 319, 43), null, true, unlocked and not _command_pending())
	_text("%d章架空行动 · 演习无掉落；正式胜利推进关卡。"%catalog.chapters.size(),Vector2(43,814),15,MUTED)

func _draw_dungeons():
	_title("核心行动", "CORE OPERATIONS")
	_button("campaignMode:stage", "切换：主线副本", Rect2(1331,119,231,44), "stage")
	selected_dungeon = clampi(selected_dungeon, 0, catalog.dungeons.size()-1)
	var chapter=int(selected_dungeon/16)
	_text("%d章 · 每章16关   |   已突破 %d / %d   |   首通固定，重复随机"%[catalog.coreChapters.size(),s.arsenal.cleared.size(),catalog.dungeons.size()],Vector2(43,179),17,GOLD)
	core_chapter_page=clampi(core_chapter_page,0,ceili(catalog.coreChapters.size()/5.0)-1)
	for c in range(core_chapter_page*5,mini(catalog.coreChapters.size(),core_chapter_page*5+5)):
		var cleared = 0
		for i in range(c*16,c*16+16):
			if info.dungeonStatus[i].cleared: cleared+=1
		_button("coreChapter:"+str(c),"%d  %s  %d/16"%[c+1,catalog.coreChapters[c],cleared],Rect2(40+(c%5)*260,198,248,39),c,c==chapter)
	_chapter_pager("coreChapterPage",core_chapter_page,ceili(catalog.coreChapters.size()/5.0))
	for local in range(16):
		var i = chapter*16+local
		var d=catalog.dungeons[i]
		var status=info.dungeonStatus[i]
		var p=Vector2(40+(local%4)*214,253+int(local/4.0)*130)
		_panel(Rect2(p,Vector2(202,117)),Color("343a2b") if i==selected_dungeon else Color("172222"),GOLD if i==selected_dungeon else LINE)
		_small("%d-%02d"%[chapter+1,local+1],p+Vector2(12,27),20,GOLD)
		_core_icon(d.classId+"_core7",Rect2(p+Vector2(145,6),Vector2(45,45)))
		_fit_text(catalog.classNames[d.classId],p+Vector2(12,54),178,19,TEXT,true)
		_fit_text("VI  %d—%d"%[d.drops[0].min,d.drops[0].max],p+Vector2(12,75),178,14,GOLD)
		_fit_text("VII %d—%d"%[d.drops[1].min,d.drops[1].max],p+Vector2(12,93),178,14,GOLD)
		_fit_text(("已突破" if status.cleared else "可挑战" if status.block=="" else "未开放")+" · 工厂%d级"%d.factoryLevel,p+Vector2(12,111),178,13,GREEN if status.cleared else MUTED)
		_hit("dungeon:"+str(i),Rect2(p,Vector2(202,117)),i)
	var d=catalog.dungeons[selected_dungeon]
	var status=info.dungeonStatus[selected_dungeon]
	_panel(Rect2(907,253,653,550),Color("111b1c"),LINE)
	_text(d.name,Vector2(930,286),24,TEXT,true)
	var legacy_clear=d.id in s.arsenal.cleared and maxf(s.buildings.factory,s.industry.factory2)<d.factoryLevel
	_text(catalog.classNames[d.classId]+"补给 · "+("旧通关可重打（新关需工厂 %d 级）" if legacy_clear else "制造工厂 %d 级")%d.factoryLevel,Vector2(931,313),17,GOLD)
	_fit_text("守军战力 %s · 科技 %d级"%[_amount(d.power),d.guardTech],Vector2(931,338),407,16,TEXT)
	_button("enemyAttributes","敌军加成属性",Rect2(1352,317,182,29),d.enemy)
	_mini_formation(d.formation,Vector2(928,350),Vector2(190,68))
	_text("本关只产出"+catalog.classNames[d.classId]+"的两种核心",Vector2(931,521),17,GOLD)
	for i in range(2):
		var drop=d.drops[i]
		var y=533+i*58
		_core_icon(drop.id,Rect2(934,y,49,49))
		_text(catalog.coreNames[drop.id],Vector2(998,y+21),18,TEXT,true)
		_text("首通 %d · 重复 %d—%d · 持有 %s"%[drop.first,drop.min,drop.max,_amount(s.arsenal.cores[drop.id])],Vector2(998,y+45),16,GOLD)
	var growth=d.repeatGrowth if status.cleared else d.growth
	_fit_text(("重复 · 声望减半" if status.cleared else "首通")+" · 经验 %s / 声望 %s / 统率书 %d"%[_amount(growth.xp),_amount(growth.prestige),growth.books],Vector2(932,677),602,16,GREEN)
	_text("统率书仅首通；两种核心独立随机；失败 / 演习无掉落。",Vector2(932,703),15,MUTED)
	_text(status.block if status.block!="" else "建议先演习评估战损；重复收益需扣除补兵成本。",Vector2(932,730),15,RED if status.block!="" else GOLD)
	_button("dungeonTraining","战术演习 · 无掉落",Rect2(929,749,270,43),null,false,not _command_pending())
	_button("dungeonAttack","发起核心行动",Rect2(1215,749,319,43),null,true,status.block=="" and not _command_pending())
	_button("coreRoute","章节曲线 / 补给预算",Rect2(40,788,247,36))
	_text("依次突破 · 跨章承接上一章末关 · 旧通关保持开放",Vector2(306,814),15,MUTED)

func _core_route_details():
	var lines: Array[String] = ["%d章各16关。每四关按坦克、歼击、火炮、火箭循环；产出只属于本关车系。"%catalog.coreChapters.size(), "首通固定，重复数量独立随机。以下100辆预算只计算VII核心的均值产出，不含首通、失败、前置关、材料与战损补兵，不是次数保证。", ""]
	for c in range(catalog.coreChapters.size()):
		var first=catalog.dungeons[c*16]
		var last=catalog.dungeons[c*16+15]
		lines.append("第%d章 %s：工厂%d—%d级；守军科技%d—%d级。"%[c+1,catalog.coreChapters[c],first.factoryLevel,last.factoryLevel,first.guardTech,last.guardTech])
		for b in range(4):
			var d=catalog.dungeons[c*16+b*4]
			var vi=d.drops[0]
			var vii=d.drops[1]
			lines.append("  %02d—%02d关：VI %d—%d；VII %d—%d。100辆VII核心约%d胜。"%[b*4+1,b*4+4,vi.min,vi.max,vii.min,vii.max,ceili(200.0/(vii.min+vii.max))])
		lines.append("")
	lines.append("旧16关分别映射到前四章前四关；既有节点可重打，新增关卡不赠送通关或补发首通。车辆仍为七阶，每辆VI / VII各消耗对应核心1个；矿产、维修、制造费用沿用当前规则。")
	_details("核心战线 · 难度与产出", "\n".join(lines))

func _mini_formation(formation, pos: Vector2, cell: Vector2):
	for i in range(6):
		var p = pos + Vector2(i % 3, int(i / 3.0)) * (cell + Vector2(7, 7))
		_panel(Rect2(p, cell), Color("1a2523"), LINE)
		_small(str(i + 1), p + Vector2(7, 18), 12, GOLD)
		if formation[i] != null:
			var st = formation[i]
			_image(st.unitId, Rect2(p + Vector2(16, 1), Vector2(cell.x - 28, cell.y - 21)))
			_text(catalog.units[st.unitId].name + " ×" + str(int(st.count)), p + Vector2(10, cell.y - 8), 12, TEXT)

func _site():
	for site in s.world:
		if site.id == selected_site:
			return site
	return s.world[0]

func _has_capacity_plan(target_id):
	var plan = info.get("capacityPlan")
	return plan is Dictionary and plan.targetId == target_id

func _gather_estimate(site, formation=null, limit_to_room=false):
	var q=info.marchQuotes[site.id]
	var payload=q.load
	var vehicles=0
	var amount=q.amount
	var gather=q.gatherMs
	# A draft can differ from the saved army. Include travel and the VIP allowance once.
	if formation!=null:
		payload=0
		for st in formation:
			if st!=null:
				vehicles+=st.count
				payload+=st.count*info.unitStats[st.unitId].load
		if site.kind=="mine":
			amount=mini(payload,site.reserve)
			gather=_effective_time(ceilf(amount*3600000.0/q.gatherRate))
	var limited = site.kind=="mine" and limit_to_room
	var ready = _has_capacity_plan(site.id)
	var normal_amount = amount
	var normal_duration = q.outboundMs+q.returnMs+gather
	var safe_amount = mini(amount,info.capacityPlan.limit) if ready else amount
	var safe_gather = _effective_time(ceilf(safe_amount*3600000.0/q.gatherRate))
	if limited and ready:
		amount = safe_amount
		gather = safe_gather
	var duration=q.outboundMs+q.returnMs+gather
	# Only an estimate. Casualties, other squads, upgrades and new orders may change the ledger.
	var space=maxi(0,info.capacity-s.wallet[site.resource]-floori((q.localRate*duration+s.remainders[site.resource])/3600000.0))
	var stored=mini(amount,space)
	return {"store":stored,"excess":amount-stored,"space":space,"amount":amount,"gather":gather,"duration":duration,"vehicles":vehicles,"load":payload,
		"limited":limited,"pending":limited and not ready,"ready":ready,"normalAmount":normal_amount,"normalDuration":normal_duration,
		"safeAmount":safe_amount,"saved":normal_duration-q.outboundMs-q.returnMs-safe_gather}

func _draw_capacity_return(estimate):
	var active = estimate.limited
	var box = Rect2(925,790,207,35)
	_button("capacityReturn","    按仓容提前返航",box,null,active,not deployment_pending)
	var mark = box.position + Vector2(17,9)
	draw_rect(Rect2(mark,Vector2(16,16)),TEXT,false,1.5)
	if active:
		draw_polyline(PackedVector2Array([mark+Vector2(3,7),mark+Vector2(7,12),mark+Vector2(14,3)]),TEXT,2.5,true)
	var summary = "预计归队 " + _time(estimate.duration)
	if not estimate.ready:
		summary = "正在核对仓容…"
	elif estimate.saved>0:
		summary += (" · 提前 " if active else " · 开启可提前 ") + _time(estimate.saved)
	else:
		summary += " · 归队时间不变"
	var hint = "按仓容估算，战后重算 · 其他队伍归队仍可能溢出" if active else "按运力采集 · 超过仓容的部分将丢弃"
	if active and estimate.ready and estimate.amount==0:
		hint = "预计采集 0 · 仍会攻矿，无空仓则直接返航"
	_fit_text(summary, Vector2(1146,802),400,16,GREEN if active else GOLD)
	_fit_text(hint, Vector2(1146,823),400,14,MUTED)

func _map_resized():
	if screen == "world": queue_redraw()

func _map_level_size() -> int:
	# The 1600x900 canvas is scaled to 70% at the smallest window. Keep the
	# level at least 14 screen pixels, including when the map itself is at 1x.
	var scale = clampf(get_viewport().get_final_transform().get_scale().x, 0.7, 1.0)
	return ceili(maxf(16.0, 14.0 / scale) * ui_scale - 0.0001)

func _map_hover_site() -> String:
	if hover.begins_with("site:") or hover.begins_with("siteLevel:"):
		return hover.get_slice(":", 1)
	return ""

func _map_badge(p: Vector2, label: String, px: int, occupied: Array[Rect2]) -> Rect2:
	# Reserve actual bounds, including neighbouring rows. Three digits can be
	# wider than one grid cell. A crowded marker still has its hover readout.
	var width = ceilf(latin.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x) + 6
	var height = px + 1
	var y = clampf(p.y - height * 0.5, MAP_RECT.position.y, MAP_RECT.end.y - height)
	for x in [p.x + 11, p.x - 11 - width]:
		var badge = Rect2(x, y, width, height)
		if not MAP_RECT.encloses(badge): continue
		var free_space = true
		for rect in occupied:
			if rect.intersects(badge):
				free_space = false
				break
		if free_space:
			occupied.append(badge.grow(2)) # Leave a gap between facing labels.
			return badge
	return Rect2()

func _draw_world():
	_title("世界行动", "STRATEGIC OPERATIONS  /  SECTOR MAP")
	_text("远征队列  %d / %d" % [s.marches.size(), info.vip.marches], Vector2(1350, 148), 19, GOLD)
	_panel(Rect2(40, 202, 974, 591), Color("1c2924"), LINE)
	_button("mapSearch", "坐标定位", Rect2(61, 208, 136, 32))
	_button("mapResource",catalog.resourceNames.get(map_resource,"敌军据点" if map_resource=="npc" else "全部资源"),Rect2(61,754,156,33))
	_button("mapLevel",["全部等级","Lv.1—20","Lv.21—40","Lv.41—60","Lv.61—80","Lv.81—100","Lv.101—120"][map_level],Rect2(229,754,143,33))
	_button("mapIntel",{"all":"全部情报","known":"已侦察","unknown":"未侦察","guarded":"已知有守军"}[map_intel],Rect2(384,754,182,33))
	_button("expeditionHistory","归队入库记录",Rect2(577,754,183,33))
	_text("◆ 据点   ○ 矿点",Vector2(779,777),16,GOLD)
	_button("mapHome", "我的基地", Rect2(206, 208, 136, 32))
	_button("mapSelected", "当前目标", Rect2(351, 208, 136, 32))
	_button("mapZoomOut", "−", Rect2(500, 208, 45, 32))
	_button("mapZoomIn", "+", Rect2(554, 208, 45, 32))
	var level_px = _map_level_size()
	var map_hint="%.1f×  滚轮缩放 / 右键拖动"%map_zoom
	var hover_site = _map_hover_site()
	var show_clear = not _map_matches(_site()) and hover_site.is_empty()
	if show_clear: map_hint="%.1f×"%map_zoom
	elif not hover_site.is_empty():
		for point in s.world:
			if hover_site==point.id:
				map_hint="%.1f×  %s  Lv.%d   [%02d, %02d]"%[map_zoom,point.name,point.level,point.x,point.y]
				break
	_fit_text(map_hint,Vector2(615,230),374,roundi(level_px/ui_scale),GOLD)
	if _asset("worldmap"):
		var tex = textures.worldmap
		var extent = Vector2.ONE * (32.0 / map_zoom)
		var region = Rect2((map_center - extent / 2.0) / 32.0 * tex.get_size(), extent / 32.0 * tex.get_size())
		draw_texture_rect_region(tex, MAP_RECT, region, Color(0.72, 0.8, 0.72))
	for i in range(33):
		var p = _map_point(Vector2(i, i))
		if p.x >= MAP_RECT.position.x and p.x <= MAP_RECT.end.x:
			draw_line(Vector2(p.x, MAP_RECT.position.y), Vector2(p.x, MAP_RECT.end.y), Color(0.8, 0.9, 0.8, 0.075))
		if p.y >= MAP_RECT.position.y and p.y <= MAP_RECT.end.y:
			draw_line(Vector2(MAP_RECT.position.x, p.y), Vector2(MAP_RECT.end.x, p.y), Color(0.8, 0.9, 0.8, 0.075))
	var home = _map_point(Vector2(s.home.x + 0.5, s.home.y + 0.5))
	if MAP_RECT.grow(-30).has_point(home):
		ambient.center = home
		ambient.visible = true
		ambient.queue_redraw()
		draw_circle(home, 8, GOLD)
		_text("基地", home + Vector2(-16, -11), 15, GOLD)
	for m in s.marches:
		for target in s.world:
			if target.id == m.targetId:
				var end = _map_point(Vector2(target.x + 0.5, target.y + 0.5))
				if not MAP_RECT.has_point(home) or not MAP_RECT.has_point(end):
					continue
				draw_dashed_line(home, end, GOLD, 1.4, 5, true)
				var p = clampf((s.now - m.startedAt) / maxf(1, m.dueAt - m.startedAt), 0, 1)
				if m.phase == "returning":
					p = 1 - p
				elif m.phase == "gathering":
					p = 1
				draw_circle(home.lerp(end, p), 4, Color("f5e9b6"))
	var occupied: Array[Rect2] = []
	if ambient.visible:
		occupied.append(Rect2(home-Vector2(24,30),Vector2(48,54)))
	var visible_sites=[]
	var half_height = minf(11, MAP_RECT.size.y * map_zoom / 64.0)
	for site in s.world:
		if not _map_matches(site) and site.id!=selected_site: continue
		var p = _map_point(Vector2(site.x + 0.5, site.y + 0.5))
		if not MAP_RECT.has_point(p): continue
		occupied.append(Rect2(p - Vector2(11,11),Vector2(22,22)))
		var marker = Rect2(p.x-11, p.y-half_height, 22, 2*half_height)
		_hit("site:"+site.id, marker.intersection(MAP_RECT), site.id)
		visible_sites.append(site)
	for site in visible_sites:
		var p = _map_point(Vector2(site.x + 0.5, site.y + 0.5))
		var col = RED if site.kind == "npc" else GREEN if site.reserve > 0 else MUTED
		var hovered = hover_site==site.id
		if site.id == selected_site or hovered:
			draw_arc(p, 13, 0, TAU, 32, Color.WHITE if hovered else GOLD, 2, true)
		if site.kind == "npc":
			draw_circle(p, 10, Color(0.18, 0.08, 0.05, 0.9))
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -6), p + Vector2(6, 0), p + Vector2(0, 6), p + Vector2(-6, 0)]), col)
		else:
			draw_circle(p, 11, Color(0.03, 0.08, 0.065, 0.87))
			_icon(RES.find(site.resource), Rect2(p - Vector2(11, 11), Vector2(22, 22)))
		var level = str(int(site.level))
		var badge = _map_badge(p,level,level_px,occupied)
		if badge.has_area():
			var highlighted = site.id==selected_site or hovered
			draw_rect(badge,Color("f1ce86") if highlighted else Color("091916f5"))
			draw_string(latin,badge.position+Vector2(0,badge.size.y/2+level_px*0.35),level,HORIZONTAL_ALIGNMENT_CENTER,badge.size.x,level_px,PANEL if highlighted else Color.WHITE)
			# A badge can extend beyond the marker's grid row at 1x. Keep both
			# hot areas exact instead of spanning the empty corners between them.
			_hit("siteLevel:"+site.id, badge, site.id)
		if s.intel.has(site.id): draw_circle(p+Vector2(-7,-7),3,GOLD)
		if map_zoom>=3 and MAP_RECT.grow(-38).has_point(p): _text(site.name,p+Vector2(-25,26),14,TEXT)
	for i in range(mini(3,s.presets.size())):
		_button("worldPreset",s.presets[i].name,Rect2(62+i*200,797,186,31),i)
	_button("nav:army","调整下一队编队",Rect2(679,797,311,31),"army")
	var site = _site()
	if show_clear:
		_button("mapClear","已选目标在筛选外 · 显示全部",Rect2(663,208,331,32),null,true)
	_panel(Rect2(1040, 202, 520, 367), Color("131e1e"), LINE)
	_icon(RES.find(site.resource), Rect2(1056, 217, 83, 83))
	_text(site.name, Vector2(1149, 250), 27, TEXT, true)
	_small("LV.%d  /  [%02d, %02d]" % [site.level, site.x, site.y], Vector2(1151, 280), 17, GOLD)
	var mq = info.marchQuotes[site.id]
	_fit_text("下一队 · 去程 " + _time(mq.outboundMs) + " / 返程 " + _time(mq.returnMs) if mq.load>0 else "下一队尚无可出征兵力",Vector2(1063,316),473,17,GOLD)
	_fit_text(("采集 " + _time(mq.gatherMs) if site.kind=="mine" else "突袭据点") + " · 全程约 " + _time(mq.totalMs) if mq.load>0 else "请调整编队，或等待现有远征队归来",Vector2(1063,343),473,16,TEXT)
	var intel = s.intel.get(site.id)
	var guards = 0
	if intel != null:
		for st in intel.guards:
			if st != null:
				guards += int(st.count)
	_text("%s · 守军 %d 辆 · %s 前" % ["情报过期" if s.now-intel.at>=info.worldInterval else "已侦察",guards, _time(s.now - intel.at)] if intel != null else "守军未知 · 建议先侦察", Vector2(1063, 374), 16, TEXT)
	_fit_text(("总运力 %s · 计划 %s · %s/时" % [_amount(mq.load),_amount(mq.amount),_amount(mq.gatherRate)] if mq.load>0 else "矿点采速 %s/时 · 配置部队后计算收益"%_amount(mq.gatherRate)) if site.kind=="mine" else "突袭无采集等待，到达后战斗并返航",Vector2(1063,403),473,19,GOLD)
	if site.kind == "mine":
		var supply="作业中暂停补给" if s.marches.any(func(m):return m.targetId==site.id) else "补给 "+_time(site.lastGrowth+info.worldInterval-s.now)
		_fit_text("矿储 %s/%s · %s" % [_amount(site.reserve), _amount(info.mineCaps[site.id]), supply], Vector2(1063, 430),473,16,MUTED)
	elif intel != null:
		_fit_text("情报物资 " + _cost_text(intel.wallet), Vector2(1063,430),473,14,MUTED)
	var caption="当前远征队的实际进度见下方" if mq.load<=0 else "保护线以上可掠夺 · 详见侦察档案"
	var tone=GOLD
	if site.kind=="mine" and mq.load>0:
		var estimate=_gather_estimate(site)
		caption="预计入库 %s · "%_amount(estimate.store)
		if estimate.excess>0:
			tone=RED
			caption+="预计溢出丢弃 %s"%_amount(estimate.excess)
		else:
			tone=GREEN
			caption+="预计空余仓容 %s"%_amount(estimate.space-estimate.store)
		if mq.localRate>0: caption+=" · 毛收益 <0.1×自产" if 0<mq.tripMultiple and mq.tripMultiple<0.1 else " · 毛收益 %.1f×自产"%mq.tripMultiple
	_fit_text(caption,Vector2(1063,559),473,15,tone)
	_button("scout", ("重新侦察" if intel!=null else "侦察")+" · %s 水晶"%_amount(mq.scoutCost), Rect2(1062, 445, 259, 37), null, false, s.wallet.crystal>=mq.scoutCost and not _command_pending())
	_button("scoutDetails","守军 / 加成属性",Rect2(1334,445,200,37))
	_button("gather" if site.kind == "mine" else "raid", "出征采集" if site.kind == "mine" else "突袭据点", Rect2(1062, 491, 473, 43), null, true, s.marches.size() < info.vip.marches and mq.load > 0 and not _command_pending())
	march_page = mini(march_page, maxi(0, ceili(s.marches.size() / 2.0) - 1))
	for i in range(2):
		var y = 589 + i * 104
		var index = march_page * 2 + i
		_panel(Rect2(1040, y, 520, 96), Color("172322"), LINE)
		if index >= s.marches.size():
			_text("远征队 · 待命", Vector2(1060, y + 48), 18, MUTED)
			continue
		var m = s.marches[index]
		var phase = {"outbound": "前往目标", "gathering": "采集中", "returning": "返回基地"}[m.phase]
		var cargo = 0
		for r in RES:
			cargo += int(m.cargo[r])
		var status = info.dispatch.expeditions.rows.filter(func(v): return v.id == m.id)[0]
		var phase_ms = status.phaseMs
		var home_ms = status.returnMs
		var target={}
		for v in s.world:
			if v.id==m.targetId: target=v
		if m.get("returnAtCapacity",false): phase += " · 按仓容返航"
		_fit_text("%s [%d,%d] · %s"%[target.get("name","远征"),target.get("x",0),target.get("y",0),phase],Vector2(1060,y+26),383,17,GOLD)
		_fit_text("载货 %s/%s · 预计回城 %s" % [_amount(cargo), _amount(m.capacity), _time(home_ms)], Vector2(1060, y + 54),383,15,MUTED)
		_text("本段 "+_time(phase_ms)+" · 采速 %s/时"%_amount(m.gatherRate),Vector2(1060,y+80),15,MUTED)
		_button("recall:" + m.id, "召回", Rect2(1454, y + 22, 84, 39), m.id, false, m.phase != "returning")
	_button("marchNext", "远征列表 %d/%d · 下一页" % [march_page + 1, maxi(1, ceili(s.marches.size() / 2.0))], Rect2(1220, 797, 340, 30), null, false, s.marches.size() > 2)

func _draw_commander():
	_title("指挥官档案", "OFFICER DOSSIER  /  HONOR & DUTY")
	_panel(Rect2(40, 205, 460, 560), Color("172220"), LINE)
	_image("emblem", Rect2(154, 220, 232, 190))
	_text(s.nickname, Vector2(76, 439), 34, TEXT, true)
	_text("经验等级 %d / 120"%info.level, Vector2(78,479),21,GOLD)
	_text("作战经验  %d" % int(s.commander.xp), Vector2(78, 524), 18, MUTED)
	_button("nav:prestige","%s · 声望 Lv.%d → 军衔表"%[info.rank,info.prestige.level],Rect2(75,537,389,32),"prestige",true)
	_button("nav:attributes","战力 %s / 属性一览"%_amount(info.power.ceiling),Rect2(75,574,389,29),"attributes")
	var daily_ready = int(floor((s.now + 28800000) / 86400000.0)) > s.lastDaily
	_button("daily", ("补给 · 统率书 ×%d%s"%[int(info.dailySupply.books)," · 技能点 +1" if info.dailySupply.skillPoints else ""]) if daily_ready else "今日补给已领取", Rect2(75, 610, 389, 47), null, true, daily_ready and not _command_pending())
	_button("rename", "编辑指挥官名称", Rect2(75, 679, 389, 43))
	_panel(Rect2(530, 205, 1030, 146), Color("172220"), LINE)
	_text("统率能力", Vector2(553, 242), 23, TEXT, true)
	_text("等级 %d   每格 %d 辆   统率书 %d" % [s.commander.leadership, info.leadership, s.commander.books], Vector2(553, 279), 18, MUTED)
	_button("nav:commandTraining", "统率 / 技能 / 购买统率书 →", Rect2(552, 299, 448, 36), "commandTraining", true)
	_text("战术指挥 · Lv.%d · 持续成长"%s.commander.attackSkill, Vector2(1070, 242), 23, TEXT, true)
	_text("攻击 +%d%% → +%d%% · %d点" % [s.commander.attackSkill*2,(s.commander.attackSkill+1)*2,s.commander.skillPoints], Vector2(1070, 279), 18, MUTED)
	_button("skill", "提升战术指挥 · 1 技能点", Rect2(1070, 299, 465, 36), null, true, s.commander.skillPoints > 0 and not _command_pending())
	_text("战地任务", Vector2(533, 395), 25, TEXT, true)
	_button("questNext", "切换任务页  %d / 2" % (quest_page + 1), Rect2(1345, 365, 214, 39))
	for i in range(5):
		var q = catalog.quests[quest_page * 5 + i]
		var done = q.id in s.claimed
		var count = int(s.counters.get(q.counter, 0))
		var p = Vector2(530, 422 + i * 73)
		_panel(Rect2(p, Vector2(1030, 64)), Color("152020"), LINE)
		_text(q.name, p + Vector2(17, 28), 18, TEXT, true)
		_text(q.description, p + Vector2(17, 52), 14, MUTED)
		_cost(q.reward, p + Vector2(410, 36),1,false)
		_button("claim:" + q.id, "已领取" if done else "领取" if count >= q.target else "%d / %d" % [count, q.target], Rect2(p.x + 886, p.y + 14, 125, 36), q.id, not done and count >= q.target, not done and count >= q.target and not _command_pending())

func _draw_reports():
	_title("战地档案", "AFTER ACTION REPORTS  /  TACTICAL REPLAY")
	_fit_text("最近 400 条 · 新记录点击刷新", Vector2(982, 146), 350, 16, MUTED)
	if not navigation_history.is_empty() and navigation_history.back().screen in ["world","queues","restReport"]: _return_button()
	_button("reportType",_archive_type_label(report_type),Rect2(40,197,220,36))
	_button("reportResult",{"all":"全部结果","win":"成功 / 胜利","loss":"失败 / 失利"}[report_result],Rect2(278,197,220,36))
	_button("onlyReceipts","仅看归队",Rect2(516,197,160,36),null,report_type=="receipts")
	_button("clearReportFilter","重置筛选",Rect2(694,197,160,36))
	var known={}
	for r in report_rows: known[r.id]=true
	var current_by_id={}
	var unseen=0
	for r in info.archive:
		current_by_id[r.id]=r
		if not known.has(r.id): unseen+=1
	_button("reportRefresh","刷新 · %d 条新战报"%unseen if unseen>0 else "刷新列表",Rect2(1240,197,320,36),null,unseen>0)
	var rows=_filtered_reports(current_by_id)
	report_page=mini(report_page,maxi(0,ceili(rows.size()/5.0)-1))
	_fit_text("符合条件 %d / %d 条"%[rows.size(),report_rows.size()],Vector2(880,222),340,16,GOLD)
	if rows.is_empty():
		_image("tank", Rect2(500, 280, 580, 310), Color(0.5, 0.58, 0.48))
		_text("没有符合筛选的战报。", Vector2(570, 653), 23, MUTED)
	for i in range(5):
		var index = report_page * 5 + i
		if index >= rows.size():
			break
		var r = rows[index]
		var p = Vector2(40, 249 + i * 104)
		_panel(Rect2(p, Vector2(1520, 95)), Color("162221"), LINE)
		_text(("归队" if r.receipt else "胜利") if r.winner == 0 else "失败", p + Vector2(18, 48), 23, GREEN if r.winner == 0 else RED, true)
		draw_rect(Rect2(p,Vector2(4,95)),GREEN if r.winner==0 else RED)
		_fit_text(r.title,p+Vector2(103,30),310,20,TEXT)
		_text(Time.get_datetime_string_from_unix_time(int(r.at/1000)+28800,true).substr(0,16),p+Vector2(103,57),15,MUTED)
		_text(_archive_type_label(r.category)+( " · 已结算" if r.receipt else " · %d 回合"%r.rounds),p+Vector2(103,81),15,GOLD)
		var loss=0
		var repair=0
		for v in r.casualties:
			loss+=v.lost
			repair+=v.repairable
		_fit_text("推演损失 %d"%loss if r.mode=="training" else "损失 %d · 可修 %d"%[loss,repair],p+Vector2(435,31),206,16,GOLD)
		var reward_items = []
		for key in r.get("coreRewards", {}):
			if r.coreRewards[key] > 0: reward_items.append({"id":key,"count":r.coreRewards[key]})
		var shown_rewards = r.rewards # Attack loot is the original record; returns carry the credited receipt.
		for key in RES:
			if shown_rewards.get(key, 0) > 0: reward_items.append({"id":key,"count":shown_rewards[key]})
		for key in ["xp","books","prestige","skillPoints"]:
			if r.get("growth",{}).get(key,0)>0: reward_items.append({"id":"growth:"+key,"count":r.growth[key]})
		for j in range(mini(8, reward_items.size())):
			var at=p+Vector2(650+(j%4)*116,5+int(j/4.0)*40)
			_reward_icon(reward_items[j].id, Rect2(at, Vector2(32,32)))
			_fit_text(_amount(reward_items[j].count), at+Vector2(35,24),80,16,GOLD)
		if reward_items.is_empty(): _text("本次入库 0" if r.receipt else "无物资奖励",p+Vector2(660,46),16,MUTED)
		if r.mode == "world" and not r.receipt: _fit_text("采集入库另见归队记录" if r.category=="mine" else "装运物资 · 归队另记", p + Vector2(435,68),203,14,MUTED)
		if r.receipt:
			_fit_text("生还 %d · 丢弃 %s"%[r.survivors,_amount(_wallet_total(r.discarded))],p+Vector2(435,68),203,14,GOLD if _wallet_total(r.discarded)>0 else MUTED)
		if r.receipt:
			_button("returnReceipt:"+r.id,"归队收据 / 实际入库",Rect2(p.x+1139,p.y+10,355,33),r.id,true)
			_button("reportSummary:"+r.battleId,"查看关联战斗",Rect2(p.x+1139,p.y+51,355,33),r.battleId,false,current_by_id.has(r.battleId))
		else:
			_button("reportSummary:" + r.id, "结算 / 全部 %d 项奖励"%reward_items.size(), Rect2(p.x + 1139, p.y + 10, 355, 33), r.id)
			_button("report:" + r.id, "播放原始战斗", Rect2(p.x + 1139, p.y + 51, 355, 33), r.id, true)
	_button("reportsPrev", "上一页", Rect2(1170, 786, 122, 35),null,false,report_page>0)
	_text("%d / %d" % [report_page + 1, maxi(1, ceili(rows.size()/5.0))], Vector2(1318, 811), 19, GOLD)
	_button("reportsNext", "下一页", Rect2(1415, 786, 144, 35),null,false,(report_page+1)*5<rows.size())

func _draw_settings():
	_title("存档管理与设置", "LOCAL SAVES  /  WINDOWS EDITION")
	_panel(Rect2(40, 205, 740, 578), Color("152020"), LINE)
	_text("本地存档", Vector2(66, 246), 27, TEXT, true)
	_text("当前档案：" + s.nickname, Vector2(66, 289), 20, GOLD)
	var saved_at = Time.get_datetime_string_from_unix_time(int(info.get("savedAt", 0) / 1000) + 28800, true)
	_text("已开启自动保存 · 最近落盘 " + saved_at, Vector2(66, 328), 15, MUTED)
	_button("save", "立即保存  F5", Rect2(65, 350, 209, 44), null, true, not _command_pending())
	_button("copy", "另存为副本", Rect2(295, 350, 209, 44), null, false, not _command_pending())
	_button("rename", "重命名当前档", Rect2(525, 350, 225, 44), null, false, not _command_pending())
	_button("settingsAdvanced","返回常用设置" if settings_advanced else "高级 · 导入导出与诊断",Rect2(65,411,685,44),null,settings_advanced)
	if settings_advanced:
		_button("export","导出存档 JSON",Rect2(65,471,209,44))
		_button("import","导入为新档",Rect2(295,471,209,44))
		_button("restore","恢复备份",Rect2(525,471,225,44),null,false,info.get("hasBackup",false))
		_button("savefolder","打开存档目录",Rect2(65,531,329,44))
		_button("nav:vip","VIP / 本机 root 管理",Rect2(414,531,336,44),"vip")
		_text("导入和复制创建独立存档，不覆盖原档。",Vector2(66,618),19,GOLD)
		_text("休整 / VIP / 金币加速规则见操作说明。",Vector2(66,655),18,MUTED)
		_text("仅本机模拟；没有真实充值。",Vector2(66,691),18,MUTED)
	else:
		_button("new","建立新基地",Rect2(65,471,329,44))
		_button("fullscreen","全屏 / 窗口  F11",Rect2(414,471,336,44))
		_button("sound","音效关闭" if muted else "音效开启",Rect2(65,531,209,44))
		_button("volumeDown","−",Rect2(296,531,52,44))
		_text("音量 %d%%"%roundi(audio_volume*100),Vector2(367,560),21,GOLD)
		_button("volumeUp","+",Rect2(526,531,52,44))
		_button("textScale","字号 %d%%"%roundi(ui_scale*100),Rect2(598,531,152,44))
		_button("controls","操作说明与快捷键",Rect2(65,598,329,44))
		_button("nav:library","战地图书馆  F1",Rect2(414,598,336,44),"library")
		_text("窗口自动缩放；可切换标准 / 大字号。",Vector2(66,684),18,MUTED)
		_text("切换存档时会结算该基地的离线进度。",Vector2(66,723),18,GOLD)

	_panel(Rect2(811, 205, 749, 578), Color("111b1c"), LINE)
	_text("选择存档  ·  %d 个" % saves.size(), Vector2(837, 246), 26, TEXT, true)
	for i in range(7):
		if save_page * 7 + i >= saves.size():
			break
		var item = saves[save_page * 7 + i]
		var y = 274 + i * 68
		_panel(Rect2(835, y, 702, 57), Color("192522"), LINE)
		_text(item.nickname, Vector2(854, y + 24), 18, TEXT, true)
		_small("#" + item.id.substr(0, 8), Vector2(1185, y + 23), 13, GOLD)
		var timestamp = Time.get_datetime_string_from_unix_time(int(item.get("savedAt", item.at) / 1000) + 28800, true)
		_small(timestamp + "  ·  指挥部 %d 级  ·  关卡 %d/%d" % [item.get("hq", 1), item.get("cleared", 0),catalog.stages.size()], Vector2(854, y + 46), 12, MUTED)
		if item.get("recoverable", false):
			_small("可恢复", Vector2(1295, y + 24), 13, GOLD)
		_button("load:" + item.id, "当前" if item.id == s.id else "载入", Rect2(1391, y + 9, 125, 38), item.id, item.id == s.id, item.id != s.id and not _command_pending())
	if saves.size() > 7:
		_button("savesPrev", "上一页", Rect2(1190, 749, 140, 29))
		_button("savesNext", "下一页", Rect2(1350, 749, 187, 29))

func open_report(value, summary = {}):
	queue_redraw()
	_stop_battle_audio()
	battle_audio_events.clear()
	report = value
	battle_environment = _resolve_battle_environment()
	if not summary.is_empty():
		report.summary = summary
	settlement_visible = true
	settlement_reward_page = 0
	battle_armies = report.initial.duplicate(true)
	battle_index = 0
	battle_time = 0
	battle_clock = 0
	battle_deaths = {}
	battle_aims = {}
	battle_volley = []
	battle_shots = []
	battle_pending_impacts = []
	battle_impact_played = false
	battle_visual_end = 0.0
	battle_last_destruction_sound = -10.0
	battle_craters = []
	battle_interval = 1.05
	pending_hit = false
	battle_paused = false
	last_hit = {}
	toast_until = 0
	screen = "battle"
	_prepare_ground()

func _battle_step(delta):
	# Keep action boundaries even when one rendered frame spans several actions at x4.
	var remaining = delta * battle_speed
	while remaining > 0.000001:
		if _battle_done():
			battle_clock = _battle_end_time()
			break
		var step = minf(remaining, 0.025)
		remaining -= step
		battle_clock += step
		battle_time += step
		if pending_hit:
			_apply_hit()
		if battle_time >= battle_interval and battle_index < report.events.size():
			battle_time -= battle_interval
			_play_hit()
			battle_interval = _next_fire_interval()
	if _battle_done():
		battle_clock = _battle_end_time()
	if not ground_layers.is_empty(): _scroll_ground()
	if is_inside_tree(): queue_redraw()

func _play_hit():
	last_hit = report.events[battle_index]
	hit_time = battle_clock - battle_time
	pending_hit = true
	battle_volley = []
	# Rocket clips contain an entire salvo, so schedule all six recorded events
	# together with short offsets. Other guns keep their independent 0.52s shots.
	while battle_index < report.events.size():
		var e = report.events[battle_index]
		if not _same_battle_action(e, last_hit):
			break
		if not battle_volley.is_empty() and _volley_class() != "rocket":
			break
		battle_volley.append(e)
		battle_index += 1
	battle_aims["%d:%d" % [last_hit.side, last_hit.from]] = _battle_position(1 - int(last_hit.side), int(last_hit.to)) - Vector2(0, 20)
	_battle_sound(_volley_class(), "fire")
	battle_shots = battle_shots.filter(func(shot): return battle_clock - shot.at < 1.03)
	battle_pending_impacts = []
	battle_impact_played = false
	# Old snapshots with a single simultaneous shot retain their original grouping.
	var staggered = _volley_class()=="rocket" and battle_volley.any(func(e): return e.get("shot",1)>1)
	for i in range(battle_volley.size()):
		var at = hit_time + (ROCKET_LAUNCH_OFFSETS[mini(i,5)] if staggered else 0.0)
		battle_pending_impacts.append({"event":battle_volley[i],"at":at+0.32})
		if staggered: battle_shots.append({"events":[battle_volley[i].duplicate(true)],"at":at})
		battle_visual_end = at + 0.96
	if not staggered: battle_shots.append({"events": battle_volley.duplicate(true), "at": hit_time})

func _same_battle_action(a, b):
	if a.has("action") and b.has("action"):
		return a.action == b.action
	return a.round == b.round and a.side == b.side and a.from == b.from

func _next_same_action():
	return battle_index < report.events.size() and _same_battle_action(report.events[battle_index], last_hit)

func _next_fire_interval():
	if _next_same_action(): return 0.52
	if battle_index >= report.events.size() or report.events[battle_index].side == last_hit.side: return 1.05
	# Increase only the post-impact handoff pause; preserve all six rocket offsets.
	var impact_delay = 0.32
	for impact in battle_pending_impacts: impact_delay = maxf(impact_delay,impact.at-hit_time)
	return impact_delay + maxf(0,1.05-impact_delay)*1.5

func _hit_number_style(e):
	if e.miss: return {"label":"闪避","size":22,"color":Color("b6d6ce")}
	if e.damage==0: return {"label":"未破防","size":24,"color":Color("ced9e6")}
	if e.critical: return {"label":"暴击 −"+_amount(e.damage),"size":32,"color":Color("ff9261")}
	return {"label":"−"+_amount(e.damage),"size":26,"color":Color("f0efdd")}

func _apply_hit():
	while not battle_pending_impacts.is_empty() and battle_pending_impacts[0].at<=battle_clock+0.000001:
		var impact=battle_pending_impacts.pop_front()
		var e=impact.event
		# rocket_impact.wav is the original cluster-explosion clip, not a single hit.
		if not e.miss and not battle_impact_played:
			_battle_sound(_volley_class(), "impact")
			battle_impact_played=true
		if e.get("ground", false):
			battle_craters.append({"at": impact.at, "side": 1-int(e.side), "slot": int(e.to), "position": _battle_position(1-int(e.side), int(e.to)), "seed": int(e.get("action",0))*7+int(e.to)})
			continue
		for st in battle_armies[1 - int(e.side)]:
			if st.slot == e.to:
				if st.totalHp > 0 and e.hp <= 0:
					if battle_clock-battle_last_destruction_sound>=0.12:
						_battle_sound("vehicle", "destroyed")
						battle_last_destruction_sound=battle_clock
					var side = 1 - int(e.side)
					var at = impact.at
					battle_deaths["%d:%d" % [side, int(e.to)]] = {"at": at, "side": side, "slot": int(e.to), "unitId": st.unitId, "position": _alive_position(side, int(e.to), at)}
				st.totalHp = e.hp
				st.count = e.remaining
	pending_hit = not battle_pending_impacts.is_empty()


# The ground UVs and stationary world objects share one displacement function.
# Texture motion = negative UV motion times the texture's projected size.
func _ground_displacement(side: int, elapsed: float) -> Vector2:
	return Vector2(-760 * 0.7, 507 * 0.39) * 0.06 * elapsed * (1 if side == 0 else -1)

func _crater_position(crater) -> Vector2:
	return crater.position + _ground_displacement(crater.side, maxf(0, battle_clock-crater.at))

func _draw_battle_craters():
	# Painted immediately after terrain and before wrecks/vehicles/labels.
	for crater in battle_craters:
		var p = _crater_position(crater)
		if not Rect2(35,160,1530,620).has_point(p): continue
		var radius = 23.0 + int(crater.seed)%5
		draw_set_transform(p,0,Vector2(1,0.48))
		var rim = PackedVector2Array()
		for i in range(20):
			rim.append(Vector2.from_angle(i*TAU/20.0)*(radius+3+sin(i*2.71+crater.seed)*3))
		draw_colored_polygon(rim,Color(0.26,0.22,0.15,0.92))
		draw_circle(Vector2.ZERO,radius,Color(0.09,0.085,0.065,0.84))
		draw_arc(Vector2(0,2),radius*0.84,0.15,PI-0.15,24,Color(0.39,0.32,0.21,0.8),3,true)
		draw_circle(Vector2(2,-2),radius*0.55,Color(0.05,0.055,0.045,0.6))
		for i in range(7):
			var chip=Vector2.from_angle(i*2.39+crater.seed)*(radius+6+i%3*4)
			draw_circle(chip,1.5+i%2,Color(0.35,0.29,0.19,0.85))
		draw_set_transform(Vector2.ZERO)

func _alive_position(side: int, slot: int, at: float) -> Vector2:
	var heading = -_ground_displacement(side, 1.0).normalized()
	return _battle_position(side, slot) + heading * (sin(at * 3.4 + slot * 1.7) * 2.2 + sin(at * 17 + slot * 2) * 0.65)

func _unit_position(side: int, slot: int) -> Vector2:
	var death = battle_deaths.get("%d:%d" % [side, slot], {})
	if not death.is_empty():
		return death.position + _ground_displacement(side, maxf(0, battle_clock - death.at))
	return _alive_position(side, slot, battle_clock)

func _battle_end_time() -> float:
	var end = battle_visual_end if not last_hit.is_empty() else 0.0
	for death in battle_deaths.values():
		end = maxf(end, death.at + 1.65)
	return end

func _seek_battle_end():
	var speed = battle_speed
	open_report(report)
	suppress_battle_audio = true
	battle_speed = 1
	# Reconstruct deaths from historical events as normal playback does. Never recalculate combat.
	_battle_step(10000)
	suppress_battle_audio = false
	battle_speed = speed
	battle_volley = []
	battle_shots = []
	battle_aims = {}
	_stop_battle_audio()

func _volley_class() -> String:
	for st in report.initial[int(last_hit.side)]:
		if st.slot == last_hit.from:
			return catalog.units[st.unitId].classId
	return "tank"

func _battle_sound(cls: String, phase: String):
	if suppress_battle_audio or muted:
		return
	var key = cls + "_" + phase
	if not battle_audio.has(key):
		return
	if test_mode:
		battle_audio_events.append({"key": key, "at": battle_clock})
	var pool_start = 0 if phase=="fire" else 4 if phase=="impact" else 12
	var pool_end = 4 if phase=="fire" else 12 if phase=="impact" else 16
	var voice: AudioStreamPlayer = battle_voices[pool_start]
	for candidate in battle_voices.slice(pool_start,pool_end):
		if not candidate.playing:
			voice = candidate
			break
	voice.stream = battle_audio[key]
	voice.volume_db = -8.0 if phase == "fire" else -5.0 if cls=="rocket" else -10.0 if phase=="destroyed" else -11.0
	voice.pitch_scale = 1.0 + (battle_speed - 1.0) * 0.045
	voice.play()
	voice.stream_paused = battle_paused

func _stop_battle_audio():
	for voice in battle_voices:
		voice.stop()

func _sync_battle_audio():
	var next = 0 if screen!="battle" or muted else 1 if battle_paused else 2
	if next == audio_state: return
	audio_state = next
	if screen != "battle" or muted:
		_stop_battle_audio()
	else:
		for voice in battle_voices:
			voice.stream_paused = battle_paused

func _battle_pose(unit_id, side, slot):
	var key = unit_id + ("_ne" if side == 0 else "_sw")
	var meta = battle_sprite_meta[key]
	var pivot = Vector2(meta.pivot[0], meta.pivot[1])
	var muzzle = Vector2(meta.muzzle[0], meta.muzzle[1])
	var p = _alive_position(side, slot, battle_clock) - Vector2(0, 20)
	var target = battle_aims.get("%d:%d" % [side, slot], p + Vector2(500, -275) * (1 if side == 0 else -1))
	# Keep the camera and body upright. Distant shot paths are compressed at the fold.
	var angle = 0.0
	var unit_tier = int(unit_id.right(1))
	var height_limit = (76.0 + unit_tier * 10) * (1.35 if unit_id.begins_with("spg") else 1.0)
	var scale_factor = minf(_battle_width(unit_tier) / meta.rect[2], height_limit / meta.rect[3])
	var offset = Vector2.ZERO
	if not last_hit.is_empty() and last_hit.side == side and last_hit.from == slot:
		var age = battle_clock - hit_time
		if age < 0.24:
			offset = -(muzzle - pivot).normalized() * sin(age / 0.24 * PI) * 5
	var launch = (muzzle - pivot).rotated(angle).normalized()
	return {"texture": key, "position": p + offset, "angle": angle, "scale": Vector2.ONE * scale_factor, "pivot": pivot, "launch": launch, "muzzle": p + offset + ((muzzle - pivot) * scale_factor).rotated(angle)}

func _shot_point(from: Vector2, target: Vector2, launch: Vector2, t: float, indirect: bool, descent_degrees: float = 60.0):
	if indirect:
		# The folded battlefield omits the distant airborne portion. Visible pieces
		# are two straight rays: out of the barrel and steeply down onto the target.
		var outbound = launch.normalized()
		var incoming = Vector2(signf(outbound.x) * cos(deg_to_rad(descent_degrees)), sin(deg_to_rad(descent_degrees)))
		var departure = 190.0
		var approach = 200.0
		var exit_point = from + outbound * departure
		var entry = target - incoming * approach
		if t <= 0.4:
			return from.lerp(exit_point, t / 0.4)
		if t >= 0.6:
			return entry.lerp(target, (t - 0.6) / 0.4)
		# C1-continuous transit, hidden with its entire trail (no visible elbow).
		return exit_point.bezier_interpolate(exit_point + outbound * departure / 6.0, entry - incoming * approach / 6.0, entry, (t - 0.4) / 0.2)
	# Direct-fire geometry is unchanged, including its original camera fold.
	var slope = 115.0 / 305.0
	var crossing = launch
	var rate = crossing.y - crossing.x * slope
	var entry = from + crossing * (-(from.y - _fold_y(from.x)) / rate)
	var exit_point = target - crossing * ((target.y - _fold_y(target.x)) / rate)
	if t < 0.44:
		var part = t / 0.44
		return from.lerp(entry, part)
	if t < 0.56:
		return entry.lerp(exit_point, (t - 0.44) / 0.12)
	return exit_point.lerp(target, (t - 0.56) / 0.44)

func _shot_trail(origin: Vector2, target: Vector2, launch: Vector2, age: float, indirect: bool, descent_degrees: float):
	var t = age / 0.32
	var exit_t = 0.4 if indirect else 0.44
	var entry_t = 0.6 if indirect else 0.56
	if t < 0 or t >= 1 or (t >= exit_t and t <= entry_t):
		return {}
	var tail_t = maxf(0, (age - 0.045) / 0.32)
	if t > entry_t:
		tail_t = maxf(tail_t, entry_t)
	var opacity = 1.0
	if indirect:
		# Fade at the omitted distant segment instead of snapping across the seam.
		opacity = clampf((exit_t - t) / 0.09 if t < exit_t else (t - entry_t) / 0.09, 0, 1)
	return {"head":_shot_point(origin,target,launch,t,indirect,descent_degrees), "tail":_shot_point(origin,target,launch,tail_t,indirect,descent_degrees), "opacity":opacity}

func _fold_y(x):
	return 184.0 + x * (115.0 / 305.0)

func _scroll_ground():
	var travel = -_ground_displacement(0,battle_clock) / Terrain.TILE
	for i in range(ground_layers.size()):
		ground_layers[i].material.set_shader_parameter("travel",travel if i%2==0 else -travel)

func _prepare_ground():
	if not is_inside_tree(): return
	if ground_layers.is_empty():
		ground_meshes = Terrain.new(self)
		for i in range(ground_meshes.meshes.size()):
			ground_layers.append(ground_meshes.layer(self,i))
	ground_texture = _asset(_battle_environment())
	if not ground_texture: ground_texture = _asset("battle_terrain")
	for layer in ground_layers: layer.queue_redraw()
	_scroll_ground()

func _battle_ground():
	if _battle_environment()=="battle_terrain" and _asset("battle_edges"):
		draw_texture_rect(textures.battle_edges, Rect2(0, 80, 1600, 760), false, Color(0.62, 0.68, 0.58))
	_draw_environment_border()

func _fold_edge(x, edge):
	return _fold_y(x) - 9 + edge * 6 + sin(x * 0.041) * 2.4 + sin(x * 0.019 + edge * 1.6) * 1.5

func _effect(cell, r: Rect2, color = Color.WHITE):
	if _asset("combat_fx"):
		var tex = textures.combat_fx
		var tile = tex.get_size() / 2
		draw_texture_rect_region(tex, r, Rect2(Vector2(cell % 2, int(cell / 2.0)) * tile, tile), color)

func _battle_position(side, slot):
	var column = (slot - 1) % 3
	var base = Vector2(400, 450) if side == 0 else Vector2(710, 330)
	var depth = Vector2(-170, 90) if side == 0 else Vector2(130, -120)
	return base + Vector2(300, 100) * column + (depth if slot > 3 else Vector2.ZERO)

func _battle_width(unit_tier):
	return [110.0, 130.0, 150.0, 171.0, 191.0, 211.0, 232.0][unit_tier - 1]

func _battle_done():
	for death in battle_deaths.values():
		if battle_clock - death.at < 1.65 - 0.000001:
			return false
	return battle_index >= report.get("events", []).size() and not pending_hit and (last_hit.is_empty() or battle_clock >= battle_visual_end - 0.000001)

func _draw_battle_vehicle(st, side):
	var p = _unit_position(side, int(st.slot))
	var alive = st.totalHp > 0
	if not alive and not _wreck_in_view(side,st.slot): return
	var tint = Color.WHITE if side == 0 else Color(1, 0.94, 0.90)
	var pose = _battle_pose(st.unitId, side, int(st.slot))
	if alive:
		draw_set_transform(p,0,Vector2(1,0.28))
		draw_circle(Vector2(0,18),_battle_width(int(st.unitId.right(1)))*0.39,Color(0.02,0.035,0.03,0.3))
		draw_set_transform(Vector2.ZERO)
		if not last_hit.is_empty() and last_hit.side==side and last_hit.from==st.slot:
			draw_arc(p,62,0,TAU,48,GOLD,2,true)
		if battle_volley.any(func(e): return 1-int(e.side)==side and e.to==st.slot):
			draw_arc(p,68,0,TAU,48,RED,2,true)
		if not _battle_done():
			var trail = Vector2(-55, 22) if side == 0 else Vector2(32, -27)
			_effect(2, Rect2(p + trail - Vector2(36, 22), Vector2(95, 53)), Color(0.86, 0.79, 0.61, 0.35))
		_draw_sprite_polygon(battle_sprite_meta[pose.texture], pose.position, pose.pivot, pose.scale.x, tint)
	else:
		_draw_wreck(st, side, p)
	_hit("battleUnit:%d:%d" % [side, st.slot], Rect2(p - Vector2(88, 64), Vector2(176, 118)))

func _draw_battle_label(st, side):
	if st.totalHp<=0: return
	var p=_unit_position(side,int(st.slot))
	var label="%d · ×%d"%[st.slot,st.count]
	var width=maxf(100,font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+20)
	var rect=Rect2(p+Vector2(-width*0.5,38),Vector2(width,39))
	for tries in range(8):
		if not battle_labels.any(func(v): return v.grow(6).intersects(rect)): break
		rect.position.x+=width+8
	rect.position.x=clampf(rect.position.x,15,1585-width)
	rect.position.y=clampf(rect.position.y,170,791)
	battle_labels.append(rect)
	_panel(rect,Color("142a23") if side==0 else Color("3d241f"),GREEN.darkened(0.3) if side==0 else RED.darkened(0.3))
	_text(label,rect.position+Vector2(8,20),17,TEXT,true)
	var original_hp=1.0
	for original in report.initial[side]:
		if original.slot==st.slot: original_hp=maxf(1,original.totalHp)
	_bar(Rect2(rect.position+Vector2(6,27),Vector2(width-12,5)),st.totalHp/original_hp,GREEN if side==0 else RED)
	_hit("battleUnit:%d:%d"%[side,st.slot],rect)

func _wreck_in_view(side,slot):
	var p=_unit_position(side,slot)
	return Rect2(125,195,1350,555).has_point(p)

func _destruction_frame(frame, r: Rect2, color = Color.WHITE):
	if _asset("destruction_fx"):
		var tex = textures.destruction_fx
		var cell = tex.get_size() / 4.0
		draw_texture_rect_region(tex, r, Rect2(Vector2(frame % 4, int(frame / 4.0)) * cell, cell), color)

func _draw_wreck(st, side, p: Vector2):
	var key = "wreck_" + catalog.units[st.unitId].classId + ("_ne" if side == 0 else "_sw")
	if not battle_sprite_meta.has(key):
		return
	var meta = battle_sprite_meta[key]
	var unit_tier = int(st.unitId.right(1))
	var fit = minf(_battle_width(unit_tier) / meta.rect[2], (78.0 + unit_tier * 10.0) / meta.rect[3])
	var sz = Vector2(meta.rect[2], meta.rect[3]) * fit
	var origin = p + Vector2(-sz.x * 0.5, -sz.y + 32)
	_draw_sprite_polygon(meta, origin, Vector2.ZERO, fit, Color("b7a393"))
	# Small animated embers stay with the burnt chassis after the main blast.
	for i in range(5):
		var age = fmod(battle_clock * 0.6 + i * 0.19 + st.slot * 0.13, 1.0)
		var ember = p + Vector2(sin(i * 2.31) * 19 + age * 7, -10 - age * 39)
		draw_circle(ember, 1.6 * (1 - age), Color(1, 0.42, 0.09, (1 - age) * 0.8))

func _draw_destructions():
	for death in battle_deaths.values():
		var age = battle_clock - death.at
		if age < 0 or age >= 1.65:
			continue
		if not _wreck_in_view(death.side,death.slot): continue
		var p = _unit_position(death.side, death.slot) - Vector2(0, 6)
		var tier_size = int(death.unitId.right(1))
		var size_px = 115.0 + tier_size * 9
		var frame = mini(15, int(age / 1.65 * 16))
		var opacity = minf(1, (1.65 - age) / 0.28)
		_destruction_frame(frame, Rect2(p - Vector2(size_px * 0.5, size_px * 0.82), Vector2.ONE * size_px), Color(1, 1, 1, opacity))
		if age < 0.7:
			draw_arc(p, 15 + age * 100, 0, TAU, 36, Color(1, 0.75, 0.35, (0.7 - age) * 0.65), 2, true)
		for i in range(13):
			var direction = Vector2.from_angle(i * 2.39 + death.slot)
			var piece = p + direction * age * (49 + i * 4) + Vector2(0, -sin(minf(age, 1.2) / 1.2 * PI) * (22 + i % 4 * 13))
			var angle = age * 5 + i
			var verts = PackedVector2Array()
			for v in [Vector2(-4, -2), Vector2(5, -2), Vector2(2, 3)]:
				verts.append(piece + v.rotated(angle))
			draw_colored_polygon(verts, Color(0.31, 0.28, 0.23, opacity))
		# The impact owns the single destruction label; the explosion stays purely visual.

func _draw_volley():
	if _battle_done():
		return
	for shot in battle_shots:
		_draw_shot(shot)

func _draw_shot(shot):
	var last_hit = shot.events[0]
	if last_hit.is_empty() or _battle_done():
		return
	var age = battle_clock - shot.at
	if age < 0 or age >= 1.03:
		return
	var source_unit = "tank_t1"
	for st in report.initial[int(last_hit.side)]:
		if st.slot == last_hit.from:
			source_unit = st.unitId
	var pose = _battle_pose(source_unit, int(last_hit.side), int(last_hit.from))
	var origin = pose.muzzle
	var indirect = source_unit.begins_with("rocket") or source_unit.begins_with("spg")
	var descent_degrees = 60.0 if source_unit.begins_with("spg") else 45.0
	if age < 0.22:
		draw_set_transform(origin, pose.launch.angle())
		_effect(0, Rect2(-2, -24, 68, 48), Color(1, 1, 1, 1 - age / 0.22))
		draw_set_transform(Vector2.ZERO)
	for e in shot.events:
		var target = _unit_position(1 - int(e.side), int(e.to)) - Vector2(0, 20)
		if e.get("ground", false):
			target = _battle_position(1-int(e.side),int(e.to)) + _ground_displacement(1-int(e.side),maxf(0,age-0.32))
		if age < 0.32:
			var trail = _shot_trail(origin,target,pose.launch,age,indirect,descent_degrees)
			if trail.is_empty(): continue
			var streak = Color("ffb331")
			var tip = Color("fff4b1")
			streak.a = trail.opacity
			tip.a = trail.opacity
			draw_line(trail.tail, trail.head, Color(0.99, 0.48, 0.10, 0.22 * trail.opacity), 12, true)
			draw_line(trail.tail, trail.head, streak, 3, true)
			draw_circle(trail.head, 3.5, tip)
		else:
			var burst = (age - 0.32) / 0.71
			if not e.miss:
				var extent = (75.0 if e.get("ground",false) else 130.0) + sin(minf(burst * 2, 1) * PI * 0.5) * 38
				_effect(1, Rect2(target - Vector2(extent * 0.5, extent * 0.62), Vector2.ONE * extent), Color(1, 1, 1, minf(1, (1 - burst) * 1.9)))
				for i in range(10):
					var direction = Vector2.from_angle(i * 2.39 + e.to)
					var point = target + direction * (15 + burst * 80)
					draw_line(point - direction * 8, point, Color(1, 0.72, 0.25, 1 - burst), 3, true)
			if e.get("ground",false):
				_text("空位着弹",target+Vector2(-28,-26-burst*15),14,Color(0.83,0.76,0.6,1-burst))
				continue
			var style = _hit_number_style(e)
			var label = style.label
			var label_size = style.size
			var w = bold.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size).x
			var text_pos = target + Vector2(-w * 0.5, -35 - burst * 35)
			text_pos.y = clampf(text_pos.y,125,780)
			text_pos.x = clampf(text_pos.x,22,1578-w)
			var alpha = minf(1, (1 - burst) * 3)
			draw_string_outline(bold, text_pos + Vector2(2, 3), label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, 6, Color(0.09, 0.06, 0.025, alpha))
			var ink = style.color
			ink.a = alpha
			draw_string(bold,text_pos,label,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size,ink)
			var feedback=""
			if e.remaining==0 and not e.miss: feedback+=" 击毁"
			elif not e.miss and e.damage>0 and report.ruleset in ["classic-combat-v0.10","classic-combat-v0.14","classic-combat-v0.20","classic-combat-v0.22","classic-combat-v0.24.3","classic-combat-v0.26","classic-combat-v0.31","classic-combat-v0.37","classic-combat-v0.39"]:
				var attacker=""
				var defender=""
				for st in report.initial[int(e.side)]:
					if st.slot==e.from: attacker=st.classId
				for st in report.initial[1-int(e.side)]:
					if st.slot==e.to: defender=st.classId
				for rule in catalog.rules.matchup:
					if rule.attackerClass==attacker and rule.defenderClass==defender and rule.multiplierBps>10000: feedback+=" 克制"
			if feedback!="": _text(feedback.strip_edges(),text_pos+Vector2(0,18),14,GOLD,true)

func _battle_actor_label():
	var event = last_hit if not last_hit.is_empty() else report.events[0] if not report.events.is_empty() else {}
	if event.is_empty(): return "战斗结束"
	for st in report.initial[int(event.side)]:
		if st.slot==event.from:
			return ("我方攻击 · " if event.side==0 else "敌方攻击 · ") + str(catalog.classNames[st.classId])
	return "战斗结束"

func _battle_round_label():
	# Historical snapshots keep their original limit; never use the final duration as the denominator.
	var limit = int(report.get("roundLimit",40))
	return "%d / %d" % [int(last_hit.get("round",1)),limit]

func _battle_header():
	# Metal plates reference the compact original VS bar, adapted for a wide PC screen.
	draw_rect(Rect2(0, 0, 1600, 89), Color("111b1a"))
	for side in range(2):
		var points = PackedVector2Array([Vector2(18, 12), Vector2(711, 12), Vector2(674, 70), Vector2(18, 70)]) if side == 0 else PackedVector2Array([Vector2(889, 12), Vector2(1582, 12), Vector2(1582, 70), Vector2(926, 70)])
		draw_colored_polygon(points, Color("324238") if side == 0 else Color("493b31"))
		points.append(points[0])
		draw_polyline(points, Color("9c9f8b"), 2, true)
		var x = 44 if side == 0 else 967
		_text(s.get("nickname", "我方指挥官") if side == 0 else "敌方守军", Vector2(x, 42), 23, TEXT, true)
		_small("我方装甲编队" if side == 0 else report.get("title", "敌方阵地"), Vector2(x, 62), 13, GREEN if side == 0 else RED)
		var x_stats = 440 if side == 0 else 1295
		if report.has("tactics"):
			var stats = report.tactics.teams[side]
			_fit_text("指挥官先手 %d · %s" % [stats.initiative, "先攻" if report.tactics.firstSide == side else "后攻"], Vector2(x_stats, 34), 270, 16, GOLD)
			_fit_text("连击值 %d · 触发 %.1f%%" % [stats.extraFire, report.tactics.chances[side] / 100.0], Vector2(x_stats, 57), 270, 16, TEXT)
		else:
			_small("历史战报 · 按原记录回放", Vector2(x_stats, 47), 13, Color("bdc1ad"))
	draw_string_outline(latin, Vector2(753, 53), "VS", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, 4, Color("060b0a"))
	_small("VS", Vector2(753, 53), 48, GOLD)
	var round_label = _battle_round_label()
	var round_width = latin.get_string_size(round_label,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x
	_small(round_label,Vector2(800-round_width*0.5,78),19,TEXT)
	draw_line(Vector2(0, 88), Vector2(1600, 88), GOLD.darkened(0.45), 2)

func _draw_battle():
	if _battle_done() and settlement_visible and report.has("summary"):
		_draw_settlement()
		return
	_battle_ground()
	_draw_battle_craters()
	# Painter ordering follows projected depth, so front vehicles cover rear scenery correctly.
	var units: Array = []
	for side in range(2):
		for st in battle_armies[side]:
			units.append({"stack": st, "side": side})
	units.sort_custom(func(a, b): return _unit_position(a.side, a.stack.slot).y < _unit_position(b.side, b.stack.slot).y)
	for item in units:
		if item.stack.totalHp<=0: _draw_battle_vehicle(item.stack,item.side)
	for item in units:
		if item.stack.totalHp>0: _draw_battle_vehicle(item.stack,item.side)
	_draw_volley()
	_draw_destructions()
	battle_labels.clear()
	for item in units: _draw_battle_label(item.stack,item.side)
	_battle_header()
	_panel(Rect2(22,96,520,47),Color("17241e"),LINE)
	_text(_battle_actor_label(),Vector2(39,126),18,GREEN if last_hit.get("side",report.events[0].side if not report.events.is_empty() else 0)==0 else RED)
	if hover.begins_with("battleUnit:"):
		for item in units:
			var st = item.stack
			if hover == "battleUnit:%d:%d" % [item.side, st.slot]:
				_panel(Rect2(25, 152, 315, 64), Color(0.05, 0.10, 0.08, 0.92), GOLD.darkened(0.3))
				_text(catalog.units[st.unitId].name + "  ×%d" % st.count, Vector2(40, 178), 19, TEXT, true)
				_small("%s · 阵位 %d · 生命 %d" % ["我方" if item.side == 0 else "敌方", st.slot, st.totalHp], Vector2(40, 201), 14, MUTED)
	var done = _battle_done()
	_panel(Rect2(0, 839, 1600, 61), Color(0.035, 0.065, 0.058, 0.98), Color("64705a"))
	if done:
		if info.repairSummary.damaged > 0:
			_button("nav:repair", "维修车间 · 待修 %d" % info.repairSummary.damaged, Rect2(1264, 787, 310, 39), "repair", true)
		_text(("演习胜利" if report.mode == "training" else "作战胜利") if report.winner == 0 else "行动受挫", Vector2(26, 879), 28, GOLD if report.winner == 0 else RED, true)
		if report.mode == "training":
			_text("演习不解锁关卡 · 无战损", Vector2(191, 877), 17, MUTED)
		else:
			_text("装运记录" if report.mode == "world" else "缴获", Vector2(192, 875), 15, GOLD)
			_cost(report.rewards, Vector2(242, 869),1,false)
			if not report.get("coreRewards", {}).is_empty():
					_text("含核心奖励 · 详见战报", Vector2(780, 877), 13, GOLD)
		_button("battleSettlement", "战后结算", Rect2(1010, 850, 150, 39))
		_button("battleReplay", "再次回放", Rect2(1172, 850, 150, 39))
		_button("nav:campaign", "返回世界" if report.mode == "world" else "返回战役", Rect2(1334, 850, 241, 39), "world" if report.mode == "world" else "campaign", true)
	else:
		_text("已暂停" if battle_paused else "交战中", Vector2(26, 876), 20, GOLD, true)
		var action_label = "装甲部队接敌 · 悬停战车查看详情"
		if not last_hit.is_empty():
			var verb = "六发齐射" if _volley_class() == "rocket" else "开火 %d/%d" % [last_hit.get("shot", 1), last_hit.get("shots", 1)]
			action_label = "%s %d 号 · %s%s" % ["我方" if last_hit.side == 0 else "敌方", last_hit.from, "二次开火 · " if last_hit.get("extra", false) else "", verb]
		_text(action_label, Vector2(131, 876), 16, TEXT)
		_bar(Rect2(521, 866, 362, 4), float(battle_index) / maxi(1, report.events.size()), GOLD)
		_button("battlePause", "继续" if battle_paused else "暂停", Rect2(927, 850, 130, 39))
		_button("battleSpeed", "×%d 速度" % int(battle_speed), Rect2(1069, 850, 130, 39))
		_button("battleStep", "下一攻击 N", Rect2(1211, 850, 110, 39))
		_button("battleSkip", "跳过战斗", Rect2(1334, 850, 241, 39))
		# A bright field-green inset distinguishes the original's skip action.
		draw_rect(Rect2(1337, 853, 235, 33), Color(0.25, 0.53, 0.18, 0.22))

func _unit_guide():
	var u = catalog.units[_unit_id()]
	var effective = info.unitStats[u.unitId]
	var lines: Array[String] = [u.name, catalog.classDescriptions[u.classId], "",
		"基础攻击 %d → 科技、技能与声望加成后 %d（实际伤害另受数量、克制、光环、命中与暴击影响）" % [u.attack, effective.attack],
		"基础生命 %d → 科技与声望加成后 %d；每辆载重 %d" % [u.hp, effective.hp, info.unitStats[u.unitId].load],
		"车辆基础防御 %d → 反应装甲加成后 %d；比例减伤 %.2f%%。先扣目标组总防御，再判暴击倍率等，未破防为0。"%[u.defense,effective.defense,_damage_reduction(effective)],
		"生产每辆：" + _cost_text(effective.produce.unitCost) + "，原时长 " + _time(effective.produce.duration),
		"维修每辆：" + _cost_text(info.unitStats[u.unitId].repair.unitCost) + "（含材料科技），耗时 " + _time(info.unitStats[u.unitId].repair.duration),
		"制造：本厂 %d 级；改装：改装厂与任一制造工厂均需 %d 级。" % [u.unlock.factoryLevel,u.unlock.factoryLevel], "VI / VII 阶还需对应副本核心；改装消耗低一阶待命战车。已有车辆仍可使用和维修。", "", "【攻击模式】"]
	for c in CLASSES:
		lines.append(catalog.classNames[c] + "：" + catalog.classDescriptions[c])
	lines.append("坦克：每列优先前排，前排空则打同列后排，整列空跳过，共1至3发，不打地面。歼击车：正对列的第一个存活目标。火炮：正对列存活目标各一发。整列为空时找最近邻列，同距先小列号。火箭：六阵位固定六发，空位留下随地面后移的弹坑。")
	lines.append("经典攻击范围依据官网原有攻击模式说明。火箭齐射按每个目标结算，不再附加 35% 群攻折扣。")
	lines.append("同类光环不重复叠加，相关兵种阵位全部阵亡后光环消失。基础属性、光环数值和空位选敌顺序为本作单机设定。")
	lines.append("\n【当前兵种对各类目标的伤害倍率】")
	for m in catalog.rules.matchup:
		if m.attackerClass == u.classId:
			lines.append("对 " + catalog.classNames[m.defenderClass] + "：%.2f 倍" % (m.multiplierBps / 10000.0))
	lines.append("\n【先手与二次开火】\n双方属性由各自指挥官统一提供，不与车型、兵阶、数量或阵位绑定。\n先手 = 100 + 机动推进等级×3 + 战场预判等级×3。\n二次开火 = 100 + 精密弹道等级×4 + 连击指挥等级×4。\n追加概率 = 10% + 双方二次开火值差×0.1%，限制在 0%–35%。\n每个大回合各阵位行动一次，少阵位一方等候；连击归属当前小回合，攻击力50%，独立判定命中/暴击，不连锁。\n以上为本作单机规则。")
	lines.append("\n【六格与战损】\n前排 1 / 2 / 3，后排 4 / 5 / 6，同列为 1—4、2—5、3—6。\n每格受统率上限约束，同型跨格共用库存；出征中的部队不可重复部署。\n正式战斗损失按同型号汇总，80% 向上取整进入待修，其余永久损失。\n演习不改变兵力、不发奖励；正式战役可重复挑战，首通奖励只发一次。")
	_details("兵种图鉴 / " + u.name, "\n".join(lines))

func _report_details():
	var lines: Array[String] = [report.title,
		"结算结果：" + ("胜利" if report.winner == 0 else "失利") + "；回放不会再次结算奖励。", ""]
	if report.get("endReason","")=="round-limit":
		lines.append("第 %d 个大回合结束后双方仍有部队，%s为先手方，超时判负。" % [report.roundLimit,"我方" if report.tactics.firstSide==0 else "敌方"])
	lines.append("【本次所得】" + (" · "+_cargo_label() if report.mode=="world" else ""))
	for reward in _settlement_rewards(): lines.append(reward.name+" +"+QuantityFormat.exact(reward.count))
	if _settlement_rewards().is_empty(): lines.append("演习不发奖励。" if report.mode=="training" else "本场无奖励。")
	if report.has("summary"):
		lines.append("我方生还 %d / 待修 %d / 永久损失 %d" % [report.summary.teams[0].survived, report.summary.repairable, report.summary.destroyed])
		for side in range(2):
			lines.append("\n【我方阵位伤害 / 承伤】" if side == 0 else "\n【敌方阵位伤害 / 承伤】")
			for row in report.summary.teams[side].rows: lines.append("阵位 %d：%s  伤害 %d / 承伤 %d" % [row.slot,row.name,row.damage,row.get("received",0)])
	if report.has("tactics"):
		for side in range(2):
			var stats = report.tactics.teams[side]
			lines.append("%s：先手 %d，二次开火 %d，本场追加概率 %.1f%%" % ["我方" if side == 0 else "敌方", stats.initiative, stats.extraFire, report.tactics.chances[side] / 100.0])
		lines.append("每个大回合存活阵位各行动一次，双方交替；少阵位一方等待。连击归属当前小回合。" if report.ruleset in ["classic-combat-v0.14","classic-combat-v0.20","classic-combat-v0.22","classic-combat-v0.24.3","classic-combat-v0.26","classic-combat-v0.31","classic-combat-v0.37","classic-combat-v0.39"] else "历史规则：每回合双方各行动一次，各自按存活阵位循环；先手同值时进攻方先行。")
		lines.append("二次开火最多追加一次完整攻击，不连锁；击毁目标不奖励额外行动。")
		lines.append("本记录连击攻击力50%，再独立判定命中、暴击和克制。" if report.ruleset in ["classic-combat-v0.26","classic-combat-v0.31","classic-combat-v0.37","classic-combat-v0.39"] else "旧版连击伤害保留原始记录，不按新规则重算。")
		if report.ruleset=="classic-combat-v0.39": lines.append("伤害顺序：攻击组总攻击（连击先减半）−目标组总防御，最低0；再乘暴击、克制、光环、比例减伤，最后取整。")
		for action in report.get("actions", []):
			if action.get("extraTriggered", false):
				lines.append("行动 %d：%s阵位 %d 触发二次开火。" % [action.id, "我方" if action.side == 0 else "敌方", action.from])
	if report.mode == "training":
		lines.append("本场为演习：生还与损失只表示推演结果，实际库存不变，不发奖励。\n")
	for side in range(2):
		lines.append("【我方出战】" if side == 0 else "【敌方出战】")
		for st in report.initial[side]:
			lines.append("阵位 %d  %s × %d  单车生命 %d  基础攻击 %d" % [st.slot, catalog.units[st.unitId].name, st.count, st.hp, st.attack])
			lines.append("战时快照：攻击加成 %.1f%% · 命中值 %.1f%% · 闪避 %.1f%% · 暴击率 %.1f%%\n暴击额外伤害 +%.1f%% · 装甲抗暴 %.1f%% · 车辆防御 %s · 比例减伤 %.2f%%（不含条件光环与敌方修正）"%[(st.get("attackBonus",10000)-10000)/100.0,95+st.accuracy/100.0,st.evasion/100.0,10+st.crit/100.0,(st.get("critMultiplierBps",15000)-10000)/100.0,st.armor/100.0,_amount(_flat_defense(st)),_damage_reduction(st)])
	lines.append("\n【我方结算】")
	for c in report.casualties:
		lines.append("%s：出战 %d / 生还 %d / 待修 %d / 永久损失 %d" % [catalog.units[c.unitId].name, c.sent, c.survived, c.repairable, c.destroyed])
	lines.append(("原始战时装运：" if report.mode == "world" else "物资奖励：") + _cost_text(report.rewards))
	if report.mode=="world": lines.append("后续远征："+_cargo_label()+" · "+_cost_text(report.get("transport",{}).get("cargo",{})))
	for core_id in report.get("coreRewards", {}):
		lines.append("核心缴获：" + catalog.coreNames[core_id] + " ×%d" % report.coreRewards[core_id])
	var growth = report.get("growth", {})
	if not growth.is_empty():
		lines.append("经验 +%d / 声望 +%d / 统率书 +%d / 技能点 +%d" % [growth.xp, growth.prestige, growth.books, growth.skillPoints])
	lines.append("\n【逐次伤害日志】")
	for e in report.events:
		if e.has("action"):
			lines.append("行动 %d · %s · 第 %d/%d 发" % [e.action, "二次开火" if e.extra else "常规开火", e.shot, e.shots])
		if e.has("exchange"): lines.append("大回合 %d / 小回合 %d"%[e.round,e.exchange])
		if e.get("ground",false):
			lines.append("阵位 %d → 空阵位 %d：地面着弹，无伤害，不计闪避或击毁。"%[e.from,e.to])
		else:
			lines.append("回合 %02d · %s阵位 %d → 阵位 %d：%s %d 伤害，目标剩余 %d 辆 / %d 生命" % [e.round, "我方" if e.side == 0 else "敌方", e.from, e.to, "未命中" if e.miss else "暴击" if e.critical else "命中", e.damage, e.remaining, e.hp])
	_details("详细战报", "\n".join(lines))

func _smoke_test():
	for i in range(160):
		await get_tree().create_timer(0.1).timeout
		if not s.is_empty() or fatal != "":
			break
	if s.is_empty():
		print("NATIVE_SMOKE_FAILED: boot: " + fatal)
		_request_quit(2)
		return
	var out = ProjectSettings.globalize_path("res://../artifacts/native")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-output="):
			out = arg.trim_prefix("--qa-output=")
	DirAccess.make_dir_recursive_absolute(out)
	if "--defense39-only" in OS.get_cmdline_user_args():
		var passed=await _defense39_qa(out)
		print("V39_DEFENSE_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 82)
		return
	if "--campaign38-only" in OS.get_cmdline_user_args():
		var passed=await _campaign38_qa(out)
		print("V38_CAMPAIGN_INTEL_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 81)
		return
	if "--combat37-only" in OS.get_cmdline_user_args():
		var passed=await _combat37_qa(out)
		print("V37_COMBAT_GROWTH_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 80)
		return
	if "--research36-only" in OS.get_cmdline_user_args():
		var passed=await _research36_qa(out)
		print("V36_BASE_RESEARCH_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 79)
		return
	if "--research35-only" in OS.get_cmdline_user_args():
		var passed=await _research35_qa(out)
		print("V35_RESEARCH_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 78)
		return
	if "--operations34-only" in OS.get_cmdline_user_args():
		var passed=await _operations34_qa(out)
		print("V34_OPERATIONS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 77)
		return
	if "--command33-only" in OS.get_cmdline_user_args():
		var passed=await _command33_qa(out)
		print("V33_COMMAND_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 76)
		return
	if "--base32-only" in OS.get_cmdline_user_args():
		var passed=await _base32_qa(out)
		print("V32_BASE_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 75)
		return
	if "--expeditions31-only" in OS.get_cmdline_user_args():
		var passed = await _expeditions31_qa(out)
		print("V31_EXPEDITIONS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 74)
		return
	if "--workshops30-only" in OS.get_cmdline_user_args():
		var passed = await _workshops30_qa(out)
		print("V30_WORKSHOPS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 73)
		return
	if "--library29-only" in OS.get_cmdline_user_args():
		var passed = await _library29_qa(out)
		print("V29_LIBRARY_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 72)
		return
	if "--districts28-only" in OS.get_cmdline_user_args():
		var passed = await _districts28_qa(out)
		print("V28_DISTRICTS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 71)
		return
	if "--presets271-only" in OS.get_cmdline_user_args():
		var passed = await _presets271_qa(out)
		print("V271_PRESETS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 70)
		return
	if "--materials27-only" in OS.get_cmdline_user_args():
		var passed = await _materials27_qa(out)
		print("V27_MATERIALS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 69)
		return
	if "--workstations26-only" in OS.get_cmdline_user_args():
		var passed = await _workstations26_qa(out)
		print("V26_WORKSTATIONS_QA: ",passed)
		if not passed or not "--qa-stay" in OS.get_cmdline_user_args(): _request_quit(0 if passed else 68)
		return
	if "--experience25-only" in OS.get_cmdline_user_args():
		var passed = await _experience25_qa(out)
		print("V25_EXPERIENCE_QA: ",passed)
		_request_quit(0 if passed else 67)
		return
	if "--round-hud-only" in OS.get_cmdline_user_args():
		var passed = await _round_hud_qa(out)
		if passed: passed = await _combat_qa(out,"v22")
		if passed: passed = await _rocket_live_qa(out)
		print("V243_ROUND_QA: ",passed)
		_request_quit(0 if passed else 66)
		return
	if "--indirect-fire-only" in OS.get_cmdline_user_args():
		var passed = await _combat_qa(out,"v22")
		if passed: passed = await _rocket_live_qa(out)
		if passed: passed = await _indirect_fire_qa(out)
		print("V242_INDIRECT_QA: ",passed)
		_request_quit(0 if passed else 65)
		return
	if "--rocket-salvo-only" in OS.get_cmdline_user_args():
		var passed = await _combat_qa(out,"v22")
		if passed: passed = await _rocket_live_qa(out)
		print("V241_ROCKET_QA: ",passed)
		_request_quit(0 if passed else 64)
		return
	if "--core-chapters-only" in OS.get_cmdline_user_args():
		var passed = await _core_chapters_qa(out)
		print("V24_NATIVE_QA: ", passed)
		_request_quit(0 if passed else 63)
		return
	if "--dispatch-only" in OS.get_cmdline_user_args():
		var passed = await _dispatch_qa(out)
		print("V23_NATIVE_QA: ", passed)
		_request_quit(0 if passed else 62)
		return
	if "--unlock-only" in OS.get_cmdline_user_args():
		var passed=await _v21_qa(out)
		print("V21_NATIVE_QA: ",passed)
		_request_quit(0 if passed else 60)
		return
	if "--tank-targets-only" in OS.get_cmdline_user_args():
		var passed=await _combat_qa(out,"v22")
		print("V22_NATIVE_QA: ",passed)
		_request_quit(0 if passed else 61)
		return
	if "--combat-only" in OS.get_cmdline_user_args():
		var passed=await _combat_qa(out)
		print("V20_NATIVE_QA: ",passed)
		_request_quit(0 if passed else 59)
		return
	if "--pacing-only" in OS.get_cmdline_user_args():
		var passed=await _v19_qa(out)
		print("V19_NATIVE_QA: ",passed)
		_request_quit(0 if passed else 58)
		return
	if "--economy-only" in OS.get_cmdline_user_args():
		var passed=await _v18_qa(out)
		_request_quit(0 if passed else 57)
		return
	if "--growth-only" in OS.get_cmdline_user_args():
		var passed=await _v17_qa(out)
		_request_quit(0 if passed else 56)
		return
	if "--library-only" in OS.get_cmdline_user_args():
		var passed=await _v16_qa(out)
		_request_quit(0 if passed else 55)
		return
	if "--v15-only" in OS.get_cmdline_user_args():
		var passed=await _v15_qa(out)
		print("V15_NATIVE_QA: ",passed)
		_request_quit(0 if passed else 54)
		return
	for tab in ["base", "factory", "army", "research", "campaign", "world", "commander", "reports", "settings", "vip", "queues"]:
		_navigate(tab)
		await get_tree().create_timer(0.25).timeout
		await get_tree().create_timer(0.07).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join(tab + ".png"))
	_action("nav:factory", "factory")
	quantity = 5
	_action("produce")
	await _settled()
	if not s.jobs.has("production"):
		print("NATIVE_SMOKE_FAILED: production")
		_request_quit(3)
		return
	_action("accelerate:production", "production")
	_confirm_action()
	await _settled()
	if s.available.tank_t1 != 25:
		print("NATIVE_SMOKE_FAILED: accelerate")
		_request_quit(4)
		return
	_action("formationAuto")
	await _settled()
	selected_stage = 2
	_action("training")
	_action("deploymentConfirm")
	await _settled()
	if report.is_empty() or screen != "battle":
		print("NATIVE_SMOKE_FAILED: battle")
		_request_quit(5)
		return
	measure_frames = true
	await get_tree().create_timer(3.0).timeout
	measure_frames = false
	frame_times.sort()
	var elapsed = 0.0
	for ms in frame_times:
		elapsed += ms
	open_report(report)
	await get_tree().create_timer(0.78).timeout
	battle_paused = true
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle.png"))
	_action("battleSkip")
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-result.png"))
	_action("battleDetails")
	await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	details_dialog.get_texture().get_image().save_png(out.path_join("report-details.png"))
	if not details_text.text.contains("逐次伤害日志") or not details_text.text.contains("结算结果"):
		print("NATIVE_SMOKE_FAILED: report details")
		_request_quit(6)
		return
	details_dialog.hide()
	_navigate("factory")
	_action("unitGuide")
	await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	details_dialog.get_texture().get_image().save_png(out.path_join("unit-guide.png"))
	if not details_text.text.contains("伤害倍率"):
		_request_quit(7)
		return
	details_dialog.hide()
	_navigate("world")
	_action("mapSearch")
	name_input.text = "17,16"
	_text_confirmed()
	text_dialog.hide()
	if selected_site != "site-0" or map_zoom < 2:
		print("NATIVE_SMOKE_FAILED: map coordinates")
		_request_quit(8)
		return
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("world-located.png"))
	_navigate("base")
	_action("rest:60", 60)
	await _settled()
	if not confirm_dialog.visible:
		print("NATIVE_SMOKE_FAILED: confirmation")
		_request_quit(9)
		return
	confirm_dialog.hide()
	await _settled()
	if s.get("timeOffset", 0) != 0:
		print("NATIVE_SMOKE_FAILED: cancelled rest mutated save")
		_request_quit(10)
		return
	_action("rest:60", 60)
	await _settled()
	_confirm_action()
	await _settled()
	if s.get("timeOffset", 0) != 3600000:
		print("NATIVE_SMOKE_FAILED: rest clock")
		_request_quit(11)
		return
	var old_id = s.id
	dialog_mode = "export"
	_file_selected(out.path_join("native-ui-roundtrip.json"))
	await _settled()
	dialog_mode = "import"
	_file_selected(out.path_join("native-ui-roundtrip.json"))
	await _settled()
	if s.id == old_id or s.get("timeOffset", 0) != 3600000 or s.available.tank_t1 != 25:
		print("NATIVE_SMOKE_FAILED: import callback roundtrip")
		_request_quit(12)
		return
	var imported_id = s.id
	draft = [{"unitId": "tank_t1", "count": 5}, null, null, null, null, null]
	dirty = true
	var save_key = InputEventKey.new()
	save_key.keycode = KEY_F5
	save_key.pressed = true
	_unhandled_key_input(save_key)
	await _settled()
	if dirty or s.formation[0].count != 5:
		print("NATIVE_SMOKE_FAILED: F5 formation save")
		_request_quit(13)
		return
	_action("copy")
	name_input.text = "决战前存档副本"
	_text_confirmed()
	text_dialog.hide()
	await _settled()
	var copied_id = s.id
	if copied_id == imported_id or s.nickname != "决战前存档副本":
		print("NATIVE_SMOKE_FAILED: save copy")
		_request_quit(14)
		return
	draft[0].count = 4
	dirty = true
	_action("load:" + imported_id, imported_id)
	if not confirm_dialog.visible:
		print("NATIVE_SMOKE_FAILED: unsaved edits confirmation")
		_request_quit(15)
		return
	_cancel_action()
	confirm_dialog.hide()
	await _settled()
	if s.id != copied_id or not dirty or draft[0].count != 4:
		_request_quit(16)
		return
	_action("save")
	await _settled()
	_action("load:" + imported_id, imported_id)
	await _settled()
	if s.id != imported_id or s.formation[0].count != 5:
		print("NATIVE_SMOKE_FAILED: independent save switch")
		_request_quit(17)
		return
	_action("load:" + copied_id, copied_id)
	await _settled()
	if s.id != copied_id or s.formation[0].count != 4:
		_request_quit(18)
		return
	# Re-export to an existing destination to exercise atomic file replacement.
	dialog_mode = "export"
	_file_selected(out.path_join("native-ui-roundtrip.json"))
	await _settled()
	var replacement = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("native-ui-roundtrip.json")))
	if replacement == null or replacement.state.formation[0].count != 4:
		print("NATIVE_SMOKE_FAILED: overwrite export")
		_request_quit(19)
		return
	# Rejected imports preserve both the current slot and an unsaved formation.
	var invalid_path = out.path_join("invalid-qa.json")
	FileAccess.open(invalid_path, FileAccess.WRITE).store_string("{invalid")
	draft[0].count = 3
	dirty = true
	dialog_mode = "import"
	_file_selected(invalid_path)
	_confirm_action()
	await _settled()
	if s.id != copied_id or not dirty or draft[0].count != 3:
		print("NATIVE_SMOKE_FAILED: rejected import discarded draft")
		_request_quit(20)
		return
	_action("save")
	await _settled()
	_action("new")
	name_input.text = "全新独立基地"
	_text_confirmed()
	text_dialog.hide()
	await _settled()
	if s.id == copied_id or s.available.tank_t1 != 20:
		print("NATIVE_SMOKE_FAILED: new save")
		_request_quit(21)
		return
	_action("load:" + copied_id, copied_id)
	await _settled()
	_navigate("settings")
	await _settled()
	toast_until = 0
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("save-manager.png"))
	# Expand the native acceptance run with a legitimately earned offline progression save.
	var advanced_save = out.path_join("arsenal-journey-save.json")
	if not FileAccess.file_exists(advanced_save):
		print("NATIVE_SMOKE_FAILED: missing arsenal journey fixture")
		_request_quit(22)
		return
	dialog_mode = "import"
	_file_selected(advanced_save)
	await _settled()
	if s.buildings.factory != 20 or s.arsenal.cleared.size() != 8:
		print("NATIVE_SMOKE_FAILED: advanced import")
		_request_quit(23)
		return
	_navigate("factory")
	tier = 7
	quantity_input.text = "27"
	quantity_input.text_changed.emit("27")
	if quantity != 27:
		_request_quit(24)
		return
	_action("quantityMax")
	if quantity != info.unitStats.tank_t7.produce.max or quantity_input.text != str(quantity):
		_request_quit(25)
		return
	toast_until = 0
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("factory-tier7.png"))
	_action("productionMode:refit", "refit")
	_action("quantityMax")
	if quantity != info.unitStats.tank_t7.refit.max:
		_request_quit(26)
		return
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("factory-refit.png"))
	var old_units = s.available.tank_t7
	_set_quantity(1)
	_action("produce")
	await _settled()
	if not s.jobs.has("production:refit") or s.jobs["production:refit"].get("sourceUnitId", "") != "tank_t6":
		print("NATIVE_SMOKE_FAILED: refit start")
		_request_quit(27)
		return
	_action("accelerate:production", "production")
	_confirm_action()
	await _settled()
	if s.available.tank_t7 != old_units + 1:
		_request_quit(28)
		return
	production_mode = "produce"
	selected_factory = "factory"
	screen = "qa_atlas"
	await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("unit-atlas.png"))
	_action("coreDungeons")
	selected_dungeon = 1
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("core-dungeons.png"))
	# All 28 sprite barrels, both sides, every row: muzzle ray must meet its target.
	for u in catalog.unitList:
		for side in range(2):
			for slot in range(1, 7):
				for target_slot in range(1, 7):
					var target = _battle_position(1 - side, target_slot) - Vector2(0, 20)
					battle_aims["%d:%d" % [side, slot]] = target
					var pose = _battle_pose(u.unitId, side, slot)
					var muzzle_ray = (pose.muzzle - pose.position).normalized()
					var first_step = _shot_point(pose.muzzle, target, pose.launch, 0.001, u.classId == "rocket" or u.classId == "spg") - pose.muzzle
					if muzzle_ray.dot(first_step.normalized()) < 0.99998:
						print("NATIVE_SMOKE_FAILED: barrel alignment " + u.unitId)
						_request_quit(29)
						return
	_action("dungeonTraining")
	_action("deploymentConfirm")
	await _settled()
	open_report(report)
	await get_tree().create_timer(0.8).timeout
	battle_paused = true
	toast_until = 0
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	var paused_frame = get_viewport().get_texture().get_image()
	paused_frame.save_png(out.path_join("battle-advanced.png"))
	await get_tree().create_timer(0.3).timeout
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	if paused_frame.get_data() != get_viewport().get_texture().get_image().get_data():
		print("NATIVE_SMOKE_FAILED: pause did not freeze battle")
		_request_quit(30)
		return
	battle_paused = false
	await get_tree().create_timer(0.35).timeout
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-advanced-moving.png"))
	var stats = {"engine": Engine.get_version_info().string, "screens": 13, "production": "pass", "acceleration": "pass", "formation": "pass", "training": "pass", "details": "pass", "unit_guide": "pass", "coordinate_search": "pass", "rest_cancel_and_commit": "pass", "file_callback_roundtrip": "pass", "f5_formation_save": "pass", "save_as_copy": "pass", "switch_and_cancel": "pass", "atomic_export_replace": "pass", "invalid_import_keeps_draft": "pass", "new_slot": "pass", "render_fps": frame_times.size() * 1000 / elapsed, "frames_measured": frame_times.size(), "p95_frame_ms": frame_times[int(frame_times.size() * 0.95)], "renderer": RenderingServer.get_video_adapter_name()}
	FileAccess.open(out.path_join("smoke.json"), FileAccess.WRITE).store_string(JSON.stringify(stats, "  "))
	stats["seven_tiers"] = "pass"
	stats["manual_quantity_and_max"] = "pass"
	stats["core_refit"] = "pass"
	stats["barrel_alignment_cases"] = 2016
	stats["pause_freezes_scene"] = "pass"
	if not await _battle_scene_qa(out):
		print("NATIVE_SMOKE_FAILED: diagonal battle scene")
		_request_quit(31)
		return
	stats["diagonal_battle_and_six_target_salvo"] = "pass"
	if not await _v06_qa(out):
		print("NATIVE_SMOKE_FAILED: v06 campaign / VIP / destruction")
		_request_quit(43)
		return
	stats["v06_campaign_unlock_vip_queues_destruction"] = "pass"
	if not await _v07_qa(out):
		print("NATIVE_SMOKE_FAILED: v07 wreck / audio / silhouettes")
		_request_quit(44)
		return
	stats["v07_world_fixed_wrecks_class_audio_silhouettes"] = "pass"
	if not await _v08_qa(out):
		print("NATIVE_SMOKE_FAILED: v08 repair / independent factories")
		_request_quit(45)
		return
	stats["v08_repair_industry_parallel_and_cancel"] = "pass"
	if not await _v09_qa(out):
		print("NATIVE_SMOKE_FAILED: v09 tree / instant VIP / travel")
		_request_quit(46)
		return
	stats["v09_research_tree_auto_vip_economy"] = "pass"
	if not await _v091_qa(out):
		print("NATIVE_SMOKE_FAILED: v091 pre-battle deployment")
		_request_quit(47)
		return
	stats["v091_deployment_edit_cancel_confirm"] = "pass"
	if not await _v10_qa(out):
		print("NATIVE_SMOKE_FAILED: v10 movement / sequential fire / tactics")
		_request_quit(48)
		return
	stats["v10_axis_motion_sequential_fire_tactics_replay"] = "pass"
	if not await _v11_qa(out):
		print("NATIVE_SMOKE_FAILED: v11 direct upgrade / inventory / settlement / core icons")
		_request_quit(49)
		return
	stats["v11_industry_inventory_settlement_core_icons"] = "pass"
	FileAccess.open(out.path_join("smoke.json"), FileAccess.WRITE).store_string(JSON.stringify(stats, "  "))
	if not await _v12_qa(out):
		print("NATIVE_SMOKE_FAILED: v12 experience / resolutions")
		_request_quit(51)
		return
	stats["v12_state_scroll_steps_world_settings_resolutions"]="pass"
	if not await _v13_qa(out):
		print("NATIVE_SMOKE_FAILED: v13 repair / archive / planning")
		_request_quit(52)
		return
	stats["v13_repair_limits_archives_preview_presets_honors"]="pass"
	if not await _v14_qa(out):
		print("NATIVE_SMOKE_FAILED: v14 rounds / power / chapters / command")
		_request_quit(53)
		return
	stats["v14_rounds_power_chapters_command_retry"]="pass"
	if not await _v15_qa(out):
		print("NATIVE_SMOKE_FAILED: v15 recovery / core mainline / attributes")
		_request_quit(54)
		return
	stats["v15_repair_all_core_mainline_attributes"]="pass"
	if not await _v16_qa(out):
		print("NATIVE_SMOKE_FAILED: library")
		_request_quit(55)
		return
	stats["v16_library"]="pass"
	if not await _v17_qa(out):
		print("NATIVE_SMOKE_FAILED: growth and amount format")
		_request_quit(56)
		return
	stats["v17_growth120_resource_format"]="pass"
	if not await _v18_qa(out):
		print("NATIVE_SMOKE_FAILED: economy and world")
		_request_quit(57)
		return
	stats["v18_economy_world_transport"]="pass"
	FileAccess.open(out.path_join("smoke.json"),FileAccess.WRITE).store_string(JSON.stringify(stats,"  "))
	print("NATIVE_SMOKE_PASS: " + JSON.stringify(stats))
	_request_quit()

func _battle_preview():
	for i in range(160):
		await get_tree().create_timer(0.1).timeout
		if not s.is_empty() or fatal != "":
			break
	var out = ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--qa-output="):
			out = arg.trim_prefix("--qa-output=")
	if s.is_empty() or out == "":
		_request_quit(41)
		return
	var passed = await _v07_qa(out) if "--v07-preview" in OS.get_cmdline_user_args() else await _v06_qa(out) if "--v06-preview" in OS.get_cmdline_user_args() else await _battle_scene_qa(out)
	print("BATTLE_SCENE_QA: ", passed)
	_request_quit(0 if passed else 42)

func _battle_scene_qa(out):
	var fixture = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("battle-report-v05.json")))
	if not fixture is Dictionary:
		return false
	open_report(fixture)
	battle_paused = true
	battle_speed = 1
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-isometric.png"))
	_battle_step(1.17)
	if battle_volley.size() != 6 or not pending_hit or battle_armies[1][0].totalHp != fixture.initial[1][0].totalHp:
		print("BATTLE_SCENE_FAILED: salvo grouping or early damage")
		return false
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-projectile.png"))
	_battle_step(0.34)
	for e in battle_volley:
		if battle_armies[1][int(e.to) - 1].totalHp != e.hp:
			return false
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	var frozen = get_viewport().get_texture().get_image()
	frozen.save_png(out.path_join("battle-salvo.png"))
	await get_tree().create_timer(0.15).timeout
	await RenderingServer.frame_post_draw
	if frozen.get_data() != get_viewport().get_texture().get_image().get_data():
		return false
	for speed in [1, 2, 4]:
		open_report(fixture)
		battle_paused = true
		battle_speed = speed
		_battle_step(10000)
		if not _battle_done():
			return false
		for side in range(2):
			for i in range(battle_armies[side].size()):
				if battle_armies[side][i].totalHp != fixture.final[side][i].totalHp:
					print("BATTLE_SCENE_FAILED: final armies at speed ", speed)
					return false
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-natural-result.png"))
	open_report(fixture)
	battle_paused = true
	_action("battleSkip")
	if not battle_volley.is_empty() or not _battle_done():
		return false
	for team in battle_armies:
		for st in team:
			if st.count != ceili(float(st.totalHp) / st.hp):
				return false
	await get_tree().create_timer(0.07).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-result.png"))
	open_report(fixture)
	battle_paused = true
	var original_size = get_window().size
	get_window().size = Vector2i(1120, 630)
	await get_tree().create_timer(0.15).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join("battle-1120x630.png"))
	get_window().size = original_size
	battle_speed = 1
	battle_paused = false
	frame_times.clear()
	measure_frames = true
	await get_tree().create_timer(3.0).timeout
	measure_frames = false
	var duration = 0.0
	for ms in frame_times:
		duration += ms
	frame_times.sort()
	FileAccess.open(out.path_join("battle-scene.json"), FileAccess.WRITE).store_string(JSON.stringify({"salvo_targets":6,"damage_after_impact":"pass","pause_pixels":"pass","speed_1_2_4_final_hp":"pass","skip_final_counts":"pass","reference_layout":"diagonal folded isometric","battle_views":56,"render_fps":frame_times.size() * 1000.0 / duration,"p95_frame_ms":frame_times[int(frame_times.size() * 0.95)],"minimum_window":"1120x630"}, "  "))
	return true


func _v07_qa(out):
	var fixtures = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v07-fixtures.json")))
	if not fixtures is Dictionary:
		return false
	var original_mute = muted
	muted = false
	if battle_audio.size() != 9:
		return false
	for key in battle_audio:
		if not battle_audio[key] is AudioStreamWAV or battle_audio[key].get_length() < 0.5:
			return false
	for i in range(4):
		open_report(fixtures.audio[i])
		battle_speed = 1
		battle_paused = true
		_battle_step(1.17)
		if battle_audio_events.size() != 1 or battle_audio_events[0].key != CLASSES[i] + "_fire":
			print("V07_FAILED: fire timing / class ", i)
			return false
		_battle_step(0.30)
		if battle_audio_events.size() != 2 or battle_audio_events[1].key != CLASSES[i] + "_impact":
			print("V07_FAILED: impact timing / class ", i)
			return false
		_sync_battle_audio()
		if battle_voices.any(func(v): return v.playing and not v.stream_paused):
			return false
		battle_paused = false
		_sync_battle_audio()
		if not battle_voices.any(func(v): return v.playing and not v.stream_paused):
			return false
		battle_paused = true
		muted = true
		_sync_battle_audio()
		if battle_voices.any(func(v): return v.playing):
			return false
		muted = false
		_action("battleSkip")
		if battle_voices.any(func(v): return v.playing) or not battle_audio_events.is_empty():
			return false
	# Misses must not play armor-hit audio.
	open_report(fixtures.audio[1])
	battle_paused = true
	_battle_step(1.17)
	for e in battle_volley:
		e.miss = true
	_battle_step(0.3)
	if battle_audio_events.size() != 1:
		return false
	for i in range(2):
		var fixture = fixtures.deaths[i]
		open_report(fixture)
		battle_paused = true
		battle_speed = 1
		while battle_deaths.is_empty() and battle_clock < 10:
			_battle_step(0.025)
		if battle_deaths.is_empty():
			return false
		var death = battle_deaths.values()[0]
		var start = _unit_position(death.side, death.slot)
		var elapsed = battle_clock
		var uv = start / Vector2(760, 507) - _ground_displacement(death.side, battle_clock) / Vector2(760, 507)
		_battle_step(0.95)
		var moved = _unit_position(death.side, death.slot)
		var actual_uv = moved / Vector2(760, 507) - _ground_displacement(death.side, battle_clock) / Vector2(760, 507)
		if uv.distance_to(actual_uv) > 0.00001 or moved.distance_to(start) < 20:
			print("V07_FAILED: wreck does not follow ground UV ", i)
			return false
		if (moved - start).distance_to(_ground_displacement(death.side, battle_clock - elapsed)) > 0.01:
			return false
		await _qa_capture(out, "v07-wreck-side-%d" % death.side)
		_battle_step(10000)
		var natural = _unit_position(death.side, death.slot)
		var natural_time = battle_clock
		for speed in [1, 2, 4]:
			open_report(fixture)
			battle_speed = speed
			battle_paused = true
			_battle_step(10000)
			if absf(battle_clock - natural_time) > 0.001 or _unit_position(death.side, death.slot).distance_to(natural) > 0.1:
				print("V07_FAILED: speed changes wreck position")
				return false
		_action("battleSkip")
		if not _battle_done() or _unit_position(death.side, death.slot).distance_to(natural) > 0.1:
			print("V07_FAILED: skip differs from natural completion")
			return false
		open_report(fixture)
		battle_paused = true
		if not battle_deaths.is_empty():
			return false
	muted = original_mute
	_stop_battle_audio()
	screen = "qa_atlas"
	await _qa_capture(out, "v07-seven-tier-class-silhouettes")
	open_report(JSON.parse_string(FileAccess.get_file_as_string(out.path_join("battle-report-v05.json"))))
	battle_paused = true
	battle_speed = 1
	await _qa_capture(out, "v07-battle-classes")
	FileAccess.open(out.path_join("v07-regression.json"), FileAccess.WRITE).store_string(JSON.stringify({"audio_assets":8,"class_fire_impact_timing":"pass","miss_without_impact":"pass","audio_pause_resume_mute_skip":"pass","wreck_ground_uv_lock_both_sides":"pass","wreck_speed_1_2_4_skip_replay":"pass","new_class_views":28,"battle_rules":"classic-combat-v0.7"}, "  "))
	return true

func _dispatch_qa_click(id, include_disabled=false):
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	for b in buttons:
		if b.id == id and (b.enabled or include_disabled):
			var event = InputEventMouseButton.new()
			event.position = b.rect.get_center()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = true
			_gui_input(event)
			return true
	print("V23 missing button: ", id)
	return false

func _core_chapters_qa(out):
	if "smoke" not in save_root: return false
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	if catalog.dungeons.size()!=80 or catalog.coreChapters.size()!=5 or s.arsenal.cleared.size()!=63: return false
	campaign_mode="dungeon"
	_navigate("campaign")
	get_window().size=Vector2i(1280,720)
	for c in range(5):
		if not await _dispatch_qa_click("coreChapter:"+str(c)): return false
		if int(selected_dungeon/16)!=c: return false
		await _qa_capture(out,"chapter-"+str(c+1))
	if not await _dispatch_qa_click("coreRoute"): return false
	if not details_dialog.visible or "第5章" not in details_text.text: return false
	await _qa_capture(out,"chapter-supply-budget")
	details_dialog.hide()
	await _dispatch_qa_click("coreChapter:3")
	if selected_dungeon!=63 or info.dungeonStatus[64].block=="": return false
	var target=catalog.dungeons[selected_dungeon]
	var before=s.arsenal.cores.duplicate(true)
	if not await _dispatch_qa_click("dungeonAttack"): return false
	if screen!="deployment" or deployment.guardTech!=target.guardTech: return false
	var preview=_formation_tactics(deployment.enemy,false)
	await _dispatch_qa_click("deploymentEnemy")
	await _qa_capture(out,"chapter-4-prebattle")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	if screen!="battle" or report.winner!=0: return false
	if report.initial[1][0].initiative!=preview.initiative: return false
	if not target.id in s.arsenal.cleared or info.dungeonStatus[64].block!="": return false
	for drop in target.drops:
		if s.arsenal.cores[drop.id]!=before[drop.id]+drop.first: return false
	_action("battleSkip")
	if not settlement_visible: return false
	await _qa_capture(out,"chapter-4-first-clear")
	before=s.arsenal.cores.duplicate(true)
	if not await _dispatch_qa_click("rematch"): return false
	await _settled()
	if screen!="battle" or report.target.dungeonId!=target.id: return false
	for drop in target.drops:
		var n=s.arsenal.cores[drop.id]-before[drop.id]
		if n<drop.min or n>drop.max: return false
	_action("battleSkip")
	await _qa_capture(out,"chapter-4-repeat-rewards")
	before=s.arsenal.cores.duplicate(true)
	var history=report.initial.duplicate(true)
	_action("battleReplay")
	_action("battlePause")
	_action("battleStep")
	await get_tree().create_timer(0.2).timeout
	_action("battleSkip")
	if s.arsenal.cores!=before or report.initial!=history: return false
	var captures=[]
	for size_value in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=size_value
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			_navigate("campaign")
			selected_dungeon=79
			await _qa_capture(out,"core-%dx%d-%d"%[size_value.x,size_value.y,int(scale_value*100)])
			captures.append({"window":[size_value.x,size_value.y],"scale":scale_value})
	get_window().mode=Window.MODE_FULLSCREEN
	await _qa_capture(out,"core-fullscreen-120")
	get_window().mode=Window.MODE_WINDOWED
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	# An unearned, locked final stage can be rehearsed but never grants a clear or rewards.
	before=s.arsenal.cores.duplicate(true)
	var cleared=s.arsenal.cleared.duplicate()
	for c in range(5):
		_navigate("campaign")
		selected_dungeon=c*16+15
		await _dispatch_qa_click("dungeonTraining")
		await _dispatch_qa_click("deploymentConfirm")
		await _settled()
		if _battle_environment()!="ground_"+catalog.dungeons[selected_dungeon].theme: return false
		settlement_visible=false
		battle_paused=true
		await _qa_capture(out,"chapter-%d-battle"%(c+1))
		_action("battleSkip")
	if s.arsenal.cleared!=cleared or s.arsenal.cores!=before: return false
	request({"op":"save"})
	await _settled()
	request({"op":"load","id":s.id})
	await _settled()
	if s.arsenal.cleared!=cleared or s.arsenal.cores!=before: return false
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("legacy-save.json"))})
	await _settled()
	campaign_mode="dungeon"
	_navigate("campaign")
	selected_dungeon=48
	if s.arsenal.cleared.size()!=16 or info.dungeonStatus[48].block!="" or info.dungeonStatus[52].block=="": return false
	await _qa_capture(out,"legacy-clears-preserved")
	FileAccess.open(out.path_join("v24-acceptance.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"save_root":save_root,"chapters":5,"stages":80,"mouse_chapter_selection":true,"prebattle_stats_match_snapshot":true,"chapter_boundary_unlock":true,"first_and_repeat_rewards":true,"rematch_skips_deployment":true,"replay_no_credit":true,"locked_rehearsal_no_reward":true,"save_reload":true,"legacy_16_clears_preserved":true,"chapter_themes":5,"captures":captures,"fullscreen":true},"  "))
	return true

func _dispatch_qa(out):
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("busy-save.json"))})
	await _settled()
	if _dispatch_groups().size() != 7 or info.dispatch.expeditions.active != 3: return false
	_navigate("base")
	get_window().size = Vector2i(1280,720)
	ui_scale = 1.0
	await _qa_capture(out, "base-busy")
	if not await _dispatch_qa_click("dispatchOpen:factory"): return false
	if screen != "queues" or dispatch_selected != "factory": return false
	await _qa_capture(out, "factory-active-waiting")
	if not await _dispatch_qa_click("queueNext"): return false
	if queue_page != 1: return false
	await _qa_capture(out, "factory-waiting-page2")
	await _dispatch_qa_click("dispatchSelect:factory2")
	if queue_page != 0 or dispatch_selected != "factory2": return false
	await _dispatch_qa_click("dispatchSelect:factory")
	var q = _dispatch_station("factory")
	var cancelled = q.rows[1].seq
	await _dispatch_qa_click("cancel:"+str(int(cancelled)))
	if not confirm_dialog.visible: return false
	_confirm_action()
	await _settled()
	if _dispatch_station("factory").waiting != 4 or _dispatch_station("factory2").waiting != 2: return false
	var active = _dispatch_station("factory").rows[0]
	var amount = int(s.available[active.target])
	await _dispatch_qa_click("accelerate:"+str(int(active.seq)))
	if not confirm_dialog.visible: return false
	_confirm_action()
	await _settled()
	if int(s.available[active.target]) != amount + int(active.total-active.completed): return false
	if _dispatch_station("factory").waiting != 3 or _dispatch_station("factory").rows[0].seq == active.seq: return false
	await _dispatch_qa_click("dispatchSelect:research")
	await _dispatch_qa_click("dispatchProject:"+str(int(_dispatch_station("research").rows[0].seq)))
	if screen != "research" or selected_tech != "attack": return false
	_navigate("queues")
	if dispatch_selected != "research": return false
	await _dispatch_qa_click("dispatchSelect:expeditions")
	var first = info.dispatch.expeditions.rows[0]
	await _dispatch_qa_click("dispatchMarch:"+first.id)
	if screen != "world" or selected_site != first.targetId: return false
	_navigate("queues")
	if dispatch_selected != "expeditions": return false
	await _dispatch_qa_click("recall:"+first.id)
	if not confirm_dialog.visible: return false
	_confirm_action()
	await _settled()
	for m in info.dispatch.expeditions.rows:
		if m.id == first.id and m.phase != "returning": return false
	# Restore a busy isolated copy for consistent cross-resolution captures.
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("busy-save.json"))})
	await _settled()
	var captures = []
	for size_value in [Vector2i(1180,680), Vector2i(1280,720), Vector2i(1920,1080), Vector2i(2560,1440)]:
		get_window().size = size_value
		for scale_value in [1.0, 1.2]:
			ui_scale = scale_value
			_navigate("base")
			await _qa_capture(out, "base-%dx%d-%d" % [size_value.x,size_value.y,int(scale_value*100)])
			for group in ["building", "factory", "expeditions"]:
				_action("dispatchOpen:"+group, group)
				await _qa_capture(out, "%s-%dx%d-%d" % [group,size_value.x,size_value.y,int(scale_value*100)])
			captures.append({"window":[size_value.x,size_value.y], "scale":scale_value})
	get_window().mode = Window.MODE_FULLSCREEN
	ui_scale = 1.2
	_navigate("base")
	await _qa_capture(out, "base-fullscreen-120")
	_action("dispatchOpen:expeditions", "expeditions")
	await _qa_capture(out, "expeditions-fullscreen-120")
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(1280,720)
	ui_scale = 1.0
	_navigate("base")
	await _dispatch_qa_click("building:lab")
	if base_panel != "facility" or selected_building != "lab": return false
	await _qa_capture(out, "base-building-inspector")
	var key = InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	_unhandled_key_input(key)
	if screen != "base" or base_panel != "dispatch": return false
	key.keycode = KEY_Q
	_unhandled_key_input(key)
	if screen != "queues": return false
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	key.keycode = KEY_TAB
	_unhandled_key_input(key)
	if focus_id == "": return false
	focus_id = "dispatchSelect:repair"
	key.keycode = KEY_ENTER
	_unhandled_key_input(key)
	if dispatch_selected != "repair": return false
	await _qa_capture(out, "repair-active")
	# Rest settles the actual paid orders, not the projection, then returning to
	# base must immediately show idle stations and completed cargo/vehicle counts.
	if not await _qa_drain_jobs():
		print("V23 rest did not drain jobs")
		return false
	if info.dispatch.active != 0 or info.dispatch.waiting != 0:
		print("V23 remaining work: ", info.dispatch)
		return false
	if s.expeditionLog.size() != 3 or s.available.tank_t7 != 1000: return false
	_navigate("base")
	await _qa_capture(out, "base-after-completion")
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("idle-save.json"))})
	await _settled()
	_navigate("base")
	await _qa_capture(out, "base-locked-and-damaged")
	await _dispatch_qa_click("dispatchOpen:factory2")
	await _qa_capture(out, "locked-factory")
	await _dispatch_qa_click("dispatchDestination")
	if screen != "industry": return false
	_navigate("base")
	await _dispatch_qa_click("dispatchOpen:repair")
	if _dispatch_station("repair").damaged != 7: return false
	await _dispatch_qa_click("dispatchDestination")
	if screen != "repair" or quantity != 7: return false
	# An ordinary running job completes through polling while base stays open.
	command({"type":"produce", "unitId":"tank_t1", "count":1})
	await _settled()
	_navigate("base")
	var before = s.available.tank_t1
	var live_started = _dispatch_station("factory").active == 1
	for i in range(1000):
		if _dispatch_station("factory").active == 0: break
		await get_tree().create_timer(0.1).timeout
	if not live_started or screen != "base" or _dispatch_station("factory").active != 0 or s.available.tank_t1 != before+1:
		print("V23 live completion failed: ", _dispatch_station("factory"))
		return false
	await _qa_capture(out, "base-live-completion")
	FileAccess.open(out.path_join("v23-acceptance.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"seven_stations":true,"independent_factory_fifo":true,"mouse_expand_paging_cancel_accelerate":true,"project_and_map_navigation":true,"keyboard_q_enter_escape":true,"live_completion_without_navigation":true,"rest_and_return_refresh":true,"old_save_and_player_isolation":true,"captures":captures}, "  "))
	return true

func _qa_capture(out, name, keep_toast=false):
	queue_redraw()
	if not keep_toast: toast_until = 0
	await get_tree().create_timer(0.09).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))

func _v08_qa(out):
	request({"op": "new", "nickname": "维修工业验收", "seed": 2601001})
	await _settled()
	_navigate("repair")
	await _qa_capture(out, "v08-repair-empty")
	if info.repairSummary.damaged != 0:
		return false
	_navigate("industry")
	await _qa_capture(out, "v08-industry-locked")
	for b in buttons:
		if b.id == "facilityUpgrade:factory2" and b.enabled:
			return false
	var path = out.path_join("industry-save.json")
	if not FileAccess.file_exists(path):
		print("V08_FAILED: missing industry fixture")
		return false
	request({"op": "import", "text": FileAccess.get_file_as_string(path)})
	await _settled()
	_navigate("repair")
	repair_unit = "tank_t1"
	await _qa_capture(out, "v08-repair-stock")
	_action("repairNext")
	await _qa_capture(out, "v08-repair-page2")
	_action("repairPrev")
	_action("repairMax")
	if quantity != info.unitStats[repair_unit].repair.max:
		return false
	var damaged = s.damaged[repair_unit]
	var available = s.available[repair_unit]
	_set_quantity(2)
	_action("repairStart")
	await _settled()
	if s.damaged[repair_unit] != damaged - 2 or not s.jobs.has("repair"):
		return false
	await _qa_capture(out, "v08-repair-working")
	_action("cancel:repair", {"seq": s.jobs.repair.seq})
	_confirm_action()
	await _settled()
	if s.damaged[repair_unit] != damaged:
		return false
	_action("repairStart")
	await _settled()
	_action("accelerate:repair", {"seq": s.jobs.repair.seq})
	_confirm_action()
	await _settled()
	if s.available[repair_unit] != available + 2 or s.damaged[repair_unit] != damaged - 2:
		return false
	selected_class = 0
	tier = 1
	_set_quantity(100)
	_action("facility:factory", "factory")
	_action("produce")
	await _settled()
	_action("facility:factory2", "factory2")
	_action("produce")
	await _settled()
	await _qa_capture(out, "v08-second-factory")
	_action("facility:refit", "refit")
	tier = 2
	_action("produce")
	await _settled()
	if info.queues.production.active != 3:
		print("V08_FAILED: three independent production lines")
		return false
	await _qa_capture(out, "v08-refit-factory")
	_navigate("industry")
	await _qa_capture(out, "v08-industry-parallel")
	_navigate("queues")
	await _qa_capture(out, "v08-independent-queues")
	var second_seq = s.jobs["production:factory2"].seq
	_action("cancel:factory2", {"seq": second_seq})
	_confirm_action()
	await _settled()
	if s.jobs.has("production:factory2") or not s.jobs.has("production") or not s.jobs.has("production:refit"):
		return false
	FileAccess.open(out.path_join("v08-regression.json"), FileAccess.WRITE).store_string(JSON.stringify({"empty_and_paginated_repair":"pass","repair_max_cancel_complete":"pass","locked_factory_ui":"pass","three_parallel_lines":"pass","cancel_one_line_keeps_others":"pass"}, "  "))
	return true

func _v06_qa(out):
	campaign_mode = "stage"
	selected_class = 0
	tier = 1
	production_mode = "produce"
	request({"op": "new", "nickname": "版本验收", "seed": 2601001})
	await _settled()
	selected_stage = 0
	_action("attack")
	_action("deploymentConfirm")
	await _settled()
	if report.winner != 0 or not info.stageStatus[0].cleared or not info.stageStatus[1].unlocked:
		print("V06_FAILED: stage one progression")
		return false
	# Seek the actual last-enemy destruction and compare animated frames at fixed ages.
	open_report(report)
	battle_paused = true
	battle_speed = 1
	for i in range(5000):
		_battle_step(0.02)
		if not battle_deaths.is_empty():
			break
	if battle_deaths.is_empty():
		print("V06_FAILED: no destruction event")
		return false
	_battle_step(0.10)
	await _qa_capture(out, "destruction-flash")
	var flash = get_viewport().get_texture().get_image().get_data()
	_battle_step(0.55)
	await _qa_capture(out, "destruction-fireball")
	if flash == get_viewport().get_texture().get_image().get_data():
		return false
	var frozen = get_viewport().get_texture().get_image().get_data()
	await _qa_capture(out, "destruction-paused")
	if frozen != get_viewport().get_texture().get_image().get_data():
		return false
	_battle_step(10000)
	await _qa_capture(out, "destruction-wreck")
	if not _battle_done():
		return false
	_navigate("campaign")
	selected_stage = 1
	await _qa_capture(out, "campaign-second-unlocked")
	var enabled = false
	for b in buttons:
		if b.id == "attack":
			enabled = b.enabled
	if not enabled:
		print("V06_FAILED: stage two button disabled after JSON round trip")
		return false
	request({"op": "load", "id": s.id})
	await _settled()
	_action("attack")
	_action("deploymentConfirm")
	await _settled()
	if report.title != catalog.stageNames[1]:
		return false
	_action("battleSkip")
	_navigate("vip")
	_action("rootLogin")
	if not name_input.secret:
		return false
	name_input.text = "TankStorm2026!"
	_text_confirmed()
	text_dialog.hide()
	await _settled()
	if not info.rootUnlocked:
		return false
	_action("rootRecharge")
	name_input.text = "7200"
	_text_confirmed()
	text_dialog.hide()
	await _settled()
	if info.vip.level != 5:
		return false
	await _qa_capture(out, "vip-five-root")
	# Low-level VIP jobs now finish automatically. Use long orders for FIFO checks.
	command({"type": "upgrade", "building": "hq"})
	await _settled()
	if s.jobs.has("building") or s.buildings.hq != 2:
		return false
	request({"op": "import", "text": FileAccess.get_file_as_string(out.path_join("queue-save.json"))})
	await _settled()
	for b in ["iron", "oil", "factory", "warehouse"]:
		command({"type": "upgrade", "building": b})
	await _settled()
	for tech in ["attack", "construction", "resourceOutput"]:
		command({"type": "research", "tech": tech})
	for i in range(3):
		command({"type": "produce", "unitId": "tank_t1", "count": 100})
	await _settled()
	if info.queues.building.active != 4 or info.queues.production.waiting != 2 or info.queues.research.waiting != 2:
		print("V06_FAILED: queue capacity ", info.queues)
		return false
	_navigate("queues")
	await _qa_capture(out, "vip-queues-active")
	queue_page = 1
	await _qa_capture(out, "vip-queues-waiting")
	_navigate("world")
	await _qa_capture(out, "world-full-estimate")
	_navigate("factory")
	_set_quantity(20)
	await _qa_capture(out, "production-wait-estimate")
	_navigate("research")
	await _qa_capture(out, "research-wait-estimate")
	_navigate("base")
	selected_building = "lab"
	await _qa_capture(out, "building-time-estimate")
	FileAccess.open(out.path_join("v06-acceptance.json"), FileAccess.WRITE).store_string(JSON.stringify({"campaign_first_win_second_button_and_attack": "pass", "password_masking_and_root_recharge": "pass", "vip_building_parallel": 4, "production_and_research_waiting_each": 2, "destruction_animation_and_pause_pixels": "pass", "asset_identities": 28, "directional_views": 56, "wreck_views": 8, "destruction_frames": 16}, "  "))
	return true

func _v09_qa(out):
	request({"op": "new", "nickname": "科研起步", "seed": 2601001})
	await _settled()
	_navigate("research")
	research_branch = "economy"
	selected_tech = "ironOutput"
	await _qa_capture(out, "v09-research-locked")
	if info.researchQuotes.ironOutput.block == "":
		return false
	request({"op": "import", "text": FileAccess.get_file_as_string(out.path_join("tree-save.json"))})
	await _settled()
	for pair in [["economy", "titaniumOutput"], ["industry", "repairSpeed"], ["logistics", "survey"], ["combat", "ballistics"]]:
		_action("researchBranch:" + pair[0], pair[0])
		_action("techSelect:" + pair[1], pair[1])
		await _qa_capture(out, "v09-tree-" + pair[0])
	_action("researchBranch:industry", "industry")
	_action("techSelect:repairSpeed", "repairSpeed")
	var old = s.tech.repairSpeed
	_action("research:repairSpeed", "repairSpeed")
	await _settled()
	if s.tech.repairSpeed != old + 1 or s.jobs.has("research"):
		return false
	selected_factory = "factory"
	production_mode = "produce"
	selected_class = 0
	tier = 1
	_navigate("factory")
	_set_quantity(1)
	await _qa_capture(out, "v09-production-instant")
	old = s.available.tank_t1
	_action("produce")
	await _settled()
	if s.available.tank_t1 != old + 1 or s.jobs.has("production"):
		return false
	_navigate("world")
	selected_site = "site-0"
	await _qa_capture(out, "v09-world-free-gather")
	if info.marchQuotes["site-0"].outboundMs <= 0 or info.marchQuotes["site-0"].returnMs <= 0:
		return false
	FileAccess.open(out.path_join("v09-regression.json"), FileAccess.WRITE).store_string(JSON.stringify({"locked_tree": "pass", "four_branches": "pass", "instant_research": "pass", "instant_batch": "pass", "travel_quote_nonzero": "pass"}, "  "))
	return true

func _v091_qa(out):
	request({"op": "new", "nickname": "战前编队验收", "seed": 2601001})
	await _settled()
	_navigate("campaign")
	campaign_mode = "stage"
	selected_stage = 0
	var original = s.formation.duplicate(true)
	var troops = s.available.duplicate(true)
	var original_reports = s.reports.size()
	# Preserve an independently edited army draft when pre-battle deployment is cancelled.
	draft = info.usable.duplicate(true)
	draft[0].count = 7
	dirty = true
	_action("attack")
	if screen != "deployment" or draft[0].count != 7:
		return false
	await _qa_capture(out, "v091-deployment-before-confirm")
	if s.reports.size() != original_reports or s.formation != original or s.available != troops:
		return false
	_action("deploymentEnemy")
	await _qa_capture(out, "v091-enemy-preview")
	_action("deploymentEnemy")
	selected_slot = 0
	_action("slotcount")
	name_input.text = "5"
	_text_confirmed()
	text_dialog.hide()
	if draft[0].count != 5 or s.formation != original:
		return false
	# Exercise actual slot drag input rather than assigning the swap directly.
	await _qa_capture(out, "v091-deployment-edited")
	var press = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(150, 330)
	_gui_input(press)
	var release = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = Vector2(150, 575)
	_gui_input(release)
	if draft[3] == null or draft[3].unitId != "tank_t1" or draft[3].count != 5:
		return false
	_action("deploymentCancel")
	if screen != "campaign" or s.formation != original or s.reports.size() != original_reports or not dirty or draft[0].count != 7:
		return false
	_action("attack")
	draft = [null,null,null,null,null,null]
	await _qa_capture(out, "v091-deployment-empty")
	for b in buttons:
		if b.id == "deploymentConfirm" and b.enabled:
			return false
	_action("deploymentConfirm")
	if deployment_pending or screen != "deployment":
		return false
	_action("formationAuto")
	if draft == [null,null,null,null,null,null] or s.formation != original:
		return false
	selected_slot = 0
	_action("slotcount")
	name_input.text = "5"
	_text_confirmed()
	text_dialog.hide()
	await _qa_capture(out, "v091-confirm-ready")
	# Target is captured on opening, not read back from whichever card is selected later.
	selected_stage = 1
	_action("deploymentConfirm")
	_action("deploymentConfirm")
	await _settled()
	if screen != "battle" or s.reports.size() != original_reports + 1 or report.title != catalog.stageNames[0] or s.formation[0].count != 5:
		return false
	if report.initial[0][0].slot != 1 or report.initial[0][0].count != 5:
		return false
	battle_paused = true
	await _qa_capture(out, "v091-confirmed-battle")
	_navigate("campaign")
	# Core preview and escape do not consume units or change campaign progression.
	campaign_mode = "dungeon"
	selected_dungeon = 0
	_action("dungeonTraining")
	if screen != "deployment" or deployment.command.type != "dungeon":
		return false
	await _qa_capture(out, "v091-core-deployment")
	var escape = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	_unhandled_key_input(escape)
	if screen != "campaign" or not deployment.is_empty():
		return false
	FileAccess.open(out.path_join("v091-regression.json"), FileAccess.WRITE).store_string(JSON.stringify({"open_does_not_battle":"pass","enemy_preview":"pass","manual_quantity_and_drag":"pass","cancel_restores_unsaved_army_draft":"pass","empty_formation_disabled":"pass","auto_fill_is_local":"pass","target_snapshot":"pass","double_click_only_one_battle":"pass","core_preview_and_escape":"pass"}, "  "))
	return true

func _settled():
	for i in range(200):
		await get_tree().create_timer(0.05).timeout
		if not waiting and requests.is_empty():
			return

func _qa_drain_jobs():
	for i in range(30):
		if s.jobs.is_empty() and s.get("jobBacklog",[]).is_empty(): return true
		command({"type":"rest","minutes":480})
		await _settled()
	return false


func _v10_qa(out):
	var fixtures = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v10-fixtures.json")))
	if not fixtures is Dictionary:
		return false
	var old_mute = muted
	muted = false
	for side in range(2):
		var axis = _ground_displacement(side, 1).normalized()
		for slot in range(1, 7):
			for i in range(200):
				var delta = _alive_position(side, slot, i * 0.037) - _battle_position(side, slot)
				if absf(delta.cross(axis)) > 0.0001 or delta.length() > 2.86:
					print("V10_FAILED: vehicle oscillates outside travel axis")
					return false
	for i in range(3):
		var fixture = fixtures.volleys[i]
		open_report(fixture)
		battle_paused = true
		battle_speed = 1
		var shots = [3, 2, 1][i]
		for n in range(shots):
			# Inspect flight then impact independently, including every muzzle/audio cycle.
			_battle_step(1.17 if n == 0 else 0.22)
			if not pending_hit or battle_audio_events.size() != n * 2 + 1 or last_hit.shot != n + 1:
				print("V10_FAILED: sequential launch ", i, ":", n)
				return false
			for e in battle_volley:
				var st = battle_armies[1].filter(func(unit): return unit.slot == e.to)[0]
				if st.totalHp == e.hp and not e.miss:
					print("V10_FAILED: damage before projectile arrives")
					return false
			if i == 0:
				await _qa_capture(out, "v10-tank-shot-%d" % (n + 1))
			_battle_step(0.30)
			if pending_hit or battle_audio_events.size() != n * 2 + 2:
				print("V10_FAILED: individual impact/audio ", i, ":", n)
				return false
			for e in battle_volley:
				var st = battle_armies[1].filter(func(unit): return unit.slot == e.to)[0]
				if st.totalHp != e.hp:
					return false
		var launches = battle_audio_events.filter(func(e): return e.key.ends_with("_fire"))
		if launches.size() != shots:
			return false
		for n in range(1, launches.size()):
			if absf(launches[n].at - launches[n - 1].at - 0.52) > 0.03:
				return false
		if i == 2 and battle_volley.size() != 6:
			return false
	# Frozen snapshots must not change with pause, speed, skip, or the legacy format.
	for fixture in fixtures.volleys + [fixtures.historical, fixtures.extra]:
		var result_time = -1.0
		for speed in [1, 2, 4]:
			open_report(fixture)
			battle_paused = true
			battle_speed = speed
			_battle_step(10000)
			if not _battle_done():
				return false
			if result_time < 0:
				result_time = battle_clock
			if absf(battle_clock - result_time) > 0.001:
				return false
			for side in range(2):
				for j in range(battle_armies[side].size()):
					if battle_armies[side][j].totalHp != fixture.final[side][j].totalHp:
						return false
		_action("battleSkip")
		if not _battle_done() or absf(battle_clock - result_time) > 0.001:
			return false
	open_report(fixtures.extra)
	battle_speed = 1
	battle_paused = true
	while not last_hit.get("extra", false) and not _battle_done():
		_battle_step(0.025)
	if not last_hit.get("extra", false):
		print("V10_FAILED: extra action missing")
		return false
	await _qa_capture(out, "v10-extra-fire")
	var frozen = get_viewport().get_texture().get_image().get_data()
	await get_tree().create_timer(0.12).timeout
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().get_data() != frozen:
		return false
	# Preview numbers agree with the rule process for the currently edited formation.
	_navigate("campaign")
	_begin_deployment({"type":"battle", "stage":0, "training":true})
	var preview = _formation_tactics(draft, true)
	var enemy_preview = _formation_tactics(deployment.enemy, false)
	await _qa_capture(out, "v10-deployment-tactics")
	_confirm_deployment()
	await _settled()
	if screen != "battle" or not report.has("tactics"):
		return false
	for side in range(2):
		var expected = preview if side == 0 else enemy_preview
		var actual = report.tactics.teams[side]
		# JSON numbers are floats; compare values rather than Dictionary variant types.
		if actual.initiative != expected.initiative or actual.extraFire != expected.extraFire:
			print("V10_FAILED: preview differs from resolved team values: ", expected, " / ", actual)
			return false
	battle_paused = true
	muted = old_mute
	_stop_battle_audio()
	FileAccess.open(out.path_join("v10-regression.json"), FileAccess.WRITE).store_string(JSON.stringify({"axis_motion_cases":2400,"tank_three_launches":"pass","spg_two_launches":"pass","rocket_six_target_salvo":"pass","per_shot_damage_and_audio":"pass","fire_interval_seconds":0.52,"extra_action_label":"pass","pause_pixels":"pass","speed_1_2_4_skip_legacy":"pass","deployment_matches_report_stats":"pass"}, "  "))
	return true


func _v11_qa(out):
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("v11-save.json"))})
	await _settled()
	_navigate("industry")
	await _qa_capture(out, "v11-industry-ready")
	for facility in ["factory", "factory2", "refit"]:
		var before_level = s.buildings.factory if facility == "factory" else s.industry[facility]
		_action("facilityUpgrade:" + facility, facility)
		await _settled()
		if screen != "industry":
			print("V11_FAILED: upgrade leaves industry")
			return false
		var found = info.jobs.filter(func(j): return j.kind == "building" and j.target == facility)
		if found.size() != 1 or info.facilities[facility].upgrade.booked == null:
			print("V11_FAILED: direct factory upgrade missing ", facility)
			return false
		await _qa_capture(out, "v11-upgrading-" + facility)
		_action("cancel:building", {"seq":found[0].seq})
		_confirm_action()
		await _settled()
		if (s.buildings.factory if facility == "factory" else s.industry[facility]) != before_level:
			return false
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("industry-cap-save.json"))})
	await _settled()
	_navigate("industry")
	await _qa_capture(out, "v11-industry-max")
	for b in buttons:
		if b.id.begins_with("facilityUpgrade:") and b.enabled:
			print("V11_FAILED: capped plant can upgrade")
			return false
	request({"op":"import", "text":FileAccess.get_file_as_string(out.path_join("v11-save.json"))})
	await _settled()
	inventory_owned = false
	inventory_class = "all"
	_action("nav:inventory", "inventory")
	if info.inventory.size() != 46:
		return false
	var wallet_before = s.wallet.duplicate(true)
	for category in ["all", "materials", "cores", "vehicles", "items"]:
		_action("inventoryCategory:" + category, category)
		await _qa_capture(out, "v11-inventory-" + category)
		var count_expected = {"all":46,"materials":6,"cores":8,"vehicles":28,"items":4}[category]
		if _inventory_entries().size() != count_expected:
			return false
	_action("inventoryCategory:cores", "cores")
	var core_images = {}
	for core in catalog.coreList:
		var key = _core_texture(core.id)
		if not _asset(key) or core_images.has(key):
			print("V11_FAILED: duplicate core texture")
			return false
		core_images[key] = true
	_action("inventoryOwned")
	if _inventory_entries().size() != 5:
		return false
	await _qa_capture(out, "v11-inventory-owned-cores")
	_action("inventoryOwned")
	_action("inventoryClass:tank", "tank")
	if _inventory_entries().size() != 2:
		return false
	_inventory_details("tank_core7")
	if not details_text.text.contains("精英") or not details_text.text.contains("不能通用"):
		return false
	details_dialog.hide()
	_action("inventoryCategory:vehicles", "vehicles")
	_action("inventoryClass:all", "all")
	_action("inventoryNext")
	await _qa_capture(out, "v11-inventory-vehicle-page2")
	if inventory_page != 1 or _inventory_entries().size() != 28:
		return false
	# Screens are read-only (wallet may naturally grow while viewing).
	for id in RES:
		if s.wallet[id] < wallet_before[id]:
			return false
	var fixtures = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v11-reports.json")))
	for key in ["win", "lose", "core", "world", "legacy", "training"]:
		open_report(fixtures[key])
		battle_paused = true
		battle_speed = 4
		_action("battleSkip")
		if not _battle_done() or not settlement_visible or not report.has("summary"):
			return false
		await _qa_capture(out, "v11-settlement-" + key)
		if not buttons.any(func(b): return b.id == "battleField"):
			return false
		if key == "win":
			if _settlement_rewards().size() != 10:
				return false
			_action("rewardNext")
			await _qa_capture(out, "v11-settlement-growth")
		elif key == "core":
			if _settlement_rewards().size() != 2 or _settlement_rewards()[0].icon == _settlement_rewards()[1].icon:
				return false
		elif key == "training" and not _settlement_rewards().is_empty():
			return false
		elif key == "legacy" and not _cargo_label().contains("历史"):
			return false
		_action("battleField")
		await _qa_capture(out, "v11-field-" + key)
		if settlement_visible:
			return false
		_action("battleSettlement")
		if not settlement_visible:
			return false
	# Returning to an archived report must never settle it a second time.
	_navigate("campaign")
	_begin_deployment({"type":"battle", "stage":0, "training":true})
	_confirm_deployment()
	await _settled()
	var reports_before = s.reports.size()
	var damaged_before = s.damaged.duplicate(true)
	_action("reportSummary:" + report.id, report.id)
	await _settled()
	if not _battle_done() or not report.has("summary") or s.reports.size() != reports_before or s.damaged != damaged_before:
		return false
	await _qa_capture(out, "v11-archive-settlement")
	# Natural completion displays settlement without pressing skip.
	open_report(fixtures.win)
	battle_speed = 4
	battle_paused = false
	await get_tree().create_timer(1.5).timeout
	if not _battle_done():
		return false
	await _qa_capture(out, "v11-natural-settlement")
	if not buttons.any(func(b): return b.id == "battleField"):
		return false
	var original_size = get_window().size
	get_window().size = Vector2i(1120, 630)
	await _qa_capture(out, "v11-settlement-1120")
	get_window().size = original_size
	FileAccess.open(out.path_join("v11-regression.json"), FileAccess.WRITE).store_string(JSON.stringify({"direct_upgrade_three_plants":"pass","capped_plant_disabled":"pass","inventory_entries":46,"category_owned_class_pagination":"pass","distinct_core_textures":8,"win_loss_training_core_world_legacy":"pass","reward_pagination":"pass","natural_and_skipped_settlement":"pass","archive_readonly":"pass","minimum_window":"1120x630"}, "  "))
	return true

# Field desk design system: shared by native dialogs and the canvas controls.
func _apply_field_theme():
	for kind in ["Button", "LineEdit", "TextEdit", "Label", "CheckButton", "PopupMenu"]:
		theme.set_color("font_color", kind, TEXT)
		theme.set_color("font_disabled_color", kind, MUTED)
		theme.set_color("font_hover_color", kind, GOLD)
		theme.set_font_size("font_size", kind, 20)
	for kind in ["Button", "LineEdit", "TextEdit", "PopupMenu", "AcceptDialog", "Window"]:
		for state in ["normal", "hover", "pressed", "focus", "disabled", "read_only", "panel", "embedded_border", "embedded_unfocused_border"]:
			var style = StyleBoxFlat.new()
			style.bg_color = Color("304237") if state == "hover" else Color("514931") if state == "pressed" else PANEL
			style.border_color = GOLD if state in ["focus", "pressed", "embedded_border"] else LINE
			style.set_border_width_all(2 if state == "focus" else 1)
			style.set_content_margin_all(12)
			if state.begins_with("embedded"):
				style.expand_margin_top = 34
			theme.set_stylebox(state, kind, style)
	theme.set_color("title_color", "Window", GOLD)
	theme.set_font("title_font", "Window", bold)
	theme.set_font_size("title_font_size", "Window", 22)
	theme.set_constant("title_height", "Window", 34)

func _save_preferences():
	if test_mode: return
	var prefs = ConfigFile.new()
	prefs.set_value("audio", "muted", muted)
	prefs.set_value("audio", "volume", audio_volume)
	prefs.set_value("display", "text_scale", ui_scale)
	prefs.set_value("play", "rest_hours",rest_hours)
	prefs.save("user://preferences.cfg")

func _experience_action(id, data):
	if id.begins_with("rewardInfo:"):
		_details("奖励明细 / "+data.name,data.name+" +"+QuantityFormat.exact(data.count)+"\n\n"+(_cargo_label() if data.cargo else "已自动计入当前存档；查看或回放不会再次发放。"))
	elif id=="battleNext":
		if _command_pending(): return true
		var next=_next_battle_target()
		if not next.is_empty():
			campaign_mode="stage" if next.type=="battle" else "dungeon"
			if next.type=="battle": selected_stage=int(next.stage)
			else:
				for i in range(catalog.dungeons.size()):
					if catalog.dungeons[i].id==next.dungeonId: selected_dungeon=i
			command(next.duplicate(true))
	elif id=="mapClear":
		map_resource="all"
		map_level=0
		map_intel="all"
	elif id=="repairAll":
		var q=info.repairAll
		var lines: Array[String]=["批量送修 %d 辆 / %d 种车型？"%[q.count,q.rows.size()],"材料："+_repair_material_text(),"1 个工作位 + 3 个等待位；每种车型一单，按下列顺序。"]
		for row in q.rows: lines.append(catalog.units[row.unitId].name+" ×%d · 等待 %s · 距完成 %s"%[row.count,_time(row.waitMs),_eta(row.finishMs)])
		lines.append("尚有 %d 辆未排入，保留待修；已付订单不重复扣费。"%q.remainingCount)
		lines.append("逐辆返回待命库存，仅剩余时长满足VIP免费条件时即时交付。")
		_confirm({"type":"repairAll","quote":q.token},"\n\n".join(lines))
	elif id.begins_with("attributeScope:"): attribute_scope=str(data)
	elif id.begins_with("attributeClass:"): selected_class=int(data)
	elif id.begins_with("attributeTier:"): tier=int(data)
	elif id=="attributeRules": _details("属性战力口径",info.attributes.explanation+"\n\n当前编队按已保存且可用的部队计算；未保存的草稿不计入此表。战斗历史属性仍以原战报为准。\n\n抗爆装甲减少敌方暴击率；复合/反应装甲增加生命，反应装甲还增强基础防御。车辆防御先抵扣攻击，纵深防护最后按比例减伤；暴击额外伤害以50%为基准。克制和团队光环依赖敌我阵容，不重复加静态分。\n载重、生产速度、采速、资源产出等属性直接战力为 0，但支持持续补给。")
	elif id == "selectReserve": compare_unit=str(data)
	elif id == "coreRoute": _core_route_details()
	elif id.begins_with("coreChapter:"):
		selected_dungeon=int(data)*16
		for i in range(selected_dungeon,selected_dungeon+16):
			if not info.dungeonStatus[i].cleared:
				selected_dungeon=i
				break
	elif id.begins_with("chapter:"):
		selected_stage=int(data)*16
		for i in range(selected_stage,selected_stage+16):
			if not info.stageStatus[i].cleared:
				selected_stage=i
				break
	elif id in ["formationPower","formationTier"]:
		var mode="power" if id=="formationPower" else "tier"
		if screen=="deployment":
			draft=info.formationPlans[mode].duplicate(true)
			dirty=true
		else:
			request({"op":"autoFormation","mode":mode})
	elif id=="powerDetails": _power_details()
	elif id=="counterDetails": _counter_details()
	elif id.begins_with("leadBatch:"): leadership_attempts=int(data)
	elif id=="leadHistory":
		leadership_history_page=0
		_navigate("leadHistory")
	elif id.begins_with("leadHistoryPage:"): leadership_history_page=int(data)
	elif id.begins_with("leadRecord:"): _leadership_record_details(int(data))
	elif id=="leadAttempts": leadership_attempts={1:10,10:100,100:1000,1000:1}[leadership_attempts]
	elif id=="buyBooks":
		_confirm({"type":"buyBooks","count":leadership_attempts},"购买 %d 本统率书，共 %d 金币？\n单价 19 金币；购买不提升等级，使用时另行判定成功率。"%[leadership_attempts,leadership_attempts*19])
	elif id in ["trainBooks","trainGold"]:
		var payment="books" if id=="trainBooks" else "gold"
		_confirm({"type":"leadership","payment":payment,"attempts":leadership_attempts},"目标统率 Lv.%d；每次成功率 %.2f%%\n最多尝试 %d 次，成功即停，未使用部分不扣费。\n每次消耗 %s；失败不降级、无保底。\n最多花费 %s。"%[info.leadershipQuote.target,info.leadershipQuote.chance/100.0,leadership_attempts,"1 本统率书" if payment=="books" else "19 金币","%d 本书"%leadership_attempts if payment=="books" else "%d 金币"%(leadership_attempts*19)])
	elif id=="leadRules":
		_details("统率、声望与独立概率","统率与声望不设玩法等级上限，统率不能超过声望等级。声望等级 = 1 + floor(sqrt(声望 / 40))；旧档保留已有统率所需的最低声望等级，不增加声望点。\n\n升至 2—10 级为 100%；11 级 90%，之后按指数曲线降低，120 级及以后固定为 0.1%。每次独立判定，失败不降级、不累积保底；相同失败次数不会改变下一次概率。\n\n每次尝试一本统率书，或直接 19 金币。最多 1 / 10 / 100 / 1000 次是独立尝试的批次，成功立即停止，不保证成功。1/p 是平均次数，不是保证次数，连续 200 次失败也可能发生。\n\n经典战役仅首通 1 本；核心各章仅首通获得章节数对应的统率书。重复胜利无统率书，声望为首通一半，经验不减。每日补给的统率书跟随指挥中心等级增长，60级17本、100级65本、120级101本。还可通过任务获得，或用19金币购书。战役和核心胜利都获得声望。")
	elif id == "reportType":
		var options=["all","stage","dungeon","mine","raid","gather-return","raid-return","world","training"]
		report_type=options[(options.find(report_type)+1)%options.size()]
		report_page=0
	elif id == "onlyReceipts":
		report_type="all" if report_type=="receipts" else "receipts"
		report_page=0
	elif id == "clearReportFilter":
		report_type="all"
		report_result="all"
		report_page=0
	elif id == "reportResult":
		var options=["all","win","loss"]
		report_result=options[(options.find(report_result)+1)%3]
		report_page=0
	elif id == "reportRefresh":
		_snapshot_reports()
		report_page=0
	elif id == "budget" or id == "fullBudget":
		var plan={"op":"coreBudget","classId":CLASSES[selected_class],"tier":tier if id=="budget" else 7,"count":maxi(1,quantity) if id=="budget" else int(info.leadership)*6}
		if id=="budget" and selected_factory in ["factory","factory2"]: plan.factory=selected_factory
		request(plan)
	elif id == "challenge":
		for i in range(catalog.dungeons.size()):
			if catalog.dungeons[i].id==data: selected_dungeon=i
		campaign_mode="dungeon"
		_navigate("campaign")
	elif id == "presetRename":
		preset_index=int(data)
		_text_prompt("presetRename",s.presets[preset_index].name)
	elif id == "presetReplace" or id == "presetDelete":
		if id=="presetReplace" and dirty: toast_message("请先保存编队；覆盖使用当前已保存编队")
		else: _confirm({"type":id,"index":int(data)},("覆盖" if id=="presetReplace" else "删除")+"预设「"+s.presets[int(data)].name+"」？\n仅修改此预设，不影响战车库存或其他预设。")
	elif id == "tacticRules": _details("大回合、先手与连击", "每个大回合双方存活阵位各行动一次，按阵位顺序交替开火。一个小回合各取双方下一组；少阵位一方用尽后等待，另一方打完再开始下个大回合。已被击毁的待行动阵位跳过，不会额外获得行动。\n\n先手较高者先攻，同值我方先攻。连击紧接当前组，归属同一个小回合，不消耗或增加后续阵位的轮次。\n\n连击概率 = 10% +（我方二次开火值 − 敌方值）×0.1%，范围 0%—35%，最多追加一次。坦克逐列优先前排，整列为空则跳过；火炮按列内存活目标打一至两发，火箭固定六发；这些均是一次攻击内的连续射击。\n\n第50个大回合双方全部行动（含连击）结束后，若双方仍有部队，判先手方失败，不进入第51回合。\n\n先手 = 100 + 机动科技×3 + 战场预判×3；二次开火 = 100 + 精密弹道×4 + 连击指挥×4。均为指挥官全军属性，不随换车、空位或阵亡改变。旧战报继续使用原快照与旧轮转。")
	elif id == "scoutDetails": _navigate("intel")
	elif id == "intelText": _scout_details()
	elif id == "departurePlan":
		var site=_site()
		var q=info.marchQuotes[site.id]
		var estimate=_gather_estimate(site,draft,deployment.command.get("returnAtCapacity",false))
		var lines=["编队 %d 辆 · 运力 %s"%[estimate.vehicles,_amount(estimate.load)],"去程 %s / 返程 %s"%[_time(q.outboundMs),_time(q.returnMs)]]
		if site.kind=="mine":
			lines.append("本队按仓容提前返航" if estimate.limited else "本队按运力采集")
			if estimate.ready:
				lines.append("按运力 %s · 归队 %s  /  按仓容 %s · 归队 %s"%[_amount(estimate.normalAmount),_time(estimate.normalDuration),_amount(estimate.safeAmount),_time(estimate.normalDuration-estimate.saved)])
			elif estimate.limited:
				_details("本次出征计划","正在核对仓容，请稍后再查看。")
				return true
			lines.append("预计采集 %s · 采速 %s / 时"%[_amount(estimate.amount),_amount(q.gatherRate)])
			lines.append("采集 %s · 预计归队 %s"%[_time(estimate.gather),_time(estimate.duration)])
			if q.localRate>0: lines.append("相当于同类自产 %.2f 小时（未扣战损）"%(float(estimate.amount)/q.localRate))
			lines.append("\n预计归队时可用仓容 %s · 入库 %s · 超量丢弃 %s"%[_amount(estimate.space),_amount(estimate.store),_amount(estimate.excess)])
			lines.append("开启后计入往返与采集期间的自产，抵达矿点战斗后按剩余运力、矿储与仓容重算。没有空间时仍会攻矿，胜利后空载返航。")
			lines.append("本次计划不预留仓容。其他队伍归队、升级和资源支出都会影响实际入库，超量仍丢弃。")
		else:
			lines.append("突袭无采集等待，预计往返 "+_time(q.outboundMs+q.returnMs))
			lines.append("突袭收益以交战结果为准，返城后入库。")
		_details("本次出征计划","\n".join(lines))
	elif id == "settingsAdvanced": settings_advanced = not settings_advanced
	elif id == "volumeDown" or id == "volumeUp":
		audio_volume = clampf(audio_volume + (-0.1 if id == "volumeDown" else 0.1), 0, 1)
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, audio_volume)))
		_save_preferences()
	elif id == "textScale":
		ui_scale = 1.1 if ui_scale < 1.05 else 1.2 if ui_scale < 1.15 else 1.0
		_save_preferences()
	elif id == "controls":
		_details("操作说明", "鼠标点击按钮；编队阵位可以拖动交换。\n\nTab / Shift+Tab：依次选择按钮；Enter：执行。\n1—6：底部页面；工厂与科研由基地建筑进入；I：资源一览；F5：保存；F11：全屏。\n战斗空格：暂停 / 继续；N：查看下一次完整攻击。\n世界地图滚轮缩放、右键拖动；选择目标后可侦察与出征。\n\n休整推进整个世界时间，期间会发生战斗和损失。\nVIP 免费时长使非行军任务进入免费区间时自动完成。\n金币加速只完成选定订单，不推进世界时间。\n\n编队为待命库存的分配方案，不额外扣车。\n正式出征才预留部队；回城后幸存战车返回待命。")
	elif id == "battleStep": _step_action()
	elif id == "battleAdvanced": _details("高级战斗详情", "规则版本：" + report.ruleset + "\n随机种子：" + str(int(report.seed)) + "\n战报编号：" + report.id + "\n回放仅消费本场快照和事件，不重新模拟战斗。")
	elif id == "battleAdvice": _battle_advice()
	elif id == "lastProgress" and not progress_report.is_empty(): rest_summary.show_summary(self,progress_report)
	elif id == "progressDetails": _progress_details()
	elif id == "reserveClass":
		var choices = ["all"] + CLASSES
		reserve_class = choices[(choices.find(reserve_class) + 1) % choices.size()]
		reserve_page = 0
	elif id == "reserveTier":
		reserve_tier = (reserve_tier + 1) % 8
		reserve_page = 0
	elif id == "reserveFilter":
		var choices = ["owned", "all", "damaged"]
		reserve_filter = choices[(choices.find(reserve_filter) + 1) % 3]
		reserve_page = 0
	elif id == "reserveSort": reserve_sort = not reserve_sort
	elif id == "formationCompare":
		compare_unit = str(data)
		_compare_details(compare_unit)
	elif id == "mapResource":
		var choices = ["all", "npc"] + RES.slice(0,5)
		map_resource = choices[(choices.find(map_resource) + 1) % choices.size()]
	elif id == "mapLevel": map_level = (map_level + 1) % 7
	elif id == "mapIntel":
		var choices = ["all","known","unknown","guarded"]
		map_intel = choices[(choices.find(map_intel) + 1) % 4]
	elif id == "expeditionHistory":
		_navigate("reports")
		report_type="receipts"
		report_result="all"
	elif id.begins_with("returnReceipt:"): _return_receipt(data)
	elif id == "worldPreset":
		if s.presets.is_empty():
			_navigate("army")
			toast_message("先在编队页保存“战斗”或“采集”预设")
		else:
			command({"type":"presetLoad","index":int(data)})
	elif id == "upgradeBenefits": _details("升级收益与解锁", _upgrade_benefits(str(data)))
	elif id == "refitCompare": _refit_details()
	elif id == "rematch":
		if _command_pending(): return true
		if report.mode == "world": _navigate("world")
		elif report.has("target"):
			campaign_mode="stage" if report.target.type=="battle" else "dungeon"
			if report.target.type=="battle": selected_stage=int(report.target.stage)
			else:
				for i in range(catalog.dungeons.size()):
					if catalog.dungeons[i].id==report.target.dungeonId: selected_dungeon=i
			command(report.target.duplicate(true))
		else:
			for i in range(catalog.stages.size()):
				if catalog.stages[i].name == report.title.trim_prefix("演习 · "):
					selected_stage = i
					command({"type":"battle","stage":i,"training":report.mode == "training"})
					return true
			for i in range(catalog.dungeons.size()):
				if report.title.trim_prefix("演习 · ").begins_with(catalog.dungeons[i].name) or (catalog.dungeons[i].get("legacyName","")!="" and report.title.trim_prefix("演习 · ").begins_with(catalog.dungeons[i].legacyName)):
					selected_dungeon = i
					command({"type":"dungeon","dungeonId":catalog.dungeons[i].id,"training":report.mode == "training"})
					return true
			_navigate("campaign")
	else: return false
	return true

func _missing_resources(cost, count = 1):
	var missing: Array[String] = []
	for r in RES:
		var shortage = int(cost.get(r, 0) * count - s.wallet[r])
		if shortage > 0: missing.append(catalog.resourceNames[r] + " " + _amount(shortage))
	return "缺少 " + " / ".join(missing) if not missing.is_empty() else ""

func _disabled_reason(id, data):
	if _command_pending(): return "操作正在提交，请稍候"
	if id.begins_with("constructUpgrade:"):
		for row in info.construction:
			if row.id==data: return _construction_block(row)
	if id=="dispatchSubmit": return _dispatch_submit_block()
	if id.begins_with("dispatchResearch:"):
		var q=info.researchQuotes[data]
		return q.block if q.block!="" else "该项目已排队" if q.duplicate else "科研工作和等待位已满" if info.queues.research.full else _missing_resources(q.unitCost)
	if id=="repairAll": return info.repairAll.block if info.repairAll.block!="" else _missing_resources(info.repairAll.cost)
	if id=="dungeonAttack": return info.dungeonStatus[selected_dungeon].block
	if id in ["trainBooks","trainGold"]:
		if info.leadershipQuote.block!="": return info.leadershipQuote.block
		return "统率书缺少 %d 本；可用金币购买、领取每日补给或首次通关"%maxi(0,leadership_attempts-int(s.commander.books)) if id=="trainBooks" else "金币还缺 %d"%maxi(0,leadership_attempts*19-int(s.wallet.gold))
	if id=="buyBooks": return "购买 %d 本书需 %d 金币，还缺 %d"%[leadership_attempts,leadership_attempts*19,maxi(0,leadership_attempts*19-int(s.wallet.gold))]
	if id in ["skill","initiativeSkill","extraFireSkill"]:
		var key={"skill":"attackSkill","initiativeSkill":"initiativeSkill","extraFireSkill":"extraFireSkill"}[id]
		return "技能点不足：需要1点，当前%d点。战役首通可得，指挥中心21级起每日补给另加1点。"%s.commander.skillPoints
	if id=="budget": return "选择 VI 或 VII 阶战车可查看核心成本计划"
	if id == "produce":
		var q = _factory_quote()
		if q.block != "": return q.block
		if q.busy: return "本厂作业与等待位已满，请到调度中心查看"
		if quantity <= 0: return "请输入 1—%d 的整数数量" % catalog.productionBatchLimit
		if quantity > catalog.productionBatchLimit: return "制造或改装单批最多%d辆，请分批提交" % catalog.productionBatchLimit
		var missing = _missing_resources(q.unitCost, quantity)
		if missing != "": return missing
		if q.has("coreCost") and s.arsenal.cores[q.coreCost.id] < quantity:
			return "缺少 " + catalog.coreNames[q.coreCost.id] + " ×%d" % (quantity - s.arsenal.cores[q.coreCost.id])
		if q.sourceUnitId != "" and s.available[q.sourceUnitId] < quantity: return "原车不足，还需 %d 辆待命战车" % (quantity - s.available[q.sourceUnitId])
	elif id.begins_with("research:"):
		var q = info.researchQuotes[data]
		if q.block != "": return q.block
		if q.duplicate: return "此科技正在研究或已进入等待队列"
		if info.queues.research.full: return "科研队列已满，请到调度中心查看"
		return _missing_resources(q.unitCost)
	elif id == "upgrade":
		return info.blocks[selected_building] if info.blocks[selected_building] != "" else _missing_resources(info.buildingCosts[selected_building])
	elif id.begins_with("facilityUpgrade:"):
		var q = info.facilities[data].upgrade
		return q.block if q.block != "" else _missing_resources(q.unitCost)
	elif id == "repairStart":
		var q = info.unitStats[repair_unit].repair
		if q.busy: return "维修工作位和3个等待位已满，请到调度中心查看"
		if quantity<=0: return "暂无可修车辆" if s.damaged[repair_unit]==0 else "维修数量需为 1—%d 的整数"%s.damaged[repair_unit]
		if quantity>s.damaged[repair_unit]: return "待修仅 %d 辆，超出 %d；可点全部维修"%[s.damaged[repair_unit],quantity-s.damaged[repair_unit]]
		return _missing_resources(q.unitCost,quantity)
	elif id=="deploymentConfirm": return _deployment_problem()
	elif id=="scout": return "侦察需要 %s 水晶，还缺 %s；前往资源一览"%[_amount(info.marchQuotes[_site().id].scoutCost),_amount(maxi(0,info.marchQuotes[_site().id].scoutCost-int(s.wallet.crystal)))]
	elif id in ["gather","raid"]: return "远征队列已满，等待归队或前往 VIP 查看容量" if s.marches.size()>=info.vip.marches else "无可出征编队；先补齐待命车辆并保存编队"
	elif id.begins_with("assign:"): return "没有可分配的待命车辆；先制造，或减少其他阵位的同型车"
	return "当前条件未满足，请查看本页的等级、库存或队列说明"

func _disabled_help(id, data):
	var reason = _disabled_reason(id,data)
	toast_message(reason)
	# A help sentence mentioning HQ is not a building prerequisite. Keep rapid clicks,
	# capped skills and insufficient points on the current training page.
	if id in ["skill","initiativeSkill","extraFireSkill"] or _command_pending(): return
	if "科研中心" in reason or "指挥" in reason or "工厂" in reason and "队列" not in reason:
		selected_building = "lab" if "科研中心" in reason else "hq" if "指挥" in reason else "factory"
		_navigate("base")
	elif "队列" in reason or "等待位" in reason: _navigate("queues")
	elif "核心" in reason: _action("coreDungeons")
	elif "原车" in reason or "待命" in reason: _navigate("factory")
	elif "缺少" in reason: _navigate("inventory")
	elif "待修" in reason: _navigate("repair")

func _notify_progress(before, after):
	if before.is_empty() or before.get("id") != after.id: return
	var entries = after.notices.filter(func(n): return n.id > before.sequence)
	if not entries.is_empty():
		toast_message(entries[0].text + (" · 另有 %d 条动态" % (entries.size()-1) if entries.size()>1 else ""))
		completion_marks["queues"] = true
		completion_marks["inventory"] = true
		completion_marks["factory"] = true
	if not after.reports.is_empty() and (before.reports.is_empty() or after.reports[0].id!=before.reports[0].id): completion_marks["reports"] = true
	if not after.get("expeditionLog",[]).is_empty() and (before.get("expeditionLog",[]).is_empty() or after.expeditionLog[0].marchId!=before.expeditionLog[0].marchId): completion_marks["reports"] = true

func _draw_rest_report():
	_title("休整结算", "BASE OPERATIONS / AFTER REST")
	if progress_report.is_empty():
		_text("休整后将在这里汇总资源与作业结果。",Vector2(65,260),24)
		return
	_text("推进时间 " + _time(progress_report.elapsed) + " · 所有收益已自动结算",Vector2(45,224),22,GOLD)
	_panel(Rect2(40,249,740,469))
	_text("资源净入库（含自产与归队）",Vector2(62,285),23,TEXT,true)
	for i in range(6):
		var p = Vector2(67+(i%2)*350,321+int(i/2.0)*88)
		_icon(i,Rect2(p,Vector2(52,52)))
		_text(catalog.resourceNames[RES[i]],p+Vector2(70,21),19)
		_text(("+" if progress_report.resources[RES[i]]>=0 else "") + _amount(progress_report.resources[RES[i]]),p+Vector2(70,51),25,GOLD)
	_text("制造 %d 辆 · 改装 %d 辆 · 修复 %d 辆" % [progress_report.produced,progress_report.refitted,progress_report.repaired],Vector2(65,651),22,GREEN)
	var capped: Array[String]=[]
	for r in progress_report.get("capacityLimited",[]): capped.append(catalog.resourceNames[r])
	_text("满仓影响："+("、".join(capped) if not capped.is_empty() else "无"),Vector2(65,689),17,MUTED)
	_panel(Rect2(809,249,751,469))
	_text("建设 %d 项 · 研究 %d 项" % [progress_report.buildings.size(),progress_report.research.size()],Vector2(832,286),23,TEXT,true)
	var rows = []
	for item in progress_report.buildings: rows.append(catalog.buildingNames.get(item.id,info.facilities.get(item.id,{}).get("name",item.id)) + " → Lv.%d" % item.to)
	for item in progress_report.research: rows.append(catalog.techNames[item.id]+" → Lv.%d" % item.to)
	for i in range(mini(4,rows.size())): _fit_text(rows[i],Vector2(834,329+i*29),693,19,GREEN)
	if rows.is_empty():
		_text("这次没有建筑或科技升级完成",Vector2(834,333),19,MUTED)
		_text("生产交付见左侧；未完成作业继续计时。",Vector2(834,369),17,MUTED)
	if rows.size()>4: _text("另有 %d 项完成 · 查看完整记录"%(rows.size()-4),Vector2(834,448),16,GOLD)
	_text("归队记录 %d 条 · 新交战 %d 场" % [progress_report.returns.size(),progress_report.battles.size()],Vector2(834,483),22,GOLD)
	for i in range(mini(2,progress_report.returns.size())):
		var entry=progress_report.returns[i]
		var p=Vector2(832,498+i*61)
		_panel(Rect2(p,Vector2(704,56)),Color("192721"),LINE)
		_fit_text(entry.get("title",entry.targetId)+" · "+("已入库" if entry.outcome=="returned" else "部队全损")+" · 生还 %d"%entry.survivors,p+Vector2(12,23),680,17,TEXT)
		var losses=entry.get("losses")
		_fit_text("入库 "+_cost_text(entry.get("stored",entry.cargo))+" · 丢弃 "+_amount(_wallet_total(entry.get("discarded",{})))+(" · 本次待修 %d / 永久损失 %d"%[losses.repairable,losses.destroyed] if losses!=null else " · 战损详见对应战报"),p+Vector2(12,46),680,15,GOLD)
		_hit("returnReceipt:return:"+entry.marchId,Rect2(p,Vector2(704,56)),"return:"+entry.marchId)
	if progress_report.returns.is_empty(): _text("本次休整没有远征归队",Vector2(834,530),18,MUTED)
	for i in range(mini(2,progress_report.battles.size())):
		var b = progress_report.battles[i]
		_button("reportSummary:"+b.id,("胜利 · " if b.winner==0 else "失利 · ")+b.title,Rect2(831,630+i*41,705,34),b.id)
	if progress_report.battles.is_empty(): _fit_text("归队卡中的战损为该次出征历史值；当前待修数量见维修车间。",Vector2(834,681),693,16,MUTED)
	_button("nav:inventory","查看入库",Rect2(40,755,270,48),"inventory")
	_button("nav:queues","作业队列",Rect2(332,755,270,48),"queues")
	_button("expeditionHistory","归队明细",Rect2(624,755,250,48))
	_button("progressDetails","完整记录",Rect2(892,755,250,48))
	_button("nav:base","返回基地",Rect2(1160,755,400,48),"base",true)

func _expedition_history():
	var lines: Array[String] = ["实际归队记录（新版本起保留最近 400 条档案）", ""]
	for entry in s.get("expeditionLog",[]):
		var site = {}
		for v in s.world:
			if v.id == entry.targetId: site = v
		lines.append("%s [%d,%d] · %s · 生还 %d" % [site.get("name",entry.targetId),site.get("x",0),site.get("y",0),"已入库" if entry.outcome=="returned" else "全损",entry.survivors])
		var battle_found = false
		for r in s.reports:
			if r.get("marchId","")==entry.marchId:
				var repairable = 0
				var destroyed = 0
				for loss in r.casualties:
					repairable += loss.repairable
					destroyed += loss.destroyed
				lines.append("本次战损：待修 %d / 永久损失 %d（为当时结算，不代表当前维修库存）" % [repairable,destroyed])
				battle_found = true
				break
		if not battle_found: lines.append("无对应战报：无战斗或战报已超出保留范围。")
		lines.append(_cost_text(entry.cargo) + "\n")
	_details("远征归队与入库", "\n".join(lines))

func _upgrade_benefits(id):
	var level = int(s.buildings.get(id, info.facilities.get(id,{}).get("level",0)))
	var full = level >= int(catalog.MAX_LEVEL)
	var lines: Array[String] = ["已达120级 · 当前能力" if full else "当前 Lv.%d → Lv.%d / 120" % [level,level+1]]
	if id in ["factory","factory2","refit"]:
		for u in catalog.unitList:
			if u.classId == "tank" and (id!="refit" or u.tier>1): lines.append("%d 级：解锁第 %d 阶四兵种%s" % [u.unlock.factoryLevel,u.tier,"（需要副本核心）" if u.tier>=6 else ""])
		var q=info.facilities[id].upgrade
		lines.append("本厂效率 +%.2f%% → +%.2f%%；1级0%%至120级100%%，连续提升可变工序效率，与科研和VIP加速相加。" % [q.speedPercent,q.nextSpeedPercent])
		lines.append("两座制造厂各一条工作线，改装厂独立；升级效率不增加并行工作线。任一制造工厂满足等级即可进入核心主线。")
		lines.append("改装需改装厂与至少一座制造厂同时满足目标兵阶等级。七阶60级开放；旧车辆与已支付订单保留。核心主线36 / 48 / 54 / 60级逐步开放，旧已通关关卡可重打。")
	elif id == "hq": lines.append("其他建筑可升至指挥中心等级，最高120；13级开放第二制造厂与改装厂，21级起每日补给额外1技能点。")
	elif id == "warehouse":
		var q=info.buildingBenefits[id]
		lines.append("每种资源自产容量 %s → %s，已计入科技与VIP。采集归队超额丢弃，战役奖励与据点战利品可超仓。" % [_amount(q.capacity),_amount(q.nextCapacity)])
		lines.append("仓储保护比例 %.2f%% → %.2f%%；每项保护额度 %s → %s。"%[info.protection.bps/100.0,info.protection.nextBps/100.0,_amount(info.protection.limit),_amount(floor(q.nextCapacity*info.protection.nextBps/10000))])
	elif id == "lab": lines.append("允许科技研究至科研中心等级，最高120；所有前置依赖仍须满足。")
	else:
		var q=info.buildingBenefits[id]
		lines.append("本资源每小时产量 %s → %s，已计入当前经济科技。" % [_amount(q.rate),_amount(q.nextRate)])
	lines.append("1—120级统一设计产量、成本、时间与仓储。升级至101—120级时，实际工作时长按项目约12小时至5天；已计科技与VIP，旧订单保留原快照。")
	if full: lines.append("下一目标："+info.progression.next.title+"\n"+info.progression.next.condition)
	return "\n\n".join(lines)

func _refit_details():
	var q = _factory_quote()
	if q.sourceUnitId == "":
		toast_message("选择 II 阶以上战车后查看改装对比")
		return
	var a=info.unitStats[q.sourceUnitId]
	var b=info.unitStats[_unit_id()]
	_details("改装计划 · 原车 → 目标", "%s ×%d → %s ×%d\n\n单车攻击 %d → %d\n单车生命 %d → %d\n单车载重 %d → %d\n\n总资源：%s\n核心：%s\n预计完成：%s\n\n原车从待命库存投入，已出征和待修车辆不可改装；取消返还未完成部分。" % [catalog.units[q.sourceUnitId].name,quantity,catalog.units[_unit_id()].name,quantity,a.attack,b.attack,a.hp,b.hp,a.load,b.load,_cost_text(q.unitCost,quantity),catalog.coreNames[q.coreCost.id]+" ×%d"%quantity if q.has("coreCost") else "无需核心",_eta(q.waitMs+_effective_time(q.duration*quantity))])

func _battle_advice():
	var lines: Array[String] = []
	for hint in report.get("summary",{}).get("feedback",[]): lines.append(hint)
	lines.append("\n建议路线：调整编队 → 补兵 / 维修 → 军事科研 → 重新挑战。\n伤害明细以本场原始快照为准，不受当前科技改变影响。")
	_details("战后建议", "\n\n".join(lines))

func _step_action():
	if report.is_empty() or _battle_done(): return
	battle_paused = true
	var speed = battle_speed
	battle_speed = 1
	var action = last_hit if pending_hit else report.events[battle_index] if battle_index < report.events.size() else last_hit
	for i in range(1000):
		_battle_step(0.025)
		if not pending_hit and battle_index > 0 and (battle_index >= report.events.size() or not _same_turn(report.events[battle_index], action)): break
	if battle_index>=report.events.size() and not pending_hit: _battle_step(2)
	battle_speed = speed

func _same_turn(a,b):
	if report.get("ruleset","") in ["classic-combat-v0.14","classic-combat-v0.20","classic-combat-v0.22","classic-combat-v0.24.3","classic-combat-v0.26","classic-combat-v0.31","classic-combat-v0.37"] and a.has("exchange") and b.has("exchange"):
		return a.round==b.round and a.exchange==b.exchange and a.side==b.side and a.from==b.from
	return _same_battle_action(a,b)


func _reserve_entries():
	var entries = catalog.unitList.filter(func(u):
		var matching_stock = reserve_filter == "all" or (reserve_filter == "owned" and s.available[u.unitId] > 0) or (reserve_filter == "damaged" and s.damaged[u.unitId] > 0)
		return (reserve_class == "all" or u.classId == reserve_class) and (reserve_tier == 0 or u.tier == reserve_tier) and matching_stock)
	if reserve_sort: entries.sort_custom(func(a,b): return s.available[a.unitId]>s.available[b.unitId])
	return entries

func _pattern_name(cls):
	return {"tank":"逐列前排优先 · 1—3发","tank_destroyer":"对列首个目标","spg":"对列一至两发","rocket":"六阵位固定六发"}[cls]

func _counter_label(cls):
	var names: Array[String] = []
	for row in catalog.rules.matchup:
		if row.attackerClass == cls and row.multiplierBps > 10000: names.append(catalog.classNames[row.defenderClass]+" +%d%%"%int((row.multiplierBps-10000)/100))
	return "克制 " + "/".join(names) if not names.is_empty() else "群体覆盖"

func _draw_replacement(rect):
	_panel(rect,Color("17251f"),LINE)
	var a=draft[selected_slot]
	var candidate=compare_unit if compare_unit!="" else (a.unitId if a!=null else "tank_t1")
	var st=info.unitStats[candidate]
	var n=mini(info.leadership,_free_for_slot(candidate))
	var old_hp=0 if a==null else info.unitStats[a.unitId].hp*a.count
	var old_attack=0 if a==null else info.unitStats[a.unitId].attack*a.count
	var selecting=compare_unit==""
	_fit_text("阵位 %d · 当前配置"%[selected_slot+1] if selecting else "替换预览 · 数量 %d → %d"%[0 if a==null else a.count,n],rect.position+Vector2(16,30),580,21,GOLD,true)
	_fit_text((catalog.units[a.unitId].name+" ×%d"%a.count if a!=null else "空阵位 · 从上方库存选择车辆") if selecting else (catalog.units[a.unitId].name if a!=null else "空阵位")+" → "+catalog.units[candidate].name,rect.position+Vector2(16,63),580,18,TEXT)
	_fit_text("总生命 "+_amount(old_hp)+" · 火力 "+_amount(old_attack) if selecting else "总生命 %s → %s (%s%s)"%[_amount(old_hp),_amount(st.hp*n),"+" if st.hp*n>=old_hp else "",_amount(st.hp*n-old_hp)],rect.position+Vector2(16,94),580,18,GREEN)
	_fit_text("选中候选车后预览变化；部署后仍可调整数量。" if selecting else "当前加成火力 %s → %s · 载重 %s"%[_amount(old_attack),_amount(st.attack*n),_amount(st.load*n)],rect.position+Vector2(16,121),580,18,GOLD)
	_fit_text(_pattern_name(catalog.units[candidate].classId)+" · "+_counter_label(catalog.units[candidate].classId)+(" · 承伤" if catalog.units[candidate].classId=="tank" else " · 后排保护火力"),rect.position+Vector2(16,149),580,15,MUTED)
	_button("assign:"+candidate,"请先选择车辆" if selecting and a==null else "无可分配库存" if n==0 else "部署 %d 辆"%n,Rect2(rect.position+Vector2(16,161),Vector2(180,34)),candidate,true,n>0 and (not selecting or a!=null))
	_button("formationCompare","属性与库存",Rect2(rect.position+Vector2(207,161),Vector2(182,34)),candidate)
	_button("nav:doctrine","攻击图解",Rect2(rect.position+Vector2(401,161),Vector2(198,34)),"doctrine")

func _compare_details(id):
	var lines: Array[String] = [catalog.units[id].name + " · " + _pattern_name(catalog.units[id].classId), "已包含科技和指挥官技能，实战还受数量、克制和光环影响。", ""]
	var st=info.unitStats[id]
	var base=catalog.units[id]
	lines.append("基础：攻击 %d / 生命 %d / 防御 %d / 单机运输载重 %d"%[base.attack,base.hp,base.defense,st.baseLoad])
	lines.append("当前加成：火控/弹道攻击 +%d%%，战术指挥攻击 +%d%%；装甲科技生命 +%d%%；声望另加攻击/生命各 +%.1f%%；运输科技 ×%.2f"%[s.tech.attack*5+s.tech.ballistics*2,s.commander.attackSkill*2,s.tech.hp*5+s.tech.armorPlating*3,info.prestige.bonusBps/100.0,st.load/float(st.baseLoad)])
	lines.append("命中值 %.1f%% / 闪避 +%.1f%% / 暴击 %.1f%% / 暴击额外 +%.1f%%\n装甲抗暴 %.1f%% / 车辆防御 %d（基础%d，反应装甲+%d%%） / 比例减伤 %.2f%%"%[95+st.accuracy/100.0,st.evasion/100.0,10+st.crit/100.0,(st.critMultiplierBps-10000)/100.0,st.armor/100.0,st.defense,st.baseDefense,s.tech.armorPlating*2,_damage_reduction(st)])
	lines.append("历史属性只在对应战报快照内查看；本页为当前有效属性。")
	lines.append("前排适配：%s；后排适配：保护主炮输出，仍受纵列 / 全体攻击"%["高生命承伤" if base.classId=="tank" else "注意较低生命与敌方克制"])
	lines.append("单车攻击 %d / 生命 %d / 载重 %d\n指挥官先手 %d / 二次开火 %d"%[st.attack,st.hp,st.load,info.commanderStats.initiative,info.commanderStats.extraFire])
	for item in info.inventory:
		if item.id==id:
			var assigned=0
			for slot in draft:
				if slot!=null and slot.unitId==id: assigned+=slot.count
			lines.append("\n现存总量 %d；其中待命 %d（当前编队拟使用 %d）、出征 %d、维修中 %d、待修 %d、改装投入 %d。\n生产中的新车 %d 未计入现存总量。"%[item.quantity,item.available,assigned,item.marching,item.repairing,item.damaged,item.refitting,item.producing])
	for row in catalog.rules.matchup:
		if row.attackerClass==catalog.units[id].classId: lines.append("对 "+catalog.classNames[row.defenderClass]+" ×%.2f"%(row.multiplierBps/10000.0))
	_details("编队装备档案", "\n".join(lines))

func _draw_doctrine():
	_title("六格攻击图解", "FIELD MANUAL / TARGET SELECTION")
	_text("前排 1/2/3，后排 4/5/6。示例：我方阵位 2（或5），正对敌方第2列。",Vector2(43,215),22,GOLD)
	for c in range(4):
		var p=Vector2(40+c*385,244)
		_panel(Rect2(p,Vector2(365,482)),Color("14211d"),LINE)
		_text(catalog.classNames[CLASSES[c]],p+Vector2(20,38),27,TEXT,true)
		_text(_pattern_name(CLASSES[c]),p+Vector2(20,73),21,GOLD)
		for mode in range(3 if c==0 else 2):
			var row_y=105+mode*108 if c==0 else 115+mode*175
			var occupied=[[1,2,3,4,5,6],[1,3,5],[1,3,4,6]][mode] if c==0 else ([1,2,3,4,5,6] if mode==0 else [4,5,6])
			var targets=[[1,2,3],[1,5,3],[1,3]][mode] if c==0 else ([[1,2,3],[2],[2,5],[1,2,3,4,5,6]][c] if mode==0 else [[4,5,6],[5],[5],[1,2,3,4,5,6]][c])
			_text(["三列有车 · 3发","前1/3、后5 · 3发","第2列全空 · 2发"][mode] if c==0 else ("前排完整" if mode==0 else "前排清空 → 转向后排"),p+Vector2(20,row_y),17,MUTED)
			for slot in range(1,7):
				var q=p+Vector2(25+(slot-1)%3*107,row_y+12+int((slot-1)/3.0)*(31 if c==0 else 51))
				_panel(Rect2(q,Vector2(92,28 if c==0 else 42)),Color("526043") if slot in targets else Color("182420"),GOLD if slot in targets else LINE)
				_text(str(slot) if slot in occupied else "空",q+Vector2(33,21 if c==0 else 28),18 if c==0 else 20,TEXT if slot in targets else MUTED)
		if c==0: _text("每列一发，最多3发，不打地面",p+Vector2(20,411),16,GOLD)
		_text(_counter_label(CLASSES[c]),p+Vector2(20,442),18,GREEN)
		var weak: Array[String]=[]
		for row in catalog.rules.matchup:
			if row.attackerClass==CLASSES[c] and row.multiplierBps<10000: weak.append("对"+catalog.classNames[row.defenderClass]+" %d%%"%int((row.multiplierBps-10000)/100))
		_text("；".join(weak) if not weak.is_empty() else "其余关系：基础伤害",p+Vector2(20,470),16,MUTED)
	_text("坦克每列只打一组，整列空则跳过；仅火箭固定6发，空位打地面。火炮/歼击车整列空才转邻列。",Vector2(43,765),20,TEXT)
	_button("nav:army","返回编队",Rect2(1250,774,310,46),"deployment" if not deployment.is_empty() else "army",true)
	_button("counterDetails","查看完整倍率 / 团队光环",Rect2(40,794,550,32))

func _begin_world_deployment(mission):
	if not deployment.is_empty() or _command_pending(): return
	var target=_site()
	var intel=s.intel.get(target.id)
	deployment_backup={"draft":draft.duplicate(true),"dirty":dirty}
	deployment={"command":{"type":"march","targetId":target.id,"mission":mission,"training":false},"title":target.name+" [%d,%d]"%[target.x,target.y],"enemy":intel.guards.duplicate(true) if intel!=null else [null,null,null,null,null,null],"unknown":intel==null,"stale":intel!=null and s.now-intel.at>=info.worldInterval}
	deployment.guardTech=int(target.level/2) if intel!=null and target.get("economyVersion",0)>=2 else 0
	deployment.attributes=_world_enemy_attributes(target.id)
	draft=info.usable.duplicate(true)
	dirty=true
	deployment_retry={}
	deployment_enemy=false
	reserve_page=0
	screen="deployment"
	focus_id=""
	if mission=="gather": request({"op":"tick"})

func _map_matches(site):
	if map_resource=="npc" and site.kind!="npc": return false
	if map_resource not in ["all","npc"] and (site.kind!="mine" or site.resource!=map_resource): return false
	if map_level>0 and (site.level<1+(map_level-1)*20 or site.level>map_level*20): return false
	var intel=s.intel.get(site.id)
	if map_intel=="known" and intel==null: return false
	if map_intel=="unknown" and intel!=null: return false
	if map_intel=="guarded" and (intel==null or not intel.guards.any(func(st): return st!=null and st.count>0)): return false
	return true

func _battle_environment():
	return battle_environment

func _resolve_battle_environment():
	var title = report.get("title", "")
	if report.get("target",{}).get("type","")=="dungeon":
		for d in catalog.dungeons:
			if d.id==report.target.dungeonId: return "ground_"+d.theme
	if report.get("mode") == "dungeon" or "试验" in title or "试炼" in title or "核心" in title: return "ground_proving"
	if "油" in title: return "ground_oilfield"
	if "堡" in title or "防线" in title or "阵地" in title or "封锁" in title: return "ground_fortress"
	if "基地" in title or "钢铁" in title or "装甲集群" in title: return "ground_industrial"
	return "battle_terrain"

func _draw_environment_border():
	var env=_battle_environment()
	for i in range(18):
		var alpha=0.24*(1.0-i/18.0)
		draw_rect(Rect2(i*2,89,2,750),Color(0.02,0.04,0.03,alpha))
		draw_rect(Rect2(1598-i*2,89,2,750),Color(0.02,0.04,0.03,alpha))
	if env!="battle_terrain":
		for side in range(2):
			var x=0 if side==0 else 1588
			draw_rect(Rect2(x,89,12,749),Color("26302c"))
			for i in range(16): draw_line(Vector2(x,100+i*48),Vector2(x+12,112+i*48),GOLD.darkened(0.5),5)
		var title={"ground_industrial":"工业基地", "ground_oilfield":"油田地带", "ground_fortress":"要塞防区", "ground_proving":"装甲试验场"}[env]
		_panel(Rect2(1325,99,242,40),Color("1b2721"),LINE)
		_text(title,Vector2(1344,126),18,GOLD)

func _v12_qa(out):
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v11-save.json"))})
	await _settled()
	# Independent popup scroll state, including reused AcceptDialog layout.
	var long_text="摘要\n"+"军事说明行\n".repeat(100)
	_details("甲",long_text)
	await get_tree().process_frame
	details_text.scroll_vertical=45
	await get_tree().process_frame
	_details("乙","新内容摘要\n短说明")
	await get_tree().process_frame
	await get_tree().process_frame
	if details_text.scroll_vertical!=0:
		print("V12_FAILED: popup scroll leak")
		return false
	_details("甲",long_text)
	await get_tree().process_frame
	await get_tree().process_frame
	if details_text.scroll_vertical<30:
		print("V12_FAILED: content scroll not restored")
		return false
	details_dialog.hide()
	reserve_class="spg"
	reserve_tier=7
	reserve_filter="all"
	if _reserve_entries().size()!=1 or _reserve_entries()[0].unitId!="spg_t7": return false
	reserve_class="all"
	reserve_tier=0
	reserve_filter="owned"
	draft=info.suggestedFormation.duplicate(true)
	dirty=true
	compare_unit="tank_t7"
	var snapshot=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v12-battle.json")))
	open_report(snapshot)
	battle_paused=true
	_step_action()
	if not battle_paused or battle_index<=0 or pending_hit:
		print("V12_FAILED: next action boundary")
		return false
	var first_id=last_hit.get("action",0)
	if battle_index<report.events.size() and report.events[battle_index].get("action",-1)==first_id: return false
	var original_size=get_window().size
	var sizes=[Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]
	var captures=[]
	for size in sizes:
		get_window().size=size
		await get_tree().create_timer(0.15).timeout
		var suffix="%dx%d"%[size.x,size.y]
		for page in ["army","world","research","settings","inventory"]:
			screen=page
			if page=="inventory": inventory_category="cores"
			await _qa_capture(out,"v12-"+page+"-"+suffix)
			size=get_window().size
			captures.append({"page":page,"window":[size.x,size.y]})
		open_report(snapshot)
		battle_paused=true
		_step_action()
		await _qa_capture(out,"v12-battle-"+suffix)
		for side in range(2):
			for st in battle_armies[side]:
				if st.totalHp<=0: continue
				var pose=_battle_pose(st.unitId,side,st.slot)
				var meta=battle_sprite_meta[pose.texture]
				var bounds=Rect2(pose.position-pose.pivot*pose.scale,Vector2(meta.rect[2],meta.rect[3])*pose.scale)
				if not Rect2(0,89,1600,750).encloses(bounds):
					print("V12_FAILED: vehicle outside battlefield",bounds)
					return false
		for rect in battle_labels:
			if not Rect2(0,89,1600,750).encloses(rect):
				print("V12_FAILED: label outside battlefield",rect)
				return false
		for i in range(battle_labels.size()):
			for j in range(i):
				if battle_labels[i].intersects(battle_labels[j]):
					print("V12_FAILED: labels overlap")
					return false
		_action("battleSkip")
		await _qa_capture(out,"v12-settlement-"+suffix)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.1
	screen="army"
	await _qa_capture(out,"v12-large-type")
	ui_scale=1.0
	_details("野战指挥台 / 操作说明","Tab 选择 · Enter 执行\n\n不同文档保留独立阅读位置。\n\n所有入库变化自动同步，不需要重新打开页面。")
	await _qa_capture(out,"v12-themed-dialog")
	details_dialog.hide()
	screen="factory"
	production_mode="refit"
	tier=7
	selected_class=0
	_set_quantity(10)
	await _qa_capture(out,"v12-refit-comparison")
	production_mode="produce"
	tier=1
	screen="settings"
	settings_advanced=true
	await _qa_capture(out,"v12-advanced-settings")
	settings_advanced=false
	screen="doctrine"
	await _qa_capture(out,"v12-attack-patterns")
	for title in ["装甲集群","燃烧油田","钢铁堡垒","装甲试验场"]:
		open_report(snapshot.duplicate(true))
		report.title=title
		battle_paused=true
		_battle_step(2)
		await _qa_capture(out,"v12-scene-"+_battle_environment())
	# Unknown world intel stays unknown at preflight, then cancelling restores the draft.
	_navigate("world")
	selected_site=s.world[0].id
	_begin_world_deployment("gather" if _site().kind=="mine" else "raid")
	if not deployment.unknown or deployment.enemy.any(func(st):return st!=null): return false
	deployment_enemy=true
	await _qa_capture(out,"v12-world-unknown")
	_action("deploymentCancel")
	if screen!="world": return false
	_begin_deployment({"type":"battle","stage":11,"training":false})
	deployment_enemy=true
	await _qa_capture(out,"v12-known-enemy")
	_action("deploymentCancel")
	# Production completes while the factory remains open; derived views share the response.
	screen="factory"
	var before=s.available.tank_t1
	command({"type":"produce","unitId":"tank_t1","count":2})
	await _settled()
	command({"type":"rest","minutes":60})
	await _settled()
	if progress_report.is_empty() or s.available.tank_t1!=before+2: return false
	for item in info.inventory:
		if item.id=="tank_t1" and item.available!=s.available.tank_t1: return false
	await _qa_capture(out,"v12-rest-report")
	get_window().size=original_size
	FileAccess.open(out.path_join("v12-regression.json"),FileAccess.WRITE).store_string(JSON.stringify({"scroll_isolation":"pass","filters":"pass","next_complete_action":"pass","world_unknown_cancel":"pass","stock_projection_sync":"pass","rest_summary":"pass","label_bounds_overlap":"pass","captures":captures},"  "))
	return true

func _progress_details():
	var lines: Array[String] = ["休整 "+_time(progress_report.elapsed),"资源净变化："]
	for r in RES: lines.append(catalog.resourceNames[r]+" %+d"%progress_report.resources[r])
	lines.append("\n制造 %d / 改装 %d / 修复 %d"%[progress_report.produced,progress_report.refitted,progress_report.repaired])
	for item in progress_report.buildings: lines.append(catalog.buildingNames.get(item.id,info.facilities.get(item.id,{}).get("name",item.id))+" %d → %d"%[item.from,item.to])
	for item in progress_report.research: lines.append(catalog.techNames[item.id]+" %d → %d"%[item.from,item.to])
	for entry in progress_report.returns: lines.append("\n"+entry.marchId+" · 生还 %d · "%entry.survivors+"入库 "+_cost_text(entry.get("stored",entry.cargo))+" / 丢弃 "+_cost_text(entry.get("discarded",{})))
	lines.append("\n实际自产入库："+_cost_text(progress_report.get("generated",{})))
	for b in progress_report.battles: lines.append(("胜利 · " if b.winner==0 else "失利 · ")+b.title+" · 待修 %d / 永损 %d"%[b.get("repairable",0),b.get("destroyed",0)])
	_details("完整休整记录","\n".join(lines))

func _snapshot_reports():
	# Freeze list order until refresh, not the nested reward and casualty data.
	report_rows.clear()
	for row in info.archive: report_rows.append({"id":row.id})

func _filtered_reports(current_by_id=null):
	var rows=[]
	if current_by_id==null:
		current_by_id={}
		for current in info.archive: current_by_id[current.id]=current
	for saved in report_rows:
		var r=current_by_id.get(saved.id)
		if r==null: continue
		if report_type=="receipts":
			if not r.receipt: continue
		elif report_type!="all" and r.category!=report_type: continue
		if report_result=="win" and r.winner!=0: continue
		if report_result=="loss" and r.winner==0: continue
		rows.append(r)
	return rows

func _rest_preview_text():
	var p=rest_preview
	var limits: Array[String]=[]
	for r in p.capacityLimited: limits.append(catalog.resourceNames[r])
	var income: Array[String]=[]
	for r in RES:
		if p.generated.get(r,0)>0: income.append(catalog.resourceNames[r]+" "+_amount(p.generated[r]))
	var income_text="，".join(income.slice(0,3)) if not income.is_empty() else "0"
	if income.size()>3: income_text+="\n"+"，".join(income.slice(3))
	return "休整 %d 小时？\n\n预计完成：建设 %d 项 / 科研 %d 项\n制造 %d 辆 / 改装 %d 辆 / 维修 %d 辆\n预计自产入库：%s\n满仓限制：%s\n在途 %d 队，仍按规则交战、采集和返城。\n\n%s"%[int(p.minutes/60),p.buildings.size(),p.research.size(),p.produced,p.refitted,p.repaired,income_text,"、".join(limits) if not limits.is_empty() else "无",p.expeditions.size(),p.note.replace("；","；\n").replace("。确认","。\n确认")]

func _show_core_budget(p):
	var lines: Array[String]=[catalog.units[p.unitId].name+" ×%d 新造 / 改装计划"%p.count,"核心：持有 %d / 需要 %d / 缺少 %d"%[p.owned,p.count,p.needed],"来源："+p.dungeonName,"首通 %d；重复 %d—%d，随机等概率整数。"%[p.drop.first,p.drop.min,p.drop.max],"按均值估算约 %d 场；最快 %d 场；%s。"%[p.victories,p.victoriesMin,"最慢无有限保证" if p.victoriesMax==null else "最慢 %d 场"%p.victoriesMax],p.dungeonBlock,"不计前置关卡、失败补兵、战损与后续等级变化；均值估算不是保证次数。"]
	for kind in ["manufacture","refit"]:
		var q=p[kind]
		lines.append("\n"+("制造新车" if kind=="manufacture" else "原车改装")+" · "+info.facilities[q.facility].name)
		lines.append("资源："+_cost_text(q.cost))
		lines.append("本批工作时间："+_eta(_effective_time(q.duration))+"（不含队列等待）")
		if q.source!="": lines.append("原车：%s ×%d，缺少 %d；需另行补齐，未计入上述成本。"%[catalog.units[q.source].name,q.sourceCount,q.sourceShortage])
		if q.block!="": lines.append(q.block)
	lines.append("\n优先计算当前已开放的最高产出同车系关卡。可在工厂切换车系、阶级和数量后重新查看。")
	_details("高阶成长成本", "\n".join(lines))

func _draw_objectives():
	_title("成长计划与精英荣誉","PROGRESSION / FIELD OBJECTIVES")
	for i in range(info.progression.cards.size()):
		var c=info.progression.cards[i]
		var p=Vector2(40+(i%2)*492,211+int(i/2.0)*169)
		_panel(Rect2(p,Vector2(473,153)),Color("17251f"),GREEN if c.current>=c.total else LINE)
		_text(c.title,p+Vector2(18,32),23,TEXT,true)
		_text("%d / %d"%[c.current,c.total]+(" · 完成" if c.current>=c.total else " · 进行中"),p+Vector2(18,65),20,GOLD)
		_text(c.purpose,p+Vector2(18,95),16,MUTED)
		_button("nav:goal"+c.id,"前往"+{"campaign":"战役 / 副本","industry":"工业区","army":"编队","research":"科研"}[c.page],Rect2(p+Vector2(18,109),Vector2(436,32)),c.page)
	for i in range(info.progression.honors.size()):
		var h=info.progression.honors[i]
		var p=Vector2(1040,211+i*101)
		_panel(Rect2(p,Vector2(520,91)),Color("17251f"),GREEN if h.done else LINE)
		_text(h.title,p+Vector2(15,28),22,GREEN if h.done else GOLD,true)
		_text("已记录永久荣誉" if h.done else "正式精英胜利 · "+("损失 ≤5%" if h.id=="low-loss" else "只使用指定车系"),p+Vector2(15,57),15,MUTED)
		_button("challenge","查看挑战",Rect2(p+Vector2(352,51),Vector2(151,28)),h.dungeonId)
	_text("荣誉随存档保存；挑战使用现有副本，奖励沿用首胜 / 重复规则，不额外发放物资。",Vector2(43,757),18,MUTED)
	_button("fullBudget","当前车系 · 六格 VII 阶成本计划",Rect2(40,781,580,42),null,true)
	_button("nav:factory","前往制造 / 切换计划车系",Rect2(650,781,490,42),"factory")
	_button("nav:base","返回基地",Rect2(1170,781,390,42),"base")

func _draw_presets():
	_title("编队预设管理","FORMATION / SAVED PLANS")
	_text("最多 5 个；新建保存已保存编队，加载不扣兵，覆盖和删除需要确认。",Vector2(43,215),19,GOLD)
	for i in range(s.presets.size()):
		var p=Vector2(40,239+i*104)
		_panel(Rect2(p,Vector2(1520,91)))
		_text(s.presets[i].name,p+Vector2(20,34),24,TEXT,true)
		var count=0
		var occupied=0
		for st in s.presets[i].formation:
			if st!=null:
				count+=st.count
				occupied+=1
		_text("原方案 %d 辆 · 当前可用 %d 辆 · %d / 6 阵位"%[count,info.presetLoads[i].loaded,occupied],p+Vector2(20,67),17,GOLD if info.presetLoads[i].shortage>0 else MUTED)
		for j in range(4):
			_button("presetLoad:"+str(i) if j==0 else ["","presetRename","presetReplace","presetDelete"][j],["加载","重命名","覆盖","删除"][j],Rect2(p+Vector2(730+j*194,24),Vector2(180,43)),i,j==0)
	_button("presetSave","新建预设",Rect2(40,783,380,42))
	_button("nav:army","返回编队",Rect2(1190,783,370,42),"army",true)

func _draw_intel():
	var site=_site()
	var intel=s.intel.get(site.id)
	var stale=intel!=null and s.now-intel.at>=info.worldInterval
	_title("侦察档案 · "+site.name,"FIELD INTELLIGENCE / SIX POSITIONS")
	_panel(Rect2(40,199,1520,63),Color("2c231b") if stale else Color("17261f"),GOLD if stale else LINE)
	var status="未知 · 先侦察才能判断守军，未知不代表空阵" if intel==null else ("情报已过期 · 建议重新侦察" if stale else "已侦察 · 以下为当时守军快照")
	_fit_text(status,Vector2(61,226),1060,21,GOLD if stale or intel==null else GREEN,true)
	var age="尚无侦察记录" if intel==null else "采集于 "+_time(s.now-intel.at)+" 前"
	_text("坐标 [%d,%d] · 地区 Lv.%d · "%[site.x,site.y,site.level]+age,Vector2(62,250),16,MUTED)
	var q=info.marchQuotes[site.id]
	_button("scout",("重新侦察" if intel!=null else "侦察")+" · %s 水晶"%_amount(q.scoutCost),Rect2(1190,211,349,39),null,true,s.wallet.crystal>=q.scoutCost and not _command_pending())
	var stats=info.knownGuardStats.get(site.id,[])
	for i in range(6):
		var p=Vector2(40+(i%3)*514,284+int(i/3.0)*225)
		_panel(Rect2(p,Vector2(492,207)),Color("17201f"),LINE)
		_text("%02d · %s"%[i+1,"前排" if i<3 else "后排"],p+Vector2(16,30),18,GOLD,true)
		var unit=null if intel==null else intel.guards[i]
		if unit==null:
			_text("?" if intel==null else "—",p+Vector2(215,104),38,MUTED)
			_text("兵种与数量未知" if intel==null else "侦察时无驻守部队",p+Vector2(141,151),20,MUTED)
			continue
		var u=catalog.units[unit.unitId]
		_fit_text(u.name,p+Vector2(136,32),338,23,TEXT,true)
		_image(unit.unitId,Rect2(p+Vector2(12,44),Vector2(129,99)))
		_text("×%d 辆 · 第%d阶"%[unit.count,u.tier],p+Vector2(155,65),22,GOLD,true)
		var matched=stats.filter(func(st):return st.slot==i+1)
		if not matched.is_empty():
			var st=matched[0]
			_fit_text("攻 %s · 生命 %s · 防御 %s"%[_amount(int(st.attack*st.attackBonus/10000)),_amount(st.hp),_amount(_flat_defense(st))],p+Vector2(155,95),320,17,TEXT)
			_fit_text("攻击 +%.1f%% · 生命 +%.1f%%"%[(st.get("attackBonus",10000)-10000)/100.0,(float(st.hp)/u.hp-1)*100],p+Vector2(155,124),320,16,GOLD)
		_fit_text(_pattern_name(u.classId),p+Vector2(17,166),461,17,GOLD)
		_fit_text(_counter_label(u.classId),p+Vector2(17,193),461,16,MUTED)
	_fit_text("地区守军科技 %d 级 · 克制、光环与实际出战数量共同影响战果"%int(site.level/2) if intel!=null and site.get("economyVersion",0)>=2 else "侦察档案只展示已获得的情报；敌军可能在之后恢复或发生变化。",Vector2(45,757),1505,17,MUTED)
	_button("intelText","完整属性档案",Rect2(40,786,240,42))
	_button("enemyAttributes","敌军加成属性",Rect2(290,786,240,42),_world_enemy_attributes(site.id))
	_button("nav:army","调整下一队编队",Rect2(540,786,300,42),"army")
	_button("gather" if site.kind=="mine" else "raid","检查编队并出征",Rect2(1130,786,430,42),null,true,s.marches.size()<info.vip.marches and q.load>0 and not _command_pending())

func _scout_details():
	var intel=s.intel.get(selected_site)
	if intel==null:
		_details("侦察档案","守军未知。先侦察才能查看阵位与兵种；未知不等于无守军。")
		return
	var lines: Array[String]=["情报已过期，建议重新侦察。" if s.now-intel.at>=info.worldInterval else "已侦察；仅代表当时状态。",_site().name+" · "+_time(s.now-intel.at)+" 前"]
	if _site().get("economyVersion",0)>=2: lines.append("地区 Lv.%d · 守军攻击/装甲/弹道/机动科技 %d 级"%[_site().level,int(_site().level/2)])
	for i in range(6):
		var st=intel.guards[i]
		lines.append("阵位 %d：%s"%[i+1,"空阵位" if st==null else catalog.units[st.unitId].name+" ×%d"%st.count])
		for actual in info.knownGuardStats.get(selected_site,[]):
			if actual.slot==i+1: lines.append("攻击 %s · 单车生命 %s"%[QuantityFormat.exact(int(actual.attack*actual.attackBonus/10000)),QuantityFormat.exact(actual.hp)])
	lines.append(_enemy_attribute_text(_world_enemy_attributes(selected_site)))
	if _site().kind=="npc":
		lines.append("仓储保护：只可掠夺保护额度以上的库存，并受本队实际载重限制；库存为侦察时快照。")
		for r in RES:
			if r=="gold": continue
			var protected_limit=info.siteProtection[selected_site][r].limit
			var held=intel.wallet.get(r,0)
			lines.append("%s：保护额度 %s / 侦察库存 %s / 可掠夺 %s"%[catalog.resourceNames[r],_amount(protected_limit),_amount(held),_amount(maxf(0,held-protected_limit))])
	_details("守军侦察档案","\n\n".join(lines))

func _formation_power(f, player_side):
	var total=0
	for st in f:
		if st!=null: total+=st.count*(info.power.units[st.unitId] if player_side else info.power.base[st.unitId])
	return int(total)

func _power_details():
	_details("战力计算与统计口径","当前出战编队：%d\n当前库存最大可编战力：%d\n当前成长条件六格满编上限：%d\n\n上限 = 当前已解锁或曾获得车型的最高单车战力 × 单格统率上限 × 6。不要求现在拥有足够车辆或核心，不预支尚未研究的科技。库存方案只用当前待命车辆，维修和出征车辆不可重复使用。\n\n同阶四车系白板单车使用相同基准分；伤害覆盖 × 命中 × 暴击 × 有效生命构成能力，按该车系自身白板归一化，再乘先手与连击增幅。装甲代表抗暴；生命装甲、命中、闪避、暴击率、暴击额外伤害、车辆防御、比例减伤均计入。攻击、生命、弹道、机动科技，以及指挥官攻击 / 先手 / 连击技能都影响战力。\n\n战力为战略比较指标，不是伤害或胜率。克制、目标数量、前后排与条件光环不强行折算成必胜分。历史战斗属性仍以该场快照为准。"%[_formation_power(draft,true),info.power.readyMax,info.power.ceiling])

func _counter_details():
	var lines: Array[String]=["伤害倍率：每次命中按攻击者 → 目标车系计算，与兵阶无关。"]
	for cls in CLASSES:
		lines.append("\n"+catalog.classNames[cls])
		for row in catalog.rules.matchup:
			if row.attackerClass==cls: lines.append("对 "+catalog.classNames[row.defenderClass]+"：%.2f 倍（%+d%%）"%[row.multiplierBps/10000.0,int((row.multiplierBps-10000)/100)])
	lines.append("\n团队光环每车系只取一次，存在存活该车系才生效：\n坦克：全队攻击 +5%；歼击车：全队暴击率 +5 个百分点；\n自行火炮：受到穿甲伤害 −10%；火箭车：受到火箭伤害 −10%。\n倍率与光环乘算；伤害还受科技、指挥官、暴击、命中和存活数量影响。")
	_details("兵种克制与光环", "\n".join(lines))

func _draw_command_training():
	_title("统率与战术指挥","OFFICER ACADEMY / COMMAND & TACTICS")
	var q=info.leadershipQuote
	_panel(Rect2(40,203,745,539),Color("15231e"),GOLD.darkened(0.5))
	_text("统率 Lv.%d · 持续培养"%s.commander.leadership,Vector2(66,249),31,TEXT,true)
	_fit_text("单格 %d → %d（+%d）· 当前六格 %d 辆"%[info.leadership,q.nextCapacity,q.capacityGain,info.leadership*6],Vector2(66,285),690,20,GOLD)
	_text("声望 Lv.%d · 统率不得超过声望等级"%info.prestigeLevel,Vector2(66,323),20,TEXT)
	_text("下一等级 %d · 每次成功率 %.2f%%"%[q.target,q.chance/100.0],Vector2(66,367),25,GOLD,true)
	_text("平均约 %.1f 次 / %.0f 金币（非保底次数）"%[q.expectedAttempts,q.expectedAttempts*19],Vector2(66,406),18,MUTED)
	for i in range(4):
		var amount=[1,10,100,1000][i]
		_button("leadBatch:"+str(amount),"最多 %d 次"%amount,Rect2(66+i*175,438,165,41),amount,leadership_attempts==amount)
	var ready=q.block=="" and not _command_pending()
	_button("trainBooks","用书尝试 · 最多 %d 本"%leadership_attempts,Rect2(66,499,335,47),null,true,ready and s.commander.books>=leadership_attempts)
	_button("trainGold","金币尝试 · 最多 %d"%(leadership_attempts*19),Rect2(416,499,340,47),null,false,ready and s.wallet.gold>=leadership_attempts*19)
	_text("现有书籍 %d · 每次一本或 19 金币"%s.commander.books,Vector2(66,581),20,TEXT)
	var block_text=q.block if q.block!="" else "失败不降级；独立判定，成功后立即停止。"
	_text(block_text.substr(0,31),Vector2(66,615),17,RED if q.block!="" else GREEN)
	if block_text.length()>31: _text(block_text.substr(31),Vector2(66,637),17,RED)
	if s.has("lastLeadership"):
		var last=s.lastLeadership
		_text("上次：目标 %d · 尝试 %d 次 · %s"%[last.target,last.attempts,"成功" if last.success else "未成功"],Vector2(66,659),20,GOLD)
	_button("leadRules","升级规则 / 书籍来源",Rect2(66,689,335,35))
	_button("leadHistory","全部升级记录 · 倒序",Rect2(416,689,340,35))
	_panel(Rect2(810,203,750,539),Color("172221"),LINE)
	_text("战斗指挥技能",Vector2(836,248),29,TEXT,true)
	_text("技能点 %d · 首通 / 指挥中心21级起每日补给"%s.commander.skillPoints,Vector2(836,284),17,GOLD)
	var ids=["skill","initiativeSkill","extraFireSkill"]
	var keys=["attackSkill","initiativeSkill","extraFireSkill"]
	var names=["战术指挥 / 全队火力","战场预判 / 争取先攻","连击指挥 / 追加半威力攻击"]
	var values=[2,3,4]
	var units=["% 攻击"," 先手"," 二次开火"]
	for i in range(3):
		var level=s.commander.get(keys[i],0)
		var y=301+i*94
		_panel(Rect2(828,y,714,86),Color("20302a"),LINE)
		_fit_text(names[i]+" · Lv.%d"%level,Vector2(840,y+24),467,19,TEXT,true)
		_fit_text("当前 +%d%s → 下级 +%d%s"%[level*values[i],units[i],(level+1)*values[i],units[i]],Vector2(840,y+51),467,16,GOLD)
		_text("持续成长 · 每次消耗1技能点",Vector2(840,y+75),13,MUTED)
		_button(ids[i],"提升 · 1点",Rect2(1320,y+22,204,42),null,true,s.commander.skillPoints>0 and not _command_pending())
	_text("统率书军需 · 19 金币 / 本",Vector2(837,601),23,GOLD)
	_button("buyBooks","购买 %d 本 · %d 金币"%[leadership_attempts,leadership_attempts*19],Rect2(836,636,695,53),null,true,s.wallet.gold>=leadership_attempts*19 and not _command_pending())
	_text("购书数量随左侧尝试数量切换。",Vector2(837,722),17,MUTED)
	_button("powerDetails","当前满编总战力 %s · 计算说明"%_amount(info.power.ceiling),Rect2(40,771,745,48))
	_button("nav:commander","返回指挥官",Rect2(810,771,750,48),"commander")

func _draw_leadership_history():
	_title("统率升级记录","最新记录在前 · 按批次查看每次判定")
	var records=s.get("leadershipHistory",[])
	var pages=maxi(1,ceili(records.size()/6.0))
	leadership_history_page=clampi(leadership_history_page,0,pages-1)
	_text("共 %d 批 · 成功即停，只扣实际尝试费用 · 全部记录随存档保存"%records.size(),Vector2(43,196),19,GOLD)
	if records.is_empty():
		_text("尚无升级记录；完成一次统率尝试后会自动记录。",Vector2(65,285),24,TEXT)
	for i in range(6):
		var index=records.size()-1-leadership_history_page*6-i
		if index<0: break
		var h=records[index]
		var y=217+i*86
		_panel(Rect2(40,y,1520,76),Color("162620") if h.success else Color("202322"),LINE)
		var date=Time.get_datetime_string_from_unix_time(int(h.at/1000)+28800,true)
		_text("#%d  %s"%[index+1,date],Vector2(55,y+28),18,MUTED)
		_text("Lv.%d → %d · %s"%[h.target-1,h.target,"成功" if h.success else "未成功"],Vector2(398,y+28),21,GREEN if h.success else GOLD,true)
		_text("实际 %d 次 / 最多 %s 次"%[h.attempts,str(int(h.requested)) if h.has("requested") else "未知"],Vector2(760,y+28),18,TEXT)
		_text("每次成功率 %.2f%% · 消耗 %d %s"%[h.chance/100.0,h.attempts*(19 if h.payment=="gold" else 1),"金币" if h.payment=="gold" else "本统率书"],Vector2(398,y+56),18,TEXT)
		_text("旧版保留的最后记录" if h.get("legacy",false) else "逐次结果已保存",Vector2(55,y+55),16,MUTED)
		_button("leadRecord:"+str(index),"逐次详情",Rect2(1342,y+18,194,40),index)
	_text("时间按存档日历（UTC+8）显示，休整会推进日期；编号按实际操作顺序。",Vector2(43,766),17,MUTED)
	_button("leadHistoryPage:prev","← 较新记录",Rect2(40,790,260,39),leadership_history_page-1,false,leadership_history_page>0)
	_text("%d / %d"%[leadership_history_page+1,pages],Vector2(767,817),21,GOLD)
	_button("leadHistoryPage:next","较早记录 →",Rect2(1300,790,260,39),leadership_history_page+1,false,leadership_history_page<pages-1)

func _leadership_record_details(index):
	var h=s.get("leadershipHistory",[])[index]
	var lines:Array[String]=["目标 Lv.%d · %s · 实际尝试 %d 次"%[h.target,"成功升级" if h.success else "未升级，等级不变",h.attempts],"每次成功率 %.2f%%；每次独立，不累计保底。"%(h.chance/100.0),"总消耗 %d %s"%[h.attempts*(19 if h.payment=="gold" else 1),"金币" if h.payment=="gold" else "本统率书"],""]
	if h.get("legacy",false):
		lines.append("旧版只保留最后一批的汇总，未保存逐次结果与更早历史，无法还原。")
	else:
		lines.append("本批逐次结果（倒序）；数值0—9999，小于%d即成功。"%h.chance)
		for i in range(h.rolls.size()-1,-1,-1):
			lines.append("第 %d 次 · %s · 判定值 %d"%[i+1,"成功" if h.rolls[i]<h.chance else "未成功",h.rolls[i]])
	_details("统率记录 #%d"%(index+1),"\n".join(lines))

func _repair_all_ready():
	return info.repairAll.count>0 and info.repairAll.shortage.is_empty() and not _command_pending()

func _repair_all_button(rect):
	_button("repairAll","批量送修 %d 辆 · %s"%[info.repairAll.count,_repair_material_text()] if info.repairAll.count>0 else "批量送修 · 队列已满" if info.repairSummary.damaged>0 else "批量送修 · 暂无战损",rect,null,true,_repair_all_ready())

func _repair_material_text():
	var label=_cost_text(info.repairAll.cost)
	return label if label!="" else "无需追加材料"

func _draw_attributes():
	_title("属性与战力一览","COMBAT ATTRIBUTES / POWER CONTRIBUTIONS")
	_button("nav:inventory","资源一览",Rect2(1095,111,230,47),"inventory")
	var scopes=[["unit","单车型"],["formation","当前已保存编队"],["ceiling","六格满编上限"]]
	for i in range(3): _button("attributeScope:"+scopes[i][0],scopes[i][1],Rect2(40+i*269,200,255,38),scopes[i][0],attribute_scope==scopes[i][0])
	for i in range(4): _button("attributeClass:"+str(i),catalog.classNames[CLASSES[i]],Rect2(40+i*204,252,191,34),i,i==selected_class)
	for i in range(7): _button("attributeTier:"+str(i+1),"%d 阶"%(i+1),Rect2(876+i*99,252,89,34),i+1,i+1==tier)
	var unit=info.attributes.byUnit[_unit_id()]
	var sheet=unit if attribute_scope=="unit" else info.attributes[attribute_scope]
	var p=Vector2(40,309)
	_panel(Rect2(p,Vector2(1080,438)),Color("13211d"),LINE)
	for i in range(5): _text(["属性","白板","当前值","战力增量","加成来源 / 等级"][i],p+Vector2([18,213,349,503,682][i],31),18,GOLD,true)
	for i in range(sheet.rows.size()):
		var r=sheet.rows[i]
		var y=64+i*33
		if i%2==0: draw_rect(Rect2(p+Vector2(2,y-25),Vector2(1076,33)),Color("1a2823"))
		_text(r.name,p+Vector2(18,y),17,TEXT)
		var show_values=attribute_scope!="formation"
		_text(("%.1f%s"%[r.base,"%" if r.percent else ""]) if show_values else "逐车型",p+Vector2(213,y),16,MUTED)
		_text(("%.1f%s"%[r.value,"%" if r.percent else ""]) if show_values else "加总",p+Vector2(349,y),16,TEXT)
		_text("%+d"%r.delta,p+Vector2(503,y),18,GOLD,true)
		_fit_text(r.source,p+Vector2(682,y),382,13,MUTED)
	var load_unit=info.attributes.bestUnit if attribute_scope=="ceiling" else _unit_id()
	var cargo=info.unitStats[load_unit].load
	if attribute_scope=="ceiling": cargo*=int(info.leadership)*6
	elif attribute_scope=="formation":
		cargo=0
		for slot in info.usable:
			if slot!=null: cargo+=slot.count*info.unitStats[slot.unitId].load
	_text("当前载重 %s · 直接战力 +0；产量 / 生产 / 采速等经济加成也不直接计分。"%_amount(cargo),p+Vector2(18,419),15,MUTED)
	_panel(Rect2(1140,309,420,438),Color("1b2720"),GOLD.darkened(0.5))
	var u=info.attributes.bestUnit if attribute_scope=="ceiling" else _unit_id()
	_image(u,Rect2(1160,330,378,143))
	_text("按多车型汇总" if attribute_scope=="formation" else catalog.units[u].name,Vector2(1160,493),24,TEXT,true)
	_text("白板基础  %d"%sheet.base,Vector2(1160,537),19,MUTED)
	_text("统率容量  +%d"%sheet.get("capacity",0),Vector2(1160,572),19,GOLD)
	_text("属性加成  +%d"%(sheet.power-sheet.base-sheet.get("capacity",0)),Vector2(1160,607),19,GOLD)
	_text("总战力  %d"%sheet.power,Vector2(1160,655),25,GOLD,true)
	_text("基础 + 容量 + 属性 = 总战力",Vector2(1160,698),17,TEXT)
	_text("当前统率：每格 %d 辆 × 6 格"%info.leadership,Vector2(1160,730),15,MUTED)
	_text("单车列使用选择车型；满编列使用最高单车分车型。混编按实际数量逐项加总。",Vector2(42,779),16,MUTED)
	_button("attributeRules","分项计算口径 / 条件光环",Rect2(40,795,499,31))
	_button("nav:army","前往编队",Rect2(1160,783,400,43),"army")



func _v21_qa(out):
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("factory-save.json"))})
	await _settled()
	selected_class=0
	tier=7
	_action("facility:factory","factory")
	_set_quantity(1)
	if _factory_quote().block=="" or _factory_quote().max!=0: return false
	hover="produce"
	await _qa_capture(out,"v21-factory-59-locked")
	for entry in buttons:
		if entry.id=="produce" and entry.enabled: return false
	hover=""
	_action("facility:factory2","factory2")
	if _factory_quote().block!="": return false
	_action("produce")
	await _settled()
	if not s.jobs.has("production:factory2"): return false
	if not await _qa_drain_jobs(): return false
	if s.available.tank_t7!=21: return false
	# Completing each physical plant's upgrade immediately refreshes its own quote.
	for facility in ["factory","refit"]:
		if facility=="factory":
			_navigate("base")
			selected_building="factory"
			_action("upgrade")
		else:
			_navigate("industry")
			_action("facilityUpgrade:refit","refit")
		await _settled()
		if not s.jobs.has("building"): return false
		if not await _qa_drain_jobs(): return false
		_action("facility:"+facility,facility)
		_set_quantity(1)
		if _factory_quote().block!="": return false
		var before=s.available.tank_t7
		var source_before=s.available.tank_t6
		_action("produce")
		await _settled()
		if not await _qa_drain_jobs(): return false
		if s.available.tank_t7!=before+1: return false
		if s.available.tank_t6!=source_before-(1 if facility=="refit" else 0): return false
	# Native screenshots cover compact buttons and all gate text at supported sizes.
	_action("facility:factory","factory")
	_set_quantity(10)
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			await _qa_capture(out,"v21-factory-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)])
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_action("facility:refit","refit")
	await _qa_capture(out,"v21-refit-60")
	if "%.2f" in _upgrade_benefits("refit"): return false
	_action("upgradeBenefits","refit")
	await _qa_capture(out,"v21-upgrade-unlocks")
	details_dialog.hide()
	_navigate("library")
	library_category="arsenal"
	library_selected="production"
	await _qa_capture(out,"v21-library")
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("capacity-save.json"))})
	await _settled()
	_action("facility:refit","refit")
	_set_quantity(1)
	if not "当前最高 59" in _factory_quote().block: return false
	hover="produce"
	await _qa_capture(out,"v21-refit-manufacture-capacity")
	hover=""
	# Exported by the actual v0.20 runtime at factory20, including three FIFO backlogs.
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("legacy-save.json"))})
	await _settled()
	if s.buildings.factory!=20 or s.jobBacklog.size()!=3 or info.unitStats.tank_t7.produce.block=="": return false
	var originals=s.jobs.duplicate(true)
	_navigate("queues")
	await _qa_capture(out,"v21-legacy-paid-orders")
	if not await _qa_drain_jobs(): return false
	if s.available.tank_t7!=12 or s.available.tank_t6!=16 or s.arsenal.cores.tank_core7!=8: return false
	_action("coreDungeons")
	selected_dungeon=0
	if info.dungeonStatus[0].block!="" or info.dungeonStatus[1].block=="": return false
	await _qa_capture(out,"v21-legacy-core-supply")
	var result={"save_root":save_root,"second_factory_independent":"pass","first_factory_59_to_60":"pass","refit_59_to_60":"pass","refit_manufacturing_requirement":"pass","legacy_source_version":"0.20.0","legacy_orders_completed":12,"legacy_paid_inputs_not_charged_twice":"pass","legacy_core_rechallenge":"pass","original_job_snapshots":originals,"resolutions":4,"scales":[100,120]}
	FileAccess.open(out.path_join("unlock-ui.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("V21_UNLOCK_PASS")
	return true

func _experience25_qa(out):
	muted=true
	var meta=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("meta.json")))
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	if s.is_empty() or s.damaged.tank_t7!=7: return false
	selected_site=meta.site
	var saved_reports=JSON.stringify(s.reports)
	var saved_wallet=JSON.stringify(s.wallet)
	_navigate("repair")
	await _qa_capture(out,"repair-current")
	if buttons.filter(func(b):return b.id.begins_with("repairUnit:")).size()!=2: return false
	_action("repairFilter")
	await _qa_capture(out,"repair-history")
	if buttons.filter(func(b):return b.id.begins_with("repairUnit:")).size()!=3: return false
	_action("repairFilter")
	_action("repairUnit:spg_t7","spg_t7")
	if quantity>6 or quantity<1: return false
	_action("scoutDetails")
	if screen!="intel": return false
	await _qa_capture(out,"intel-known")
	request({"op":"report","id":meta.report,"summaryOnly":true})
	await _settled()
	_action("battleSkip")
	var rewards=_settlement_rewards()
	if rewards.filter(func(r):return r.icon=="growth:xp").is_empty(): return false
	if _next_battle_target().get("stage",-1)!=1: return false
	_report_details()
	await _qa_capture(out,"report-dialog")
	if not details_text.text.contains("经验"): return false
	details_dialog.hide()
	if JSON.stringify(s.reports)!=saved_reports or JSON.stringify(s.wallet)!=saved_wallet: return false
	_action("battleNext")
	await _settled()
	if screen!="battle" or report.target.stage!=1: return false
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			var suffix="-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)]
			_navigate("repair")
			await _qa_capture(out,"repair"+suffix)
			_navigate("intel")
			await _qa_capture(out,"intel"+suffix)
			_navigate("army")
			_action("slot:0",0)
			await _qa_capture(out,"army"+suffix)
			_navigate("reports")
			toast_message("存档已保存 · 生产、维修与归队库存已同步")
			await _qa_capture(out,"reports-toast"+suffix,true)
			toast_until=0
			request({"op":"report","id":meta.report,"summaryOnly":true})
			await _settled()
			_action("battleSkip")
			await _qa_capture(out,"settlement"+suffix)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("factory")
	production_mode="refit"
	tier=1
	await _qa_capture(out,"refit-no-prototype")
	_navigate("repair")
	_confirm({},"维修确认说明\n".repeat(12))
	await _qa_capture(out,"dialog-long")
	var tall=confirm_dialog.size.y
	confirm_dialog.hide()
	_confirm({},"消耗金币加速当前任务？\n只处理该作业。")
	await _qa_capture(out,"dialog-short")
	if confirm_dialog.size.y>=tall or quantity_input.visible: return false
	confirm_dialog.hide()
	_navigate("world")
	map_level=1
	await _qa_capture(out,"map-selected-outside-filter")
	_action("mapClear")
	if map_level!=0 or map_intel!="all" or map_resource!="all": return false
	selected_site=s.world.filter(func(v):return not s.intel.has(v.id))[0].id
	_navigate("intel")
	await _qa_capture(out,"intel-unknown")
	_navigate("repair")
	var available=s.available.spg_t7
	var q=info.repairAll
	command({"type":"repairAll","quote":q.token})
	await _settled()
	if s.damaged.spg_t7!=0 or s.available.spg_t7!=available: return false
	command({"type":"rest","minutes":480})
	await _settled()
	if s.available.spg_t7!=available+6: return false
	await _qa_capture(out,"repair-complete")
	command({"type":"rest","minutes":60})
	await _settled()
	await _qa_capture(out,"rest-result")
	request({"op":"report","id":meta.report,"summaryOnly":true})
	await _settled()
	_action("battleSkip")
	_action("rematch")
	await _settled()
	if screen!="battle" or s.reports.size()!=2: return false
	_action("battleSkip")
	var snapshot=JSON.stringify(s.available)+JSON.stringify(s.wallet)+JSON.stringify(s.arsenal)
	_action("battleReplay")
	_action("battleSkip")
	if snapshot!=JSON.stringify(s.available)+JSON.stringify(s.wallet)+JSON.stringify(s.arsenal): return false
	FileAccess.open(out.path_join("experience25-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"repair_filter_and_counts":true,"repair_all_inventory":true,"intel_cards_and_unknown":true,"next_stage_cancel_no_settlement":true,"rematch_direct":true,"replay_no_credit":true,"modal_shrink_and_input_hidden":true,"resolutions":4,"scales":[100,120],"save_root":save_root},"  "))
	return true

func _round_hud_qa(out):
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("round-fixtures.json")))
	var shots=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("combat-fixtures.json")))
	var original_mute=muted
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("round-save.json"))})
	await _settled()
	if s.reports.size()!=3 or s.reports[0].rounds!=50 or s.reports[2].rounds!=40: return false
	var saved_reports=JSON.stringify(s.reports)
	# A volley must identify the current shooter, even after all its events have
	# been scheduled and battle_index already points to the opposing army.
	for id in ["tank-full-0","spg-two-0","destroyer-rear-1","rocket-full-1"]:
		var f=shots.filter(func(v):return v.id==id)[0]
		open_report(f)
		settlement_visible=false
		battle_paused=true
		battle_speed=1
		_battle_step(1.20)
		var first=f.events[0]
		var source=f.initial[int(first.side)].filter(func(st):return st.slot==first.from)[0]
		var expected=("我方攻击 · " if first.side==0 else "敌方攻击 · ")+str(catalog.classNames[source.classId])
		if _battle_actor_label()!=expected or _battle_round_label()!="1 / 50": return false
		if id=="rocket-full-1":
			if int(f.events[battle_index].side)==int(first.side): return false
			await _qa_capture(out,"active-rocket")
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			var f=fixtures[0 if scale_value==1.0 else 1]
			open_report(f)
			settlement_visible=false
			battle_paused=true
			battle_speed=1
			for i in range(4000):
				if int(last_hit.get("round",0))>=12: break
				_battle_step(0.05)
			if _battle_round_label()!="12 / 50": return false
			await _qa_capture(out,"round-12-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)])
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	for first in [0,1]:
		open_report(fixtures[first])
		battle_paused=true
		_action("battleSkip")
		if not _battle_done() or not settlement_visible or _battle_round_label()!="50 / 50": return false
		if report.winner!=1-first or report.endReason!="round-limit": return false
		await _qa_capture(out,"timeout-result-"+str(first))
		settlement_visible=false
		await _qa_capture(out,"round-50-"+str(first))
	open_report(fixtures[2])
	battle_paused=true
	_seek_battle_end()
	settlement_visible=false
	if _battle_round_label()!="40 / 40" or report.winner!=fixtures[2].winner: return false
	await _qa_capture(out,"legacy-40")
	if JSON.stringify(s.reports)!=saved_reports: return false
	muted=original_mute
	_stop_battle_audio()
	FileAccess.open(out.path_join("round-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"current_actor_not_next":true,"round_12_of_50":true,"both_timeout_sides":true,"legacy_40_unchanged":true,"replay_does_not_mutate_reports":true,"resolutions":4,"scales":[100,120],"isolated_save_root":save_root},"  "))
	return true

func _indirect_fire_qa(out):
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("combat-fixtures.json")))
	var original_mute=muted
	muted=true
	var cases=[]
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	for id in ["spg-two-0","spg-two-1","rocket-full-0","rocket-full-1"]:
		var fixture=fixtures.filter(func(f):return f.id==id)[0]
		for phase in [{"name":"launch","at":0.095},{"name":"descent","at":0.27},{"name":"impact","at":0.36}]:
			open_report(fixture)
			settlement_visible=false
			battle_paused=true
			battle_speed=1
			_battle_step(1.05+phase.at)
			if phase.name!="impact":
				var e=fixture.events[0]
				var unit=fixture.initial[int(e.side)].filter(func(st):return st.slot==e.from)[0]
				var pose=_battle_pose(unit.unitId,int(e.side),int(e.from))
				var target=_unit_position(1-int(e.side),int(e.to))-Vector2(0,20)
				var degrees=60.0 if unit.classId=="spg" else 45.0
				var trail=_shot_trail(pose.muzzle,target,pose.launch,battle_clock-battle_shots[0].at,true,degrees)
				if trail.is_empty(): return false
				var direction=(trail.head-trail.tail).normalized()
				if phase.name=="launch" and direction.dot(pose.launch)<0.99998: return false
				if phase.name=="descent" and absf(rad_to_deg(atan2(direction.y,absf(direction.x)))-degrees)>0.05: return false
			await _qa_capture(out,id+"-"+phase.name)
		cases.append(id)
	muted=original_mute
	_stop_battle_audio()
	FileAccess.open(out.path_join("indirect-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"fixtures":cases,"captures":12,"spg_descent_degrees":60,"rocket_descent_degrees":45,"isolated_save_root":save_root},"  "))
	return true

func _rocket_live_failure(stage):
	print("ROCKET_LIVE_FAILED: ",stage," clock=",battle_clock," screen=",screen," events=",battle_audio_events," pending=",battle_pending_impacts.size()," craters=",battle_craters.size()," voices=",battle_voices.map(func(v):return {"playing":v.playing,"paused":v.stream_paused}))
	_stop_battle_audio()
	return false

func _rocket_live_qa(out):
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("combat-fixtures.json")))
	var fixture=fixtures.filter(func(f):return f.id=="rocket-one-0")[0]
	var original_mute=muted
	muted=false
	open_report(fixture)
	settlement_visible=false
	battle_speed=1
	# Let actual frame updates and AudioStreamPlayers run, rather than manually seeking.
	for i in range(160):
		if battle_clock>=1.20: break
		await get_tree().create_timer(0.02).timeout
	if battle_clock<1.20 or battle_audio_events.size()!=1: return _rocket_live_failure("launch")
	battle_paused=true
	_sync_battle_audio()
	var frozen=battle_clock
	# Godot's playing is false while paused; the playback object remains active.
	var paused_voices=battle_voices.filter(func(v):return v.has_stream_playback() and v.stream_paused)
	if paused_voices.is_empty(): return _rocket_live_failure("paused voice")
	var voice=paused_voices[0]
	var audio_at=voice.get_playback_position()
	await get_tree().create_timer(0.18).timeout
	if battle_clock!=frozen or battle_audio_events.size()!=1: return _rocket_live_failure("frozen clock")
	if absf(voice.get_playback_position()-audio_at)>0.04: return _rocket_live_failure("frozen audio")
	battle_paused=false
	_sync_battle_audio()
	if not voice.playing or voice.get_playback_position()<audio_at-0.04: return _rocket_live_failure("resume voice")
	for i in range(160):
		if battle_clock>=1.80: break
		await get_tree().create_timer(0.02).timeout
	battle_paused=true
	_sync_battle_audio()
	if pending_hit or battle_audio_events.size()!=2 or battle_craters.size()!=5: return _rocket_live_failure("impacts")
	await _qa_capture(out,"rocket-live-salvo-complete")
	muted=true
	_sync_battle_audio()
	if battle_voices.any(func(v):return v.has_stream_playback()): return _rocket_live_failure("mute")
	muted=false
	_sync_battle_audio()
	if battle_audio_events.size()!=2 or battle_voices.any(func(v):return v.has_stream_playback()): return _rocket_live_failure("unmute")
	muted=true
	open_report(fixture)
	battle_paused=true
	_battle_step(10000)
	if not battle_audio_events.is_empty(): return _rocket_live_failure("silent replay")
	muted=original_mute
	_stop_battle_audio()
	FileAccess.open(out.path_join("rocket-live.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"real_frames":true,"once_fire_once_impact":true,"pause_resume_no_restart":true,"mute_stops_no_retrigger":true,"ground_craters":5},"  "))
	return true

func _rocket_salvo_check(fixture,out):
	var events=fixture.events.filter(func(e):return e.action==1)
	_battle_step(1.08)
	if battle_volley.size()!=6 or battle_pending_impacts.size()!=6 or battle_shots.size()!=6: return false
	if battle_audio_events.size()!=1 or battle_audio_events[0].key!="rocket_fire": return false
	for i in range(6):
		var at=hit_time+ROCKET_LAUNCH_OFFSETS[i]+0.32
		_battle_step(maxf(0,at-battle_clock-0.002))
		if battle_pending_impacts.size()!=6-i: return false
		var e=events[i]
		if not e.get("ground",false) and not e.miss:
			var before=battle_armies[1-int(e.side)].filter(func(st):return st.slot==e.to)[0]
			if before.totalHp==e.hp: return false
		_battle_step(0.004)
		if battle_pending_impacts.size()!=5-i: return false
		if e.get("ground",false):
			if absf(battle_craters[-1].at-at)>0.00001 or battle_craters[-1].slot!=int(e.to): return false
		else:
			var after=battle_armies[1-int(e.side)].filter(func(st):return st.slot==e.to)[0]
			if after.totalHp!=e.hp or after.count!=e.remaining: return false
		if i==2 and fixture.id in ["rocket-one-0","rocket-full-0"]:
			await _qa_capture(out,"rocket-cluster-"+fixture.id)
	if pending_hit or battle_audio_events.filter(func(e):return e.key=="rocket_fire").size()!=1: return false
	var impact_count=1 if events.any(func(e):return not e.miss) else 0
	if battle_audio_events.filter(func(e):return e.key=="rocket_impact").size()!=impact_count: return false
	return true

func _combat_qa(out, revision="v20"):
	var fixtures = JSON.parse_string(FileAccess.get_file_as_string(out.path_join("combat-fixtures.json")))
	if not fixtures is Array: return false
	var original_mute=muted
	muted=false
	var launches_checked=0
	for fixture in fixtures:
		open_report(fixture)
		battle_paused=true
		battle_speed=1
		var first_events=fixture.events.filter(func(e): return e.action==1)
		if fixture.has("qaTargets") and first_events.map(func(e): return e.to)!=fixture.qaTargets: return false
		if revision=="v22" and fixture.initial[int(first_events[0].side)][0].classId=="tank" and first_events.any(func(e):return e.get("ground",false)): return false
		var rocket=fixture.initial[int(first_events[0].side)][0].classId=="rocket"
		if rocket:
			if not await _rocket_salvo_check(fixture,out):
				print("ROCKET_FAILED: ",fixture.id," clock=",battle_clock," pending=",battle_pending_impacts.size())
				return false
			launches_checked+=6
		else:
			for index in range(first_events.size()):
				_battle_step(1.17 if index==0 else 0.22)
				if not pending_hit or last_hit.shot!=index+1 or battle_volley.size()!=1:
					print(revision+"_FAILED launch ",fixture.id," ",index)
					return false
				if battle_audio_events.filter(func(e):return e.key.ends_with("_fire")).size()!=index+1: return false
				if not last_hit.get("ground",false):
					var st=battle_armies[1-int(last_hit.side)].filter(func(v):return v.slot==last_hit.to)[0]
					if not last_hit.miss and st.totalHp==last_hit.hp: return false
				if revision=="v22" and fixture.id=="tank-mixed-0" and index==1:
					_battle_step(0.16)
					await _qa_capture(out,"v22-tank-exposed-rear")
					_battle_step(0.14)
				else: _battle_step(0.30)
				if pending_hit: return false
				launches_checked+=1
		var ground_count=first_events.filter(func(e):return e.get("ground",false)).size()
		if battle_craters.size()!=ground_count: return false
		if ground_count>0:
			var crater=battle_craters[0].duplicate(true)
			var before=_crater_position(crater)
			var clock_before=battle_clock
			battle_clock+=0.4
			if (_crater_position(crater)-before-_ground_displacement(crater.side,0.4)).length()>0.001:
				print(revision+"_FAILED ground anchor")
				return false
			battle_clock=clock_before
		if fixture.id in ["tank-two-0","tank-mixed-0","tank-rear-0","spg-one-0","spg-two-0","destroyer-rear-0","rocket-one-0","rocket-two-1"]:
			await _qa_capture(out,revision+"-"+fixture.id)
			var frozen=get_viewport().get_texture().get_image().get_data()
			await get_tree().create_timer(0.12).timeout
			await RenderingServer.frame_post_draw
			if frozen!=get_viewport().get_texture().get_image().get_data(): return false
		var expected_craters=-1
		var expected_clock=-1.0
		for speed in [1,2,4]:
			open_report(fixture)
			battle_paused=true
			battle_speed=speed
			_battle_step(10000)
			if not _battle_done(): return false
			for side in range(2):
				for j in range(battle_armies[side].size()):
					if battle_armies[side][j].totalHp!=fixture.final[side][j].totalHp: return false
			if rocket:
				var fire_actions={}
				var impact_actions={}
				for e in fixture.events:
					var source=fixture.initial[int(e.side)].filter(func(st):return st.slot==e.from)[0]
					if source.classId!="rocket": continue
					fire_actions[e.action]=true
					if not e.miss: impact_actions[e.action]=true
				if battle_audio_events.filter(func(e):return e.key=="rocket_fire").size()!=fire_actions.size(): return false
				if battle_audio_events.filter(func(e):return e.key=="rocket_impact").size()!=impact_actions.size(): return false
			if expected_craters<0:
				expected_craters=battle_craters.size()
				expected_clock=battle_clock
			if battle_craters.size()!=expected_craters or absf(battle_clock-expected_clock)>0.001: return false
		_action("battleSkip")
		if not _battle_done() or battle_craters.size()!=expected_craters: return false
		open_report(fixture)
		battle_paused=true
		_action("battleStep")
		if battle_index<first_events.size() or pending_hit: return false
	# Genuine v0.14 snapshots keep their original rocket grouping and damage.
	var legacy=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("legacy-fixtures.json")))
	if not legacy is Dictionary: return false
	for old_report in legacy.volleys+[legacy.historical]:
		open_report(old_report)
		battle_paused=true
		_battle_step(10000)
		if not battle_craters.is_empty(): return false
		for side in range(2):
			for j in range(battle_armies[side].size()):
				if battle_armies[side][j].totalHp!=old_report.final[side][j].totalHp: return false
	if revision=="v22":
		var old_tanks=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("legacy-tank-fixtures.json")))
		if not old_tanks is Array: return false
		for old_report in old_tanks:
			open_report(old_report)
			battle_paused=true
			_battle_step(10000)
			if battle_craters.size()!=old_report.events.filter(func(e):return e.get("ground",false)).size(): return false
			for side in range(2):
				for j in range(battle_armies[side].size()):
					if battle_armies[side][j].totalHp!=old_report.final[side][j].totalHp: return false
	# Check layouts in real windows, with a sparse rocket formation and moving terrain decals.
	var scene=fixtures.filter(func(f):return f.id=="rocket-one-0")[0]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			open_report(scene)
			battle_paused=true
			battle_speed=1
			_battle_step(4.12)
			await _qa_capture(out,revision+"-craters-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)])
			if revision=="v22":
				_navigate("doctrine")
				await _qa_capture(out,"v22-doctrine-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)])
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("doctrine")
	await _qa_capture(out,revision+"-doctrine")
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("repair-save.json"))})
	await _settled()
	_navigate("repair")
	repair_unit="tank_t7"
	_set_quantity(2)
	await _qa_capture(out,revision+"-repair-cost")
	var unit_cost=info.unitStats.tank_t7.repair.unitCost.crystal
	var wallet_before=s.wallet.crystal
	var initial_stock=s.available.duplicate()
	command({"type":"repair","unitId":"tank_t7","count":2})
	await _settled()
	if s.jobs.repair.unitCost.crystal!=unit_cost or absf(wallet_before-s.wallet.crystal-unit_cost*2)>1:
		print(revision+"_FAILED repair quote")
		return false
	command({"type":"rest","minutes":1440})
	await _settled()
	if s.available.tank_t7!=initial_stock.tank_t7+2 or s.jobs.has("repair"): return false
	if not rest_summary.visible: return false
	await _base32_mouse(Vector2(800,450))
	if rest_summary.visible: return false
	var q=info.repairAll.duplicate(true)
	if q.rows.size()!=4 or q.count!=26: return false
	wallet_before=s.wallet.crystal
	var start_time=s.now
	if not await _dispatch_qa_click("repairAll"): return false
	if confirm_dialog.visible: return false
	await _settled()
	var produced=minf(maxf(0,info.capacity-wallet_before),info.rates.crystal*(s.now-start_time)/3600000.0)
	if info.repairAll.count!=0 or info.queues.repair.active!=1 or info.queues.repair.waiting!=3 or absf(wallet_before+produced-s.wallet.crystal-q.cost.crystal)>1:
		print(revision+"_FAILED repair all quote")
		return false
	await _qa_capture(out,revision+"-repair-all-queued")
	command({"type":"rest","minutes":1440})
	await _settled()
	if s.jobs.has("repair") or not rest_summary.visible: return false
	await _base32_mouse(Vector2(800,450))
	if rest_summary.visible: return false
	for id in ["tank_t1","tank_t7","spg_t7","rocket_t7"]:
		if s.available[id]!=initial_stock[id]+7 or s.damaged[id]!=0: return false
	await _qa_capture(out,revision+"-repair-completed")
	muted=original_mute
	_stop_battle_audio()
	var result={"fixtures":fixtures.size(),"launches_checked":launches_checked,"four_classes_both_sides":"pass","ground_has_no_casualties":"pass","ground_displacement":"pass","pause_pixels":"pass","speed_step_skip_replay":"pass","legacy_snapshots":"pass","discounted_repair_and_all":"pass","resolutions":4,"scales":[100,120],"save_root":save_root}
	FileAccess.open(out.path_join("combat-ui.json"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print(revision+"_COMBAT_PASS: ",JSON.stringify(result))
	return true

func _v19_qa(out):
	print("V19_QA: legacy orders, real day-scale work, batch limit and capacity bars")
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v19-legacy-save.json"))})
	await _settled()
	if s.jobs.get("production",{}).get("total",0)!=1000 or s.jobs.production.duration!=5000: return false
	command({"type":"rest","minutes":480})
	await _settled()
	if s.available.tank_t1!=2020 or not s.jobs.is_empty(): return false
	var legacy_id=s.id
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v19-save.json"))})
	await _settled()
	if s.buildings.hq!=119 or s.worldRules!="renewable-v3" or s.id==legacy_id: return false
	selected_class=0
	tier=7
	selected_factory="factory"
	production_mode="produce"
	_navigate("factory")
	_action("quantityMax")
	var quote=_factory_quote().duplicate(true)
	if quantity!=500 or quote.max!=500: return false
	var batch_hours=_effective_time(quote.duration*100)/3600000.0
	if batch_hours<39 or batch_hours>64: return false
	quantity_input.text="501"
	quantity_input.text_changed.emit("501")
	hover="produce"
	await _qa_capture(out,"v19-batch-limit")
	if quantity!=501 or not "500" in _disabled_reason("produce",null): return false
	for entry in buttons:
		if entry.id=="produce" and entry.enabled: return false
	hover=""
	_action("quantityMax")
	for size_px in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(size_px)
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["base","factory","research"]:
				_navigate(page)
				selected_building="hq"
				research_branch="combat"
				selected_tech="ballistics"
				await _qa_capture(out,"v19-%s-%dx%d-%d"%[page,size_px.x,size_px.y,roundi(scale_value*100)])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_navigate("base")
	await _qa_capture(out,"v19-capacity-fullscreen")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280,720))
	ui_scale=1.0
	hover="resource:crystal"
	await _qa_capture(out,"v19-overcapacity-tooltip")
	hover=""
	_navigate("library")
	library_selected="time"
	library_category="economy"
	await _qa_capture(out,"v19-library-pacing")
	_navigate("base")
	selected_building="hq"
	_action("upgrade")
	await _settled()
	if not s.jobs.has("building"): return false
	var construction_hours=_effective_time(s.jobs.building.duration)/3600000.0
	if construction_hours<12 or construction_hours>120: return false
	_navigate("research")
	_action("research:attack","attack")
	await _settled()
	if not s.jobs.has("research"): return false
	_navigate("factory")
	selected_factory="factory"
	production_mode="produce"
	_set_quantity(100)
	_action("produce")
	await _settled()
	if not s.jobs.has("production") or s.jobs.production.duration!=quote.duration: return false
	_action("produce")
	await _settled()
	selected_factory="factory2"
	_action("produce")
	await _settled()
	_action("produce")
	await _settled()
	if s.jobBacklog.size()!=2: return false
	_action("productionMode:refit","refit")
	_action("produce")
	await _settled()
	if s.available.tank_t6!=1900 or s.arsenal.cores.tank_core7!=0: return false
	command({"type":"repair","unitId":"tank_t7","count":12})
	await _settled()
	_navigate("queues")
	await _qa_capture(out,"v19-multiday-queues")
	for i in range(12):
		command({"type":"rest","minutes":480})
		await _settled()
	if not s.jobs.is_empty() or not s.jobBacklog.is_empty() or s.available.tank_t7!=2512 or s.buildings.hq!=120 or s.tech.attack!=119: return false
	_navigate("factory")
	selected_factory="factory"
	production_mode="produce"
	await _qa_capture(out,"v19-delivered-inventory")
	var inventory=s.available.duplicate(true)
	request({"op":"save"})
	await _settled()
	request({"op":"load","id":s.id})
	await _settled()
	if s.available!=inventory: return false
	for site in s.world:
		if site.kind=="mine" and site.resource=="iron" and site.level==120: selected_site=site.id
	_navigate("world")
	_action("scout")
	await _settled()
	var trip=info.marchQuotes[selected_site].duplicate(true)
	if trip.tripMultiple<5: return false
	_begin_world_deployment("gather")
	await _qa_capture(out,"v19-world-plan")
	_confirm_deployment()
	await _settled()
	if s.marches.size()!=1 or s.marches[0].capacity!=trip.load: return false
	command({"type":"rest","minutes":480})
	await _settled()
	if not s.marches.is_empty() or s.expeditionLog.size()!=1 or s.expeditionLog[0].cargo.iron<=0: return false
	var receipt=s.expeditionLog[0].duplicate(true)
	var wallet=s.wallet.duplicate(true)
	var vehicles=s.available.duplicate(true)
	open_report(s.reports[0])
	_action("battleSkip")
	await _qa_capture(out,"v19-world-return")
	if report.get("transport",{}).get("status","")!="returned" or s.wallet!=wallet or s.available!=vehicles: return false
	var status={"save_root":save_root,"legacy_1000_batches":2020,"manufacture_batch_hours":batch_hours,"hq_119_to_120_hours":construction_hours,"max_100_and_101_disabled":"pass","four_factory_batches_refit_repair_total":2512,"research_118_to_119":"pass","large_rest_and_reload":"pass","return_and_replay_once":"pass","return_receipt":receipt,"resolutions":4,"scales":[100,120],"fullscreen":"pass"}
	FileAccess.open(out.path_join("pacing-ui.json"),FileAccess.WRITE).store_string(JSON.stringify(status,"  "))
	print("V19_PACING_PASS: ",JSON.stringify(status))
	return true

func _v18_qa(out):
	print("V18_QA: economy, scouting, transport snapshot and return receipt")
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v18-save.json"))})
	await _settled()
	if s.worldRules!="renewable-v3" or info.rates.iron!=1533375: return false
	for v in s.world:
		if v.kind=="mine" and v.resource=="iron" and v.level==120: selected_site=v.id
	map_resource="iron"
	map_level=6
	map_intel="all"
	map_zoom=1
	map_center=Vector2(16,16)
	_navigate("world")
	_begin_world_deployment("gather")
	if not deployment.unknown or deployment.enemy.any(func(st):return st!=null): return false
	_action("deploymentCancel")
	var scout_cost=info.marchQuotes[selected_site].scoutCost
	var crystal=s.wallet.crystal
	var before_scout=s.now
	_action("scout")
	await _settled()
	var max_passive=ceili(info.rates.crystal*(s.now-before_scout)/3600000.0)
	if not s.intel.has(selected_site) or s.wallet.crystal<crystal-scout_cost or s.wallet.crystal>crystal-scout_cost+max_passive: return false
	_scout_details()
	if not "科技 60 级" in details_text.text or info.knownGuardStats[selected_site].size()!=6: return false
	await _qa_capture(out,"v18-scout-guard-tech")
	details_dialog.hide()
	var quote=info.marchQuotes[selected_site].duplicate(true)
	if quote.tripMultiple<6 or quote.load<14000000: return false
	for size_px in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(size_px)
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["world","army","inventory"]:
				_navigate(page)
				inventory_category="materials"
				await _qa_capture(out,"v18-%s-%dx%d-%d"%[page,size_px.x,size_px.y,roundi(scale_value*100)])
	_navigate("world")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	await _qa_capture(out,"v18-world-fullscreen")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280,720))
	ui_scale=1.0
	_navigate("inventory")
	_inventory_details("iron")
	await _qa_capture(out,"v18-economy-details")
	details_dialog.hide()
	_navigate("research")
	research_branch="economy"
	selected_tech="resourceOutput"
	await _qa_capture(out,"v18-economy-research")
	_navigate("world")
	_begin_world_deployment("gather")
	deployment_enemy=true
	if deployment.guardTech!=60 or _formation_tactics(deployment.enemy,false).initiative!=info.knownGuardCommanders[selected_site].initiative: return false
	await _qa_capture(out,"v18-guard-deployment")
	deployment_enemy=false
	_action("departurePlan")
	await _qa_capture(out,"v18-departure-plan")
	details_dialog.hide()
	_confirm_deployment()
	await _settled()
	if s.marches.size()!=1 or s.marches[0].capacity!=quote.load or not s.marches[0].has("unitLoads"): return false
	await _qa_capture(out,"v18-expedition-outbound")
	command({"type":"rest","minutes":60})
	await _settled()
	_navigate("world")
	await _qa_capture(out,"v18-expedition-gathering")
	command({"type":"rest","minutes":60})
	await _settled()
	if not s.marches.is_empty() or s.expeditionLog.size()!=1 or s.expeditionLog[0].cargo.iron<=0: return false
	var receipt=s.expeditionLog[0].duplicate(true)
	await _qa_capture(out,"v18-return-summary")
	_expedition_history()
	await _qa_capture(out,"v18-return-receipt")
	details_dialog.hide()
	var wallet=s.wallet.duplicate(true)
	var available=s.available.duplicate(true)
	open_report(s.reports[0])
	_action("battleSkip")
	await _qa_capture(out,"v18-world-settlement")
	if report.get("transport",{}).get("status","")!="returned" or s.wallet!=wallet or s.available!=available: return false
	var status={"budget_rate_iron":info.rates.iron,"warehouse":info.capacity,"scout_cost":scout_cost,"load_snapshot":quote.load,"trip_gross_multiple":quote.tripMultiple,"receipt":receipt,"return_and_replay_once":"pass","hidden_and_known_guards":"pass","resolutions":4,"scales":[100,120]}
	FileAccess.open(out.path_join("economy-ui.json"),FileAccess.WRITE).store_string(JSON.stringify(status,"  "))
	print("V18_ECONOMY_PASS: ",JSON.stringify(status))
	return true

func _v17_qa(out):
	print("V17_QA: 120 levels, material curve, compact amounts and exact values")
	var cases=[[999,"999"],[1000,"1K"],[1010,"1.01K"],[999999,"999.99K"],[1000000,"1M"],[123456789,"123.45M"],[1000000000,"1G"],[999999999999,"999.99G"],[1000000000000,"1T"],[-1234567,"-1.23M"]]
	for pair in cases:
		if _amount(pair[0])!=pair[1]: return false
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v17-save.json"))})
	await _settled()
	if s.buildings.hq!=119 or catalog.MAX_LEVEL!=120 or int(info.level)!=120: return false
	_navigate("base")
	selected_building="hq"
	await _qa_capture(out,"v17-base-upgrade-119")
	hover="resource:oil"
	await _qa_capture(out,"v17-exact-resource-tooltip")
	hover=""
	_navigate("inventory")
	inventory_category="materials"
	await _qa_capture(out,"v17-resources")
	_inventory_details("oil")
	if not "1,000,000,000,000" in details_text.text: return false
	await _qa_capture(out,"v17-exact-resource-details")
	details_dialog.hide()
	_navigate("base")
	_action("upgrade")
	await _settled()
	if s.jobs.get("building",{}).get("target","")!="hq": return false
	if not await _qa_drain_jobs(): return false
	if s.buildings.hq!=120 or not info.buildingCosts.hq.is_empty() or info.buildingTimes.hq!=0: return false
	_navigate("base")
	await _qa_capture(out,"v17-base-max-120")
	_action("upgradeBenefits","hq")
	await _qa_capture(out,"v17-max-benefits")
	details_dialog.hide()
	command({"type":"upgrade","building":"lab"})
	await _settled()
	if not await _qa_drain_jobs(): return false
	if s.buildings.lab!=120: return false
	_navigate("research")
	research_branch="combat"
	selected_tech="attack"
	if info.researchQuotes.attack.block!="": return false
	await _qa_capture(out,"v17-research-119")
	_action("research:attack","attack")
	await _settled()
	if not await _qa_drain_jobs(): return false
	if s.tech.attack!=120 or not info.researchQuotes.attack.unitCost.is_empty(): return false
	_navigate("research")
	await _qa_capture(out,"v17-research-max-120")
	_navigate("industry")
	for facility in ["factory","factory2","refit"]:
		_action("facilityUpgrade:"+facility,facility)
		await _settled()
		if not await _qa_drain_jobs(): return false
		if info.facilities[facility].level!=120 or info.facilities[facility].upgrade.speedPercent!=100: return false
	_navigate("industry")
	await _qa_capture(out,"v17-industry-max-120")
	_navigate("commandTraining")
	for id in ["skill","initiativeSkill","extraFireSkill"]:
		_action(id)
		await _settled()
	if s.commander.attackSkill!=120 or s.commander.initiativeSkill!=120 or s.commander.extraFireSkill!=120: return false
	await _qa_capture(out,"v17-skills-max-120")
	# Reading pages must not change inventory or consume random draws.
	var saved=s.available.duplicate(true)
	var draws=s.seed
	_navigate("world")
	await _qa_capture(out,"v17-world-high-yield")
	for size_px in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(size_px)
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["base","inventory","industry","research","commandTraining"]:
				_navigate(page)
				if page=="research":
					research_branch="industry"
					selected_tech="materials"
				await _qa_capture(out,"v17-%s-%dx%d-%d"%[page,size_px.x,size_px.y,roundi(scale_value*100)])
	if s.available!=saved or s.seed!=draws: return false
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_navigate("base")
	await _qa_capture(out,"v17-fullscreen")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280,720))
	ui_scale=1.0
	var status={"levels":120,"upgrade_research_industry_skills":"pass","compact_boundary_cases":cases.size(),"exact_values":"pass","inventory_seed_unchanged":"pass","resolutions":4,"scales":[100,120]}
	FileAccess.open(out.path_join("growth.json"),FileAccess.WRITE).store_string(JSON.stringify(status,"  "))
	print("V17_GROWTH_PASS: ",JSON.stringify(status))
	return true

func _v16_qa(out):
	print("V16_QA: classified library, independent reading and navigation")
	request({"op":"new","nickname":"图书馆验收副本","seed":26100316})
	await _settled()
	var inventory=s.available.duplicate(true)
	var cores=s.arsenal.cores.duplicate(true)
	var seed=s.seed
	_navigate("base")
	await _qa_capture(out,"v16-base-entry")
	_action("nav:library","library")
	await _qa_capture(out,"v16-library-initiative")
	if catalog.fieldLibrary.entries.size()!=39 or library_reader.text.find("118")<0: return false
	for category in catalog.fieldLibrary.categories:
		_action("libraryCategory:"+category.id,category.id)
		if not _library_filtered().all(func(row): return row.category==category.id): return false
		await _qa_capture(out,"v16-category-"+category.id)
	_action("libraryCategory:all","all")
	library_search.text="闪避 命中"
	library_search.text_changed.emit(library_search.text)
	await _qa_capture(out,"v16-search-evasion")
	if not _library_filtered().any(func(row): return row.id=="hit-evasion"): return false
	library_search.text="无此条目123"
	library_search.text_changed.emit(library_search.text)
	await _qa_capture(out,"v16-search-empty")
	if not _library_filtered().is_empty() or library_reader.visible: return false
	_action("libraryClear")
	_library_choose("research")
	await get_tree().create_timer(0.15).timeout
	library_reader.get_v_scroll_bar().value=220
	var stored=library_reader.get_v_scroll_bar().value
	if stored<50: return false
	_library_choose("hit-evasion")
	await get_tree().create_timer(0.15).timeout
	if library_reader.get_v_scroll_bar().value!=0: return false
	_details("图书馆独立滚动验收","长文\n".repeat(180))
	await get_tree().create_timer(0.1).timeout
	details_text.scroll_vertical=70
	details_dialog.hide()
	_library_choose("research")
	await get_tree().create_timer(0.15).timeout
	if absf(library_reader.get_v_scroll_bar().value-stored)>1: return false
	await _qa_capture(out,"v16-independent-scroll")
	_action("libraryTop")
	if library_reader.get_v_scroll_bar().value!=0: return false
	# Exercise native input dispatch: Ctrl+F, digit typed into search, Escape, F1 and Tab/Enter.
	var key=InputEventKey.new()
	key.pressed=true
	key.ctrl_pressed=true
	key.keycode=KEY_F
	Input.parse_input_event(key)
	await get_tree().process_frame
	if not library_search.has_focus(): return false
	key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_1
	key.unicode=49
	Input.parse_input_event(key)
	await get_tree().process_frame
	if screen!="library" or not "1" in library_search.text: return false
	key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_ESCAPE
	Input.parse_input_event(key)
	await get_tree().process_frame
	if library_search.has_focus() or screen!="library": return false
	_action("libraryClear")
	focus_id="libraryCategory:battle"
	key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_ENTER
	_unhandled_key_input(key)
	if library_category!="battle": return false
	_action("libraryRelated","cores")
	_action("libraryGo","campaign")
	if screen!="campaign" or campaign_mode!="dungeon": return false
	key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_F1
	_unhandled_key_input(key)
	if screen!="library" or library_origin!="campaign": return false
	_action("nav:libraryReturn",library_origin)
	if screen!="campaign": return false
	# Reading must preserve an unconfirmed deployment and its edited draft.
	campaign_mode="stage"
	selected_stage=0
	_action("training")
	if screen!="deployment": return false
	var edited=draft.duplicate(true)
	_navigate("library")
	_action("nav:libraryReturn",library_origin)
	if screen!="deployment" or draft!=edited or deployment.is_empty(): return false
	_navigate("base")
	# Same snapshots/stock: catalog browsing never issues gameplay commands.
	if s.available!=inventory or s.arsenal.cores!=cores or s.seed!=seed: return false
	command({"type":"battle","stage":0,"training":true})
	await _settled()
	_action("battleReplay")
	battle_paused=false
	var before_step=battle_index
	_navigate("library")
	await get_tree().create_timer(0.2).timeout
	if not battle_paused or battle_index!=before_step: return false
	_action("nav:libraryReturn",library_origin)
	if screen!="battle" or battle_paused: return false
	_action("battleSkip")
	if not settlement_visible: return false
	_navigate("library")
	_action("libraryCategory:all","all")
	for size_px in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(size_px)
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for article in ["initiative","hit-evasion","research","auras-counters"]:
				_library_choose(article)
				_action("libraryTop")
				await _qa_capture(out,"v16-library-%s-%dx%d-%d"%[article,size_px.x,size_px.y,roundi(scale_value*100)])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	await _qa_capture(out,"v16-library-fullscreen")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280,720))
	ui_scale=1.0
	_library_choose("initiative")
	_action("libraryTop")
	var status={"categories":7,"articles":26,"search":"pass","scroll_isolation":"pass","keyboard":"pass","deployment_preserved":"pass","battle_pause_return":"pass","inventory_cores_seed_unchanged":"pass","resolutions":4,"scales":[100,120]}
	FileAccess.open(out.path_join("library.json"),FileAccess.WRITE).store_string(JSON.stringify(status,"  "))
	print("V16_LIBRARY_PASS: ",JSON.stringify(status))
	return true

func _v15_qa(out):
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v15-save.json"))})
	await _settled()
	print("V15_QA: repair confirmation and prepaid jobs")
	_navigate("repair")
	if info.repairAll.count!=15: return false
	await _qa_capture(out,"v15-repair-pending")
	command({"type":"repair","unitId":"tank_t7","count":2})
	await _settled()
	var q=info.repairAll.duplicate(true)
	if q.prepaid!=2 or q.count!=15: return false
	var crystal=s.wallet.crystal
	var inventory=s.available.duplicate(true)
	_action("repairAll")
	if not confirm_dialog.visible or not "立即" in confirm_dialog.dialog_text: return false
	await _qa_capture(out,"v15-repair-confirm")
	_cancel_action()
	confirm_dialog.hide()
	if s.wallet.crystal!=crystal or s.available!=inventory: return false
	_action("repairAll")
	_confirm_action()
	await _settled()
	if info.repairAll.count!=0 or s.wallet.crystal!=crystal-q.cost.crystal: return false
	for row in q.rows:
		if s.available[row.unitId]!=inventory[row.unitId]+row.count: return false
	await _qa_capture(out,"v15-repair-complete")
	print("V15_QA: mainline dual rewards and settlement recovery")
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v15-save.json"))})
	await _settled()
	if catalog.dungeons.size()!=16 or info.dungeonStatus[1].block=="": return false
	var cores=s.arsenal.cores.duplicate(true)
	command({"type":"dungeon","dungeonId":"core-0"})
	await _settled()
	_action("battleSkip")
	if not settlement_visible or report.winner!=0 or report.coreRewards.get("tank_core6")!=10 or report.coreRewards.get("tank_core7")!=2:
		print("V15_FAILED: first reward",settlement_visible,report.winner,report.get("coreRewards"))
		return false
	if s.arsenal.cores.tank_core6!=cores.tank_core6+10 or s.arsenal.cores.tank_core7!=cores.tank_core7+2: return false
	if info.dungeonStatus[1].block!="": return false
	await _qa_capture(out,"v15-settlement-repair")
	var historical_losses=report.casualties.duplicate(true)
	_action("repairAll")
	_confirm_action()
	await _settled()
	if info.repairAll.count!=0 or report.casualties!=historical_losses: return false
	cores=s.arsenal.cores.duplicate(true)
	_action("battleReplay")
	_action("battleSkip")
	await _settled()
	if s.arsenal.cores!=cores: return false
	_action("rematch")
	await _settled()
	_action("battleSkip")
	if report.coreRewards.tank_core6<2 or report.coreRewards.tank_core6>4 or report.coreRewards.tank_core7<0 or report.coreRewards.tank_core7>1: return false
	print("V15_QA: attributes, restored core artwork and window sizes")
	var original_size=get_window().size
	var captures=[]
	selected_class=0
	tier=7
	inventory_category="cores"
	inventory_owned=false
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["attributes","campaign","inventory","repair"]:
				_navigate(page)
				if page=="campaign":
					campaign_mode="dungeon"
					selected_dungeon=15 if scale_value==1.2 else 0
				if page=="attributes": attribute_scope="ceiling" if scale_value==1.2 else "unit"
				await _qa_capture(out,"v15-%s-%dx%d-%d"%[page,window_size.x,window_size.y,int(scale_value*100)])
				captures.append({"page":page,"window":[get_window().size.x,get_window().size.y],"scale":scale_value})
				if page=="campaign" and buttons.filter(func(b):return b.id.begins_with("dungeon:")).size()!=20: return false
				if page=="repair":
					var repair_button=buttons.filter(func(b):return b.id=="repairAll")[0]
					var back_button=buttons.filter(func(b):return b.id=="nav:industry")[0]
					if repair_button.rect.intersects(back_button.rect): return false
				if page=="attributes":
					var sheet=info.attributes[attribute_scope] if attribute_scope!="unit" else info.attributes.byUnit[_unit_id()]
					var total=sheet.base+sheet.get("capacity",0)
					for row in sheet.rows: total+=row.delta
					if total!=sheet.power: return false
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("attributes")
	_action("attributeScope:formation","formation")
	await _qa_capture(out,"v15-mixed-attributes")
	_action("attributeRules")
	await _qa_capture(out,"v15-attribute-rules")
	details_dialog.hide()
	_navigate("objectives")
	_action("fullBudget")
	await _settled()
	if not "随机" in details_text.text: return false
	await _qa_capture(out,"v15-core-budget")
	details_dialog.hide()
	get_window().size=original_size
	FileAccess.open(out.path_join("v15-regression.json"),FileAccess.WRITE).store_string(JSON.stringify({"instant_all_repair_cancel_confirm":"pass","prepaid_no_double_charge":"pass","settlement_repair_history_unchanged":"pass","sequential_unlock":"pass","dual_first_rewards":"pass","random_repeat_ranges":"pass","replay_no_rewards":"pass","power_ledger_exact":"pass","restored_core_art":"pass","captures":captures},"  "))
	return true

func _v14_qa(out):
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v14-save.json"))})
	await _settled()
	if catalog.stages.size()!=192 or catalog.chapters.size()!=12: return false
	_navigate("campaign")
	_action("campaignMode:stage","stage")
	_action("chapter:6",6)
	if selected_stage!=96: return false
	selected_stage=111
	await _qa_capture(out,"v14-chapter-seven")
	if buttons.filter(func(b):return b.id.begins_with("stage:")).size()!=16: return false
	_navigate("army")
	_action("formationPower")
	await _settled()
	if _formation_power(draft,true)!=int(info.power.readyMax): return false
	_action("formationTier")
	await _settled()
	if draft.any(func(st):return st!=null and catalog.units[st.unitId].tier!=7): return false
	_action("counterDetails")
	if not "+25%" in details_text.text or not "-20%" in details_text.text: return false
	await _qa_capture(out,"v14-counter-matrix")
	details_dialog.hide()
	_navigate("commandTraining")
	leadership_attempts=1
	var gold=s.wallet.gold
	var books=s.commander.books
	_action("buyBooks")
	if not confirm_dialog.visible or not "19" in confirm_dialog.dialog_text: return false
	_cancel_action()
	confirm_dialog.hide()
	if s.wallet.gold!=gold or s.commander.books!=books: return false
	_action("buyBooks")
	_confirm_action()
	await _settled()
	if s.wallet.gold!=gold-19 or s.commander.books!=books+1: return false
	leadership_attempts=10
	_action("trainGold")
	await _qa_capture(out,"v14-upgrade-confirm")
	_confirm_action()
	await _settled()
	if s.commander.leadership!=11 or s.wallet.gold!=gold-38 or s.lastLeadership.attempts!=1 or s.commander.books!=books+1: return false
	var initial_power=info.power.ceiling
	for id in ["initiativeSkill","extraFireSkill"]:
		_action(id)
		await _settled()
	if info.power.ceiling<=initial_power or info.unitStats.tank_t1.initiative!=103: return false
	# Retry runs a new formal battle from currently usable saved troops, without deployment.
	for target in [{"type":"battle","stage":0},{"type":"dungeon","dungeonId":catalog.dungeons[0].id}]:
		command(target)
		await _settled()
		if screen!="battle": return false
		_action("battleSkip")
		if not _battle_done() or not settlement_visible or not report.has("summary"): return false
		var old_id=report.id
		var old_books=s.commander.books
		_action("rematch")
		await _settled()
		if screen!="battle" or report.id==old_id or report.winner!=0 or s.commander.books!=old_books+1: return false
		battle_paused=true
		var settled_books=s.commander.books
		_action("battleSkip")
		_action("battleReplay")
		await _settled()
		if s.commander.books!=settled_books: return false
		_action("battleSkip")
	await _qa_capture(out,"v14-retry-settlement")
	# True independent failures: 300 unsuccessful attempts, no threshold guarantee.
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v14-probability-save.json"))})
	await _settled()
	_navigate("commandTraining")
	books=s.commander.books
	leadership_attempts=100
	for i in range(3):
		_action("trainBooks")
		_confirm_action()
		await _settled()
		if s.commander.leadership!=119 or s.lastLeadership.success: return false
	if s.commander.books!=books-300 or info.leadershipQuote.chance!=10: return false
	await _qa_capture(out,"v14-independent-failures")
	var original_size=get_window().size
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["campaign","commandTraining","army","doctrine"]:
				_navigate(page)
				if page=="campaign": _action("campaignMode:stage","stage")
				await _settled()
				await _qa_capture(out,"v14-%s-%dx%d-%d"%[page,window_size.x,window_size.y,int(scale_value*100)])
				if page=="campaign" and buttons.filter(func(b):return b.id.begins_with("stage:")).size()!=16: return false
				captures.append({"page":page,"window":[get_window().size.x,get_window().size.y],"scale":scale_value})
	# A complete step includes the extra attack and then stops before the opponent.
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v10-fixtures.json")))
	open_report(fixtures.extra)
	_step_action()
	if not last_hit.get("extra",false) or pending_hit or report.events[battle_index].side==0: return false
	open_report(JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v14-asymmetric.json"))))
	battle_paused=true
	for i in range(3): _step_action()
	if last_hit.round!=1 or last_hit.side!=1 or last_hit.from!=2: return false
	await _qa_capture(out,"v14-asymmetric-turns")
	_report_details()
	if not "少阵位一方等待" in details_text.text: return false
	await _qa_capture(out,"v14-round-log")
	details_dialog.hide()
	ui_scale=1.0
	get_window().size=original_size
	FileAccess.open(out.path_join("v14-regression.json"),FileAccess.WRITE).store_string(JSON.stringify({"chapters":7,"stages":112,"power_and_tier_arrangement":"pass","counter_percentages":"pass","purchase_cancel_and_19gold":"pass","batch_success_actual_cost":"pass","commander_tactics_power":"pass","retry_without_deployment":"pass","replay_no_rewards":"pass","independent_300_failures":"pass","step_includes_combo":"pass","short_side_waits":"pass","captures":captures},"  "))
	return true

func _v13_qa(out):
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v13-save.json"))})
	await _settled()
	_set_quantity(10)
	_navigate("repair")
	if repair_unit!="tank_t1" or quantity!=7 or quantity_input.text!="7":
		print("V13_FAILED: default repair quantity",repair_unit,quantity)
		return false
	_set_quantity(10)
	if not "超出 3" in _disabled_reason("repairStart",null): return false
	request({"op":"tick"})
	await _settled()
	if quantity!=10: return false
	await _qa_capture(out,"v13-repair-invalid")
	_action("repairUnit:tank_destroyer_t1","tank_destroyer_t1")
	if quantity!=6: return false
	_action("repairUnit:tank_t1","tank_t1")
	var available=s.available.tank_t1
	_action("repairStart")
	await _settled()
	if quantity!=0 or s.damaged.tank_t1!=0: return false
	_action("rest:60",60)
	await _settled()
	if not confirm_dialog.visible or rest_preview.repaired!=7: return false
	await _qa_capture(out,"v13-rest-preview")
	_confirm_action()
	await _settled()
	if s.available.tank_t1!=available+7 or progress_report.repaired!=7: return false
	_navigate("repair")
	_action("repairUnit:tank_destroyer_t1","tank_destroyer_t1")
	if quantity!=6: return false
	_action("repairMax")
	if quantity!=6: return false
	available=s.available.tank_destroyer_t1
	_action("repairStart")
	await _settled()
	command({"type":"rest","minutes":60})
	await _settled()
	if s.available.tank_destroyer_t1!=available+6 or s.damaged.tank_destroyer_t1!=0: return false
	# Freeze archive row identity while a newer record arrives.
	_navigate("reports")
	var first=report_rows[0].id
	command({"type":"battle","stage":0,"training":true})
	await _settled()
	screen="reports"
	if report_rows[0].id!=first or s.reports[0].id==first: return false
	report_type="dungeon"
	if _filtered_reports().size()!=1 or _filtered_reports()[0].coreRewards.is_empty(): return false
	report_type="all"
	report_result="loss"
	if not _filtered_reports().all(func(r):return r.winner==1): return false
	report_result="all"
	_action("reportRefresh")
	if report_rows[0].id!=s.reports[0].id: return false
	# Native preset management routes and an old save without honors.
	command({"type":"presetSave","name":"战斗预设"})
	await _settled()
	command({"type":"presetSave","name":"采集预设"})
	await _settled()
	_navigate("presets")
	_action("presetRename",0)
	name_input.text="装甲突击队"
	_text_confirmed()
	text_dialog.hide()
	await _settled()
	if s.presets[0].name!="装甲突击队": return false
	draft[0]=null
	dirty=true
	_action("presetLoad:0",0)
	if not confirm_dialog.visible or not dirty: return false
	_cancel_action()
	confirm_dialog.hide()
	if draft[0]!=null or not dirty: return false
	_action("presetLoad:0",0)
	_confirm_action()
	await _settled()
	if dirty or draft[0]==null: return false
	var original_size=get_window().size
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("v13-save.json"))})
	await _settled()
	command({"type":"presetSave","name":"装甲突击队"})
	await _settled()
	selected_building="hq"
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["repair","reports","objectives","presets","army","base","world"]:
				_navigate(page)
				await _settled()
				await _qa_capture(out,"v13-%s-%dx%d-%d"%[page,window_size.x,window_size.y,int(scale_value*100)])
				captures.append({"page":page,"window":[get_window().size.x,get_window().size.y],"scale":scale_value})
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	screen="objectives"
	_action("fullBudget")
	await _settled()
	if not details_dialog.visible or not "按均值估算" in details_text.text: return false
	await _qa_capture(out,"v13-core-budget")
	details_dialog.hide()
	_navigate("world")
	_action("scout")
	await _settled()
	_action("scoutDetails")
	if not "阵位 6" in details_text.text: return false
	await _qa_capture(out,"v13-scout-details")
	details_dialog.hide()
	get_window().size=Vector2i(1180,680)
	ui_scale=1.2
	_begin_world_deployment("gather")
	await _qa_capture(out,"v13-deployment-small")
	deployment_enemy=true
	await _qa_capture(out,"v13-enemy-small")
	_action("deploymentCancel")
	_action("rest:60",60)
	await _settled()
	await _qa_capture(out,"v13-rest-preview-small")
	_cancel_action()
	confirm_dialog.hide()
	open_report(JSON.parse_string(FileAccess.get_file_as_string(out.path_join("v12-battle.json"))))
	battle_paused=true
	_step_action()
	await _qa_capture(out,"v13-battle-small")
	_action("battleSkip")
	await _qa_capture(out,"v13-settlement-small")
	ui_scale=1.0
	# Test desktop fullscreen transition without touching the player's preferences.
	_toggle_fullscreen()
	await get_tree().create_timer(0.2).timeout
	await _qa_capture(out,"v13-fullscreen")
	_toggle_fullscreen()
	get_window().size=original_size
	FileAccess.open(out.path_join("v13-regression.json"),FileAccess.WRITE).store_string(JSON.stringify({"repair_7_then_6":"pass","manual_overlimit_reason":"pass","rest_preview_and_completion":"pass","archive_anchor_and_filters":"pass","preset_rename":"pass","budget":"pass","intel_details":"pass","fullscreen":"pass","captures":captures},"  "))
	return true
func _district_action(id, data):
	if id.begins_with("district:"):
		district_building={"hq":"hq","research":"lab","industry":"factory","resources":"iron"}.get(str(data),"hq")
		_navigate("command_zone" if data in ["hq","research"] else str(data))
	elif id.begins_with("sceneBuilding:"):
		district_building=str(data)
	elif id=="sceneFunction":
		if district_building in ["factory","factory2","refit"]:
			selected_factory=district_building
			production_mode="refit" if district_building=="refit" else "produce"
		_navigate(str(data))
	elif id=="warehouseProtection": _protection_details()
	elif id in ["chapterPage","chapterPagePrev"]: campaign_chapter_page=int(data)
	elif id in ["coreChapterPage","coreChapterPagePrev"]: core_chapter_page=int(data)
	elif id=="baseBuildPrev": base_build_page=maxi(0,base_build_page-1)
	elif id=="baseBuildNext": base_build_page+=1
	elif id.begins_with("constructUpgrade:"):
		for row in info.construction:
			if row.id==data:
				var action={"type":"upgrade","building":data} if catalog.buildingNames.has(data) else {"type":"facilityUpgrade","facility":data}
				_confirm(action,"%s：Lv.%d → Lv.%d\n材料：%s\n预计 %s\n确认后直接在当前页面开始施工。"%[row.name,row.level,row.level+1,_cost_text(row.cost),_eta(row.duration)])
	elif id.begins_with("constructView:"):
		district_building=str(data)
		_navigate("industry" if data in ["factory","factory2","refit"] else "command_zone" if data in ["hq","lab"] else "resources")
	elif id.begins_with("dispatchTab:"):
		dispatch_tab=str(data)
		queue_page=0
	elif id.begins_with("dispatchResearch:"):
		var q=info.researchQuotes[data]
		_confirm({"type":"research","tech":data},"%s 升至 %d 级\n材料：%s\n等待 %s · 研究 %s\n按科研队列顺序开工。"%[catalog.techNames[data],s.tech[data]+1,_cost_text(q.unitCost),_time(q.waitMs),_eta(q.duration)])
	elif id.begins_with("dispatchTechView:"):
		_dispatch_project({"kind":"research","target":data})
	elif id.begins_with("dispatchClass:"):
		selected_class=int(data)
		if dispatch_selected=="repair": _validate_dispatch_repair(true)
	elif id.begins_with("dispatchTier:"):
		tier=int(data)
		if dispatch_selected=="repair": _validate_dispatch_repair(true)
	elif id=="dispatchMax": _set_quantity(int(_dispatch_quote().max))
	elif id=="dispatchSubmit":
		var mode="repair" if dispatch_selected=="repair" else "refit" if dispatch_selected=="refit" else "produce"
		var q=_dispatch_quote()
		var action={"type":mode,"unitId":_unit_id(),"count":quantity}
		if mode!="repair": action.facility=dispatch_selected
		_confirm(action,"%s ×%d\n材料：%s\n%s\n等待 %s · 本单 %s\n1个工作位 + 3个等待位，按顺序交付。"%[catalog.units[_unit_id()].name,quantity,_cost_text(q.unitCost,quantity),"原车："+catalog.units[q.sourceUnitId].name+" ×%d"%quantity if q.sourceUnitId!="" else "核心："+catalog.coreNames[q.coreCost.id]+" ×%d"%quantity if q.has("coreCost") else "无需原车或核心",_time(q.waitMs),_eta(_effective_time(q.duration*quantity))])
	elif id=="prestigePrev":
		prestige_page=maxi(0,prestige_page-1)
		request({"op":"tick"})
	elif id=="prestigeNext":
		prestige_page+=1
		request({"op":"tick"})
	elif id=="prestigeCurrent":
		prestige_page=int((info.prestige.level-1)/10)
		request({"op":"tick"})
	else: return false
	return true

func _construction_block(row):
	return row.block if row.block!="" else _missing_resources(row.cost)

func _upgrade_progress(building, pos: Vector2, width):
	for job in info.jobs:
		if job.kind in ["building","facility"] and job.target==building:
			_fit_text("升级剩余 "+_time(job.remainingMs),pos+Vector2(0,22),width-159,15,GREEN)
			_button("accelerate:"+str(int(job.seq)),"免费完成" if job.acceleration==0 else "%d 金币加速"%job.acceleration,Rect2(pos.x+width-151,pos.y,151,31),{"seq":job.seq},false,s.wallet.gold>=job.acceleration and not _command_pending())
			return

func _construction_card(row, rect: Rect2, compact=false):
	_panel(rect,Color("172522"),GREEN if row.booked!=null else LINE)
	var p=rect.position+Vector2(12,0)
	var maxed=row.level>=int(catalog.MAX_LEVEL)
	_fit_text(row.name+" · Lv.%d%s"%[row.level," / 满级" if maxed else ""],p+Vector2(0,24),rect.size.x-24,19,TEXT,true)
	var status="已满级 · 可查看设施收益" if maxed else "施工中 · 剩余 "+_time(row.booked.remainingMs) if row.booked!=null else "升级 %s · %s"%[_eta(row.duration),_cost_text(row.cost)]
	_fit_text(status,p+Vector2(0,50 if compact else 53),rect.size.x-24,15,GOLD)
	var block=_construction_block(row)
	if compact:
		_button("constructUpgrade:"+row.id,"施工中" if row.booked!=null else "已满级" if maxed else "直接升级",Rect2(p.x,rect.position.y+63,164,31),row.id,true,block=="" and not _command_pending())
		_button("constructView:"+row.id,"设施详情 →",Rect2(p.x+175,rect.position.y+63,164,31),row.id)
		if row.booked!=null: _upgrade_progress(row.id,p+Vector2(0,104),rect.size.x-24)
		else: _fit_text(block if block!="" else "可直接升级，也可查看设施",p+Vector2(0,126),rect.size.x-24,14,MUTED)
	else:
		_fit_text(block if block!="" else "升级后立即刷新设施与调度信息",p+Vector2(0,79),660,15,RED if block!="" and not maxed else MUTED)
		_button("constructUpgrade:"+row.id,"施工中" if row.booked!=null else "已满级" if maxed else "直接升级",Rect2(rect.end.x-396,rect.position.y+12,180,31),row.id,true,block=="" and not _command_pending())
		_button("constructView:"+row.id,"设施详情 →",Rect2(rect.end.x-202,rect.position.y+12,185,31),row.id)
		if row.booked!=null: _upgrade_progress(row.id,Vector2(rect.end.x-396,rect.position.y+51),379)

func _draw_base_construction():
	_text("基地建设 · 设施清单",Vector2(1210,175),25,TEXT,true)
	_fit_text("工作 %d / %d · 升级无需离开基地"%[info.queues.building.active,info.queues.building.slots],Vector2(1210,201),375,16,GOLD)
	_text("滚轮浏览设施 · 升级后保持当前位置",Vector2(1210,786),14,MUTED)
	_button("basePanel:dispatch","返回全部作业",Rect2(1207,797,377,31),"dispatch")

func _draw_base_research():
	_text("科研中心 · 科技清单",Vector2(1210,175),25,TEXT,true)
	_fit_text("工作 %d/1 · 等待 %d/3 · 在此直接研究"%[info.queues.research.active,info.queues.research.waiting],Vector2(1210,201),375,16,GOLD)
	_text("滚轮浏览科技 · 操作后保持当前位置",Vector2(1210,786),14,MUTED)
	_button("basePanel:dispatch","返回全部作业",Rect2(1207,797,377,31),"dispatch")

func _draw_resource_zone():
	_draw_district_scene("resources")

func _dispatch_quote():
	var stats=info.unitStats[_unit_id()]
	return stats.repair if dispatch_selected=="repair" else stats.refit if dispatch_selected=="refit" else stats.produce2 if dispatch_selected=="factory2" else stats.produce

func _validate_dispatch_repair(reset):
	var maximum=int(_dispatch_quote().max)
	if reset or dispatch_repair_unit!=_unit_id(): _set_quantity(mini(10,maximum))
	elif maximum!=dispatch_repair_limit: _set_quantity(clampi(quantity,1,maximum) if maximum>0 else 0)
	dispatch_repair_limit=maximum
	dispatch_repair_unit=_unit_id()

func _dispatch_submit_block():
	var q=_dispatch_quote()
	if q.block!="": return q.block
	if q.busy: return "1个工作位与3个等待位已满；先等待交付或取消订单"
	if quantity<1: return "请输入至少1辆"
	if quantity>q.max:
		var missing=_missing_resources(q.unitCost,quantity)
		if missing!="": return missing
		if q.has("coreCost") and s.arsenal.cores[q.coreCost.id]<quantity: return "%s缺%d个 → 核心行动"%[catalog.coreNames[q.coreCost.id],quantity-s.arsenal.cores[q.coreCost.id]]
		if q.sourceUnitId!="" and s.available[q.sourceUnitId]<quantity: return "原型车缺%d辆 → 制造工厂"%(quantity-s.available[q.sourceUnitId])
		return "数量超限，当前最多%d辆"%q.max
	return ""

func _research_job_button(job, rect):
	if job.waiting:
		_button("researchWaiting:"+str(int(job.seq)),"排队中 · 等待开工",rect,null,false,false)
	else:
		var affordable=s.wallet.gold>=job.acceleration
		var label="%s 金币加速"%_amount(job.acceleration) if affordable else "缺 %s 金币"%_amount(job.acceleration-s.wallet.gold)
		_button("accelerate:research:"+str(int(job.seq)),label,rect,{"seq":int(job.seq)},true,affordable and not _command_pending())

func _draw_dispatch_arrange(station):
	if station.id in ["building","research"]:
		var rows=info.construction if station.id=="building" else catalog.researchTree
		var pages=maxi(1,ceili(rows.size()/4.0))
		queue_page=clampi(queue_page,0,pages-1)
		for i in range(mini(4,rows.size()-queue_page*4)):
			var row=rows[queue_page*4+i]
			var rect=Rect2(406,375+i*98,1156,91)
			if station.id=="building": _construction_card(row,rect)
			else:
				var q=info.researchQuotes[row.id]
				var booked=q.booked
				var block=q.block if q.block!="" else "科研等待队列已满" if info.queues.research.full else _missing_resources(q.unitCost)
				_panel(rect)
				_fit_text(catalog.techNames[row.id]+" · Lv.%d / 120"%s.tech[row.id],rect.position+Vector2(15,25),710,20,TEXT,true)
				_fit_text(_research_gain_text(row.id,q)+" · "+_eta(q.duration),rect.position+Vector2(15,52),710,16,GOLD)
				if booked!=null:
					var status="等待 %s · 预计完成 %s"%[_time(booked.waitMs),_time(booked.remainingMs)] if booked.waiting else "研究中 · 剩余 "+_time(booked.remainingMs)
					_fit_text(status+" · 材料已支付",rect.position+Vector2(15,77),710,16,GOLD if booked.waiting else GREEN)
					_research_job_button(booked,Rect2(1172,rect.position.y+43,173,36))
				else:
					_fit_text(block if block!="" else _cost_text(q.unitCost),rect.position+Vector2(15,77),710,15,RED if block!="" else MUTED)
					_button("dispatchResearch:"+row.id,"直接研究",Rect2(1172,rect.position.y+43,173,36),row.id,true,block=="" and not _command_pending())
				_button("dispatchTechView:"+row.id,"科技树 →",Rect2(1359,rect.position.y+43,185,36),row.id)
		_button("queuePrev","上一页",Rect2(1243,791,130,35),null,false,queue_page>0)
		_button("queueNext","%d/%d 下一页"%[queue_page+1,pages],Rect2(1387,791,174,35),null,false,queue_page<pages-1)
		return
	if station.id=="expeditions": return
	for i in range(4): _button("dispatchClass:"+str(i),catalog.classNames[CLASSES[i]],Rect2(425+i*282,384,270,40),i,selected_class==i)
	for i in range(7): _button("dispatchTier:"+str(i+1),"%d阶"%(i+1),Rect2(425+i*161,438,147,35),i+1,tier==i+1)
	var q=_dispatch_quote()
	var u=catalog.units[_unit_id()]
	var st=info.unitStats[u.unitId]
	_image(u.unitId,Rect2(447,490,395,244))
	_text(u.name,Vector2(449,767),25,TEXT,true)
	_fit_text("攻击 %s · 生命 %s · 待命 %d · 待修 %d"%[_amount(st.attack),_amount(st.hp),s.available[u.unitId],s.damaged[u.unitId]],Vector2(449,803),1090,17,GOLD)
	_fit_text(_cost_text(q.unitCost,quantity),Vector2(903,517),633,18,GOLD)
	_fit_text("单辆 %s · 整批 %s"%[_time(q.duration),_time(q.duration*quantity)],Vector2(903,544),633,17,TEXT)
	_fit_text("等待 %s · 减免后工时 %s · 交付 %s"%[_time(q.waitMs),_eta(_effective_time(q.duration*quantity)),_eta(q.waitMs+_effective_time(q.duration*quantity))],Vector2(903,569),633,15,MUTED)
	_button("qtyminus","−",Rect2(1010,584,62,42),-1)
	_button("qtyplus","+",Rect2(1280,584,62,42),1)
	_button("dispatchMax","MAX %d"%q.max,Rect2(1360,584,173,42))
	_fit_text("原车："+catalog.units[q.sourceUnitId].name+" ×%d"%quantity if q.sourceUnitId!="" else "每种车型一单 · 订单创建时扣料",Vector2(903,659),633,17,MUTED)
	if q.has("coreCost"): _fit_text(catalog.coreNames[q.coreCost.id]+" %d / %d"%[s.arsenal.cores[q.coreCost.id],quantity],Vector2(903,690),633,17,GOLD)
	var block=_dispatch_submit_block()
	_fit_text(block if block!="" else "确认后加入当前工位，不离开调度界面",Vector2(903,719),633,16,RED if block!="" else GREEN)
	_button("dispatchSubmit","确认送修" if station.id=="repair" else "确认改装" if station.id=="refit" else "确认生产",Rect2(903,735,632,39),null,true,block=="" and not _command_pending())

func _draw_prestige():
	_title("军衔与声望","OFFICER / HONOR PROGRESSION")
	var h=info.prestige
	_panel(Rect2(40,205,495,590),Color("182820"),GOLD.darkened(0.5))
	_image("emblem",Rect2(175,225,220,182))
	_text(h.rank+" · 声望 Lv.%d"%h.level,Vector2(66,446),26,TEXT,true)
	_fit_text("累计声望 "+QuantityFormat.exact(h.total),Vector2(66,490),440,21,GOLD)
	_fit_text("已满级" if h.next==null else "升级需累计 %s · 还差 %s"%[QuantityFormat.exact(h.next),QuantityFormat.exact(h.remaining)],Vector2(66,530),440,18,TEXT)
	_bar(Rect2(66,550,440,8),1.0 if h.next==null else clampf((h.total-h.floor)/maxf(1,h.next-h.floor),0,1),GREEN)
	_text("全队攻击 +%.1f%% · 生命 +%.1f%%"%[h.bonusBps/100.0,h.bonusBps/100.0],Vector2(66,599),20,GREEN)
	_fit_text("统率培养上限 %d · 当前统率 %d"%[h.trainingCap,s.commander.leadership],Vector2(66,638),440,19,TEXT)
	_fit_text("每升1级，攻击/生命 +0.1%；120级后仍增长。",Vector2(66,684),440,16,MUTED)
	_fit_text("旧档统率资格保留，不补发声望或军衔属性。",Vector2(66,717),440,16,MUTED)
	_fit_text("来源：战役、核心行动、世界行动、每日补给。",Vector2(66,754),440,16,GOLD)
	var labels=["声望级 / 军衔","累计门槛","升下级还需*","攻/生命加成","统率满编/格"]
	var xs=[578,872,1050,1232,1417]
	for i in range(labels.size()): _text(labels[i],Vector2(xs[i],240),16,GOLD)
	for i in range(10):
		var row=h.levels[i]
		var y=279+i*44
		_panel(Rect2(557,y-26,1003,41),Color("344132") if row.level==h.level else PANEL,LINE)
		var vals=["%d · %s"%[row.level,row.rank],QuantityFormat.exact(row.required),"满级" if row.next==null else QuantityFormat.exact(row.next-row.required),"+%.1f%%"%(row.bonusBps/100.0),str(int(row.cap))]
		for c in range(vals.size()): _fit_text(vals[c],Vector2(xs[c],y),278 if c==0 else 169,18,TEXT)
	_fit_text("* 从该级起点升到下一级的声望；统率容量需实际培养后获得。",Vector2(574,741),964,16,MUTED)
	_button("prestigeCurrent","定位当前等级",Rect2(574,763,285,39))
	_button("prestigePrev","上一页",Rect2(1125,763,180,39),null,false,prestige_page>0)
	_button("prestigeNext","第 %d 页 · 下一页"%(prestige_page+1),Rect2(1320,763,240,39),null,false,true)

func _workstations26_qa(out):
	if "smoke" not in save_root:
		print("V26_FAILED: \"smoke\" not in save_root")
		return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	if s.is_empty() or info.queues.repair.waitingSlots!=3:
		print("V26_FAILED: s.is_empty() or info.queues.repair.waitingSlots!=3")
		return false
	print("V26: imported")
	_navigate("base")
	if not await _dispatch_qa_click("dispatchOpen:building"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchOpen:building\")")
		return false
	if screen!="base" or base_panel!="construction":
		print("V26_FAILED: screen!=\"base\" or base_panel!=\"construction\"")
		return false
	await _qa_capture(out,"construction-before")
	if not await _dispatch_qa_click("constructUpgrade:hq"):
		print("V26_FAILED: not await _dispatch_qa_click(\"constructUpgrade:hq\")")
		return false
	await _qa_capture(out,"construction-confirm")
	if not confirm_dialog.visible:
		print("V26_FAILED: not confirm_dialog.visible")
		return false
	_confirm_action()
	confirm_dialog.hide()
	await _settled()
	if screen!="base" or not s.jobs.has("building"):
		print("V26_FAILED: screen!=\"base\" or not s.jobs.has(\"building\")")
		return false
	if not await _dispatch_qa_click("district:resources"):
		print("V26_FAILED: not await _dispatch_qa_click(\"district:resources\")")
		return false
	if screen!="resources":
		print("V26_FAILED: screen!=\"resources\"")
		return false
	await _qa_capture(out,"resources")
	if not await _dispatch_qa_click("constructView:iron"):
		print("V26_FAILED: not await _dispatch_qa_click(\"constructView:iron\")")
		return false
	if screen!="base" or selected_building!="iron":
		print("V26_FAILED: screen!=\"base\" or selected_building!=\"iron\"")
		return false
	if not await _dispatch_qa_click("district:industry"):
		print("V26_FAILED: not await _dispatch_qa_click(\"district:industry\")")
		return false
	if screen!="industry":
		print("V26_FAILED: screen!=\"industry\"")
		return false
	print("V26: districts and direct building")
	_navigate("base")
	if not await _dispatch_qa_click("dispatchOpen:factory"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchOpen:factory\")")
		return false
	if not await _dispatch_qa_click("dispatchTab:arrange"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchTab:arrange\")")
		return false
	selected_class=0
	tier=5
	_set_quantity(100)
	await _qa_capture(out,"production-direct")
	for i in range(4):
		if not await _dispatch_qa_click("dispatchSubmit"):
			print("V26_FAILED: not await _dispatch_qa_click(\"dispatchSubmit\")")
			return false
		if not confirm_dialog.visible:
			print("V26_FAILED: not confirm_dialog.visible")
			return false
		_confirm_action()
		confirm_dialog.hide()
		await _settled()
	if _dispatch_station("factory").waiting!=3 or _dispatch_submit_block()=="":
		print("V26_FAILED: _dispatch_station(\"factory\").waiting!=3 or _dispatch_submit_block()==\"\"")
		return false
	if not await _dispatch_qa_click("dispatchDestination"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchDestination\")")
		return false
	if screen!="factory" or selected_factory!="factory":
		print("V26_FAILED: screen!=\"factory\" or selected_factory!=\"factory\"")
		return false
	_navigate("queues")
	if not await _dispatch_qa_click("dispatchSelect:research"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchSelect:research\")")
		return false
	if not await _dispatch_qa_click("dispatchTab:arrange"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchTab:arrange\")")
		return false
	if not await _dispatch_qa_click("dispatchResearch:resourceOutput"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchResearch:resourceOutput\")")
		return false
	_confirm_action()
	confirm_dialog.hide()
	await _settled()
	if not s.jobs.has("research"):
		print("V26_FAILED: not s.jobs.has(\"research\")")
		return false
	print("V26: direct production and research")
	request({"op":"report","id":s.reports[0].id,"summaryOnly":true})
	await _settled()
	_action("battleSkip")
	var historical=JSON.stringify(report)
	var q=info.repairAll.duplicate(true)
	var stock=JSON.stringify(s.available)
	var crystal=s.wallet.crystal
	var quoted_at=s.now
	if q.rows.size()!=4 or q.remainingCount<=0:
		print("V26_FAILED: q.rows.size()!=4 or q.remainingCount<=0")
		return false
	if not await _dispatch_qa_click("repairAll"):
		print("V26_FAILED: not await _dispatch_qa_click(\"repairAll\")")
		return false
	await _qa_capture(out,"settlement-repair-confirm")
	if not confirm_dialog.dialog_text.contains("按下列顺序"):
		print("V26_FAILED: not confirm_dialog.dialog_text.contains(\"按下列顺序\")")
		return false
	_confirm_action()
	confirm_dialog.hide()
	await _settled()
	if JSON.stringify(s.available)!=stock or absf(s.wallet.crystal-(crystal-q.cost.crystal+info.rates.crystal*(s.now-quoted_at)/3600000.0))>2:
		print("V26_FAILED: JSON.stringify(s.available)!=stock or absf(s.wallet.crystal-(crystal-q.cost.crystal+info.rates.crystal*(s.now-quoted_at)/3600000.0))>2")
		return false
	if info.queues.repair.active!=1 or info.queues.repair.waiting!=3:
		print("V26_FAILED: info.queues.repair.active!=1 or info.queues.repair.waiting!=3")
		return false
	if JSON.stringify(report)!=historical:
		print("V26_FAILED: JSON.stringify(report)!=historical")
		return false
	_navigate("repair")
	await _qa_capture(out,"repair-full")
	if _repair_all_ready() or not _disabled_reason("repairAll",null).contains("已满"):
		print("V26_FAILED: _repair_all_ready() or not _disabled_reason(\"repairAll\",null).contains(\"已满\")")
		return false
	_navigate("queues")
	if not await _dispatch_qa_click("dispatchSelect:repair"):
		print("V26_FAILED: not await _dispatch_qa_click(\"dispatchSelect:repair\")")
		return false
	var cancelled=_dispatch_station("repair").rows[2]
	if not await _dispatch_qa_click("cancel:"+str(int(cancelled.seq))):
		print("V26_FAILED: not await _dispatch_qa_click(\"cancel:\"+str(int(cancelled.seq)))")
		return false
	_confirm_action()
	confirm_dialog.hide()
	await _settled()
	if info.queues.repair.waiting!=2 or s.damaged[cancelled.target]!=cancelled.total:
		print("V26_FAILED: info.queues.repair.waiting!=2 or s.damaged[cancelled.target]!=cancelled.total")
		return false
	_navigate("repair")
	if not await _dispatch_qa_click("repairAll"):
		print("V26_FAILED: not await _dispatch_qa_click(\"repairAll\")")
		return false
	_confirm_action()
	confirm_dialog.hide()
	await _settled()
	if info.queues.repair.waiting!=3:
		print("V26_FAILED: info.queues.repair.waiting!=3")
		return false
	print("V26: settlement and workshop queue same repairs")
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			var suffix="-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)]
			for page in ["base","resources","industry","commander","commandTraining","prestige","vip"]:
				_navigate(page)
				if page=="prestige": _action("prestigeCurrent")
				await _qa_capture(out,page+suffix)
				captures.append(page+suffix)
			_navigate("base")
			_action("dispatchOpen:building","building")
			await _qa_capture(out,"construction"+suffix)
			_navigate("queues")
			_action("dispatchSelect:repair","repair")
			await _qa_capture(out,"repair-queue"+suffix)
			_action("dispatchSelect:research","research")
			_action("dispatchTab:arrange","arrange")
			await _qa_capture(out,"research-direct"+suffix)
			_action("dispatchSelect:factory2","factory2")
			_action("dispatchTab:arrange","arrange")
			await _qa_capture(out,"factory-direct"+suffix)
	command({"type":"rest","minutes":480})
	await _settled()
	if info.queues.repair.active!=0 or info.queues.repair.waiting!=0:
		print("V26_FAILED: info.queues.repair.active!=0 or info.queues.repair.waiting!=0")
		return false
	for row in q.rows:
		if s.available[row.unitId]<row.count:
			print("V26_FAILED: s.available[row.unitId]<row.count")
			return false
	var saved=JSON.stringify(s.available)
	request({"op":"load","id":s.id})
	await _settled()
	if JSON.stringify(s.available)!=saved:
		print("V26_FAILED: JSON.stringify(s.available)!=saved")
		return false
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("base")
	_toggle_fullscreen()
	await _qa_capture(out,"fullscreen")
	_toggle_fullscreen()
	get_window().size=Vector2i(1280,720)
	FileAccess.open(out.path_join("workstations26-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"districts":4,"direct_build_on_base":true,"production_one_plus_three":true,"direct_research":true,"settlement_repair_timed":true,"batch_cancel_refund":true,"history_unchanged":true,"repair_rest_reload":true,"resolutions":4,"scales":[100,120],"fullscreen":true,"save_root":save_root,"captures":captures},"  "))
	return true

func _materials27_fail(message):
	print("V27_FAILED: ",message)
	return false

func _materials27_qa(out):
	if "smoke" not in save_root: return _materials27_fail("save isolation")
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	if s.is_empty(): return _materials27_fail("import")
	_navigate("commandTraining")
	for id in ["skill","initiativeSkill","extraFireSkill"]:
		if not await _dispatch_qa_click(id): return _materials27_fail("enabled "+id)
		# Simulate another press before the asynchronous command response.
		_disabled_help(id,null)
		if screen!="commandTraining": return _materials27_fail("pending navigation")
		await _settled()
	if s.commander.skillPoints!=0 or s.commander.attackSkill!=80: return _materials27_fail("skill state")
	for page in ["commandTraining","commander"]:
		_navigate(page)
		for i in range(6):
			if not await _dispatch_qa_click("skill",true): return _materials27_fail("disabled skill")
			await _settled()
			if screen!=page: return _materials27_fail("disabled navigation")
	# Force a low visible balance on the isolated display model, after live commands.
	# No persisted profile is edited; this reproduces reward > wallet regardless of offline accrual.
	poll=-10000
	s.wallet.crystal=1
	var original_wallet=s.wallet.duplicate(true)
	if _resource_color("crystal",1520,false)==RED or _resource_color("crystal",1520,true)!=RED: return _materials27_fail("reward/cost coloring")
	if info.researchQuotes.attack.unitCost.oil<=0 or info.researchQuotes.attack.unitCost.titanium<=0: return _materials27_fail("research inputs")
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["campaign","research","factory","commandTraining"]:
				selected_stage=99
				campaign_mode="campaign"
				selected_tech="attack"
				research_branch="combat"
				tier=7
				selected_class=0
				_navigate(page)
				var name="%s-%dx%d-%d"%[page,window_size.x,window_size.y,roundi(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("combat-fixtures.json")))
	muted=false
	var checked=[]
	for cls in CLASSES:
		var fixture=fixtures.filter(func(f):return f.id=="destroy-"+cls)[0]
		for speed in [1,2,4]:
			open_report(fixture)
			battle_paused=true
			battle_speed=speed
			for step in range(400):
				if _battle_done(): break
				_battle_step(0.025*speed)
			if not _battle_done(): return _materials27_fail("death playback")
			if battle_audio_events.filter(func(e):return e.key=="vehicle_destroyed").size()!=1: return _materials27_fail("death sound "+cls)
			if battle_audio_events.filter(func(e):return e.key==cls+"_impact").size()!=1: return _materials27_fail("impact sound "+cls)
			var impact_voice=battle_voices.slice(4,12).filter(func(v):return v.stream==battle_audio[cls+"_impact"] and v.has_stream_playback())
			var death_voice=battle_voices.slice(12,16).filter(func(v):return v.has_stream_playback())
			if impact_voice.is_empty() or death_voice.is_empty(): return _materials27_fail("separate audio voices")
			checked.append({"class":cls,"speed":speed,"events":battle_audio_events.duplicate(true)})
			if cls=="rocket" and battle_craters.size()!=5: return _materials27_fail("ground craters")
		open_report(fixture)
		_seek_battle_end()
		if not battle_audio_events.is_empty(): return _materials27_fail("skip silence")
	if not await _rocket_live_qa(out): return false
	# Misses and nonlethal hits must not use the destruction clip.
	for fixture_id in ["rocket-miss","rocket-one-0"]:
		open_report(fixtures.filter(func(f):return f.id==fixture_id)[0])
		battle_paused=true
		_battle_step(1.8)
		if battle_audio_events.any(func(e):return e.key=="vehicle_destroyed"): return _materials27_fail("false destruction")
		if fixture_id=="rocket-miss" and battle_audio_events.any(func(e):return e.key=="rocket_impact"): return _materials27_fail("miss impact")
	muted=true
	_stop_battle_audio()
	_navigate("commandTraining")
	_toggle_fullscreen()
	await _qa_capture(out,"skills-fullscreen")
	_toggle_fullscreen()
	get_window().size=Vector2i(1280,720)
	if s.wallet!=original_wallet: return _materials27_fail("replay mutated wallet")
	poll=0
	FileAccess.open(out.path_join("materials27-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"save_root":save_root,"skills_zero_points_stay":true,"reward_color":true,"five_research_inputs":true,"audio":checked,"captures":captures,"fullscreen":true},"  "))
	return true

func _presets271_fail(reason):
	print("V271_FAILED: ",reason)
	return false

func _presets271_qa(out):
	if "smoke" not in save_root: return _presets271_fail("save isolation")
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	var template=s.presets.duplicate(true)
	var inventory=s.available.duplicate(true)
	var saved=s.formation.duplicate(true)
	var expected=info.presetLoads[0].formation.duplicate(true)
	if info.presetLoads[0].requested!=100 or info.presetLoads[0].loaded!=38: return _presets271_fail("preview")
	_navigate("campaign")
	selected_stage=0
	if not await _dispatch_qa_click("training"): return false
	if not await _dispatch_qa_click("presetLoad:0"): return false
	if draft!=expected or s.presets!=template or s.available!=inventory or s.formation!=saved: return _presets271_fail("local load mutated source")
	if not details_dialog.visible or not details_text.text.contains("原保存预设保持不变"): return _presets271_fail("shortage notice")
	await _qa_capture(out,"shortage-dialog")
	details_dialog.hide()
	if _deployment_problem()!="": return _presets271_fail("deployment still blocked")
	await _qa_capture(out,"loaded-deployment")
	if not await _dispatch_qa_click("deploymentConfirm"): return false
	await _settled()
	if screen!="battle" or s.presets!=template: return _presets271_fail("battle")
	var troops=0
	for st in report.initial[0]: troops+=st.count
	if troops!=38 or s.available!=inventory: return _presets271_fail("training troop snapshot")
	_action("battleSkip")
	if not _battle_done() or not settlement_visible: return _presets271_fail("settlement")
	_navigate("presets")
	if not await _dispatch_qa_click("presetLoad:0"): return false
	await _settled()
	if s.formation!=expected or s.presets!=template or s.available!=inventory or not details_dialog.visible: return _presets271_fail("regular load")
	details_dialog.hide()
	await _qa_capture(out,"preset-management")
	request({"op":"load","id":s.id})
	await _settled()
	if s.presets!=template: return _presets271_fail("save reload changed template")
	for window_size in [Vector2i(1180,680),Vector2i(1920,1080)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			_navigate("campaign")
			_begin_deployment({"type":"battle","stage":0,"training":true})
			if not await _dispatch_qa_click("presetLoad:0"): return false
			await _qa_capture(out,"shortage-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)])
			details_dialog.hide()
			await _qa_capture(out,"deployment-%dx%d-%d"%[window_size.x,window_size.y,roundi(scale_value*100)])
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("empty-save.json"))})
	await _settled()
	_navigate("campaign")
	_begin_deployment({"type":"battle","stage":0,"training":true})
	if not await _dispatch_qa_click("presetLoad:0"): return false
	if draft.any(func(st):return st!=null) or _deployment_problem()=="" or s.presets!=template: return _presets271_fail("empty handling")
	await _qa_capture(out,"empty-shortage")
	details_dialog.hide()
	# Leave a normal shortage case for actual desktop clicking.
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	ui_scale=1.0
	get_window().size=Vector2i(1280,720)
	_navigate("campaign")
	_begin_deployment({"type":"battle","stage":0,"training":true})
	FileAccess.open(out.path_join("presets271-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"saved_template":100,"loaded":38,"shortage":62,"duplicate_type_shared_stock":true,"deployed_snapshot":38,"template_unchanged_after_battle_reload":true,"empty_blocks_battle":true,"screenshots":12,"save_root":save_root},"  "))
	return true

# Region maps share one building selection / upgrade path with the dispatch list.
func _scene_pin(id, label, anchor:Vector2, status, data, selected):
	var area=Rect2(anchor-Vector2(103,58),Vector2(206,105))
	var hot=selected or hover==id
	if hot:
		draw_rect(area,Color(0.82,0.69,0.38,0.10))
		draw_rect(area,GOLD,false,1.5)
	draw_circle(anchor,6,GOLD)
	draw_arc(anchor,18,0,TAU,48,Color(0.87,0.76,0.48,0.85),1.5)
	draw_line(anchor+Vector2(0,18),anchor+Vector2(0,47),GOLD,1.5)
	var rect=Rect2(anchor+Vector2(-115,47),Vector2(230,51))
	_panel(rect,Color(0.04,0.08,0.07,0.92),GOLD if hot else Color("6f7d71"))
	_fit_text(label,rect.position+Vector2(10,22),211,19,GOLD if hot else TEXT,true)
	_fit_text(status,rect.position+Vector2(10,43),211,14,Color("b8c5b3"))
	_hit(id,Rect2(anchor-Vector2(115,58),Vector2(230,156)),data)

func _draw_district_scene(kind):
	var names={"resources":"资源区","industry":"工业区","command":"指挥科研区"}
	var sites={
		"resources":[["iron",Vector2(287,225)],["titanium",Vector2(872,229)],["oil",Vector2(287,423)],["lead",Vector2(872,423)],["crystal",Vector2(287,603)],["warehouse",Vector2(872,600)]],
		"industry":[["factory",Vector2(289,262)],["factory2",Vector2(872,262)],["refit",Vector2(290,522)],["repair",Vector2(872,522)]],
		"command":[["hq",Vector2(592,265)],["lab",Vector2(268,514)],["academy",Vector2(877,514)]]}[kind]
	if not sites.any(func(entry):return entry[0]==district_building): district_building=sites[0][0]
	_cover("district_"+kind,Rect2(0,82,1190,754))
	for i in range(76): draw_rect(Rect2(0,82+i,1190,1),Color(0.02,0.04,0.03,0.8*(1-i/76.0)))
	if not navigation_history.is_empty() and navigation_history.back().screen=="base" and navigation_history.back().get("base_panel","")=="construction":
		_button("goBack","← 建设清单",Rect2(25,101,159,39))
	else:
		_button("nav:base","← 主基地",Rect2(25,101,159,39),"base")
	_text("/  "+names[kind],Vector2(204,131),24,TEXT,true)
	_fit_text("点击建筑选择设施 · 右侧升级或使用功能",Vector2(590,128),570,18,GOLD)
	for item in sites:
		var id=item[0]
		var name="维修车间" if id=="repair" else "指挥学院" if id=="academy" else "第一坦克工厂" if id=="factory" else "第二坦克工厂" if id=="factory2" else "改装工厂" if id=="refit" else catalog.buildingNames[id]
		var status="指挥官 / 统率 / 声望" if id=="academy" else "待修 %d · 工作 %d / 等待 %d"%[info.repairSummary.damaged,info.queues.repair.active,info.queues.repair.waiting] if id=="repair" else ""
		if status=="":
			var row=info.construction.filter(func(r):return r.id==id)[0]
			status="Lv.%d · %s"%[row.level,"升级中 "+_time(row.booked.remainingMs) if row.booked!=null else "点击查看"]
		_scene_pin("sceneBuilding:"+id,name,item[1],status,id,district_building==id)
	# A compact breadcrumb/map key leaves the terrain exposed.
	_panel(Rect2(24,764,1140,48),Color(0.04,0.07,0.06,0.92),LINE)
	_fit_text("主基地  ›  "+names[kind]+"  ›  "+("维修车间" if district_building=="repair" else "指挥学院" if district_building=="academy" else info.construction.filter(func(r):return r.id==district_building)[0].name),Vector2(42,794),900,18,GOLD)
	_button("nav:regionDispatch","全基地调度 Q",Rect2(949,773,199,31),"queues")
	_draw_district_facility()

func _draw_district_facility():
	_panel(Rect2(1190,82,410,754),Color("111b1c"),LINE)
	var id=district_building
	var special=id in ["repair","academy"]
	var row={} if special else info.construction.filter(func(r):return r.id==id)[0]
	var name="维修车间" if id=="repair" else "指挥学院" if id=="academy" else row.name
	if id in ["factory","factory2","refit"]: name=info.facilities[id].name
	_text("设施档案",Vector2(1214,121),17,GOLD)
	_fit_text(name,Vector2(1214,169),363,27,TEXT,true)
	_text("独立服务设施" if special else "等级 %d / 120"%row.level,Vector2(1214,204),18,GOLD)
	var benefit="统率、战术技能与声望军衔" if id=="academy" else "1个维修工位 + 3个等待位" if id=="repair" else "本地产出 %s / 时"%_amount(info.rates[id]) if id in RES else "容量 %s / 每项资源"%_amount(info.capacity) if id=="warehouse" else "开放基地设施与建设等级" if id=="hq" else "1个研究工位 + 3个等待位" if id=="lab" else "1个生产工位 + 3个等待位"
	_fit_text(benefit,Vector2(1214,239),363,18,GREEN)
	if id=="warehouse":
		_text("保护比例 %.2f%% / 最高40%%"%(info.protection.bps/100.0),Vector2(1214,271),18,GOLD)
		_text("每项保护额度 "+_amount(info.protection.limit),Vector2(1214,301),18,TEXT)
	elif id in RES:
		_text("库存 %s / %s"%[_amount(s.wallet[id]),_amount(info.capacity)],Vector2(1214,271),18,TEXT)
		_stock_bar(Rect2(1214,289,357,9),s.wallet[id]/info.capacity)
	elif id=="repair":
		_text("待修 %d · 维修中 %d"%[info.repairSummary.damaged,info.repairSummary.repairing],Vector2(1214,277),20,GOLD)
	elif id in ["factory","factory2","refit"]:
		_fit_text("工厂 6 / 14 / 24 / 36 / 48 / 60 级逐阶开放",Vector2(1214,277),363,16,MUTED)
	draw_line(Vector2(1214,319),Vector2(1575,319),LINE)
	if not special:
		if row.level>=120:
			_text("已满级 · 当前收益已生效",Vector2(1214,358),20,GREEN)
			_fit_text("下一目标："+info.progression.next.title,Vector2(1214,393),363,17,TEXT)
		else:
			_text("升级至 %d 级 · 预计 %s"%[row.level+1,_eta(row.duration)],Vector2(1214,350),18,GOLD)
			var n=0
			for r in RES:
				if row.cost.get(r,0)<=0: continue
				_cost({r:row.cost[r]},Vector2(1214+(n%2)*185,390+int(n/2)*38))
				n+=1
		var block=_construction_block(row)
		_fit_text("可在此直接升级" if block=="" else block,Vector2(1214,475),363,16,GREEN if block=="" else GOLD)
		_button("constructUpgrade:"+id,"已满级" if row.level>=120 else "设施正在升级" if row.booked!=null else "直接升级设施",Rect2(1214,492,363,43),id,true,block=="" and not _command_pending())
	else:
		_fit_text("战损车辆按订单依次修复，逐辆返回库存。" if id=="repair" else "提升统率扩大编队；分配技能完善战术。",Vector2(1214,359),363,17,TEXT)
		_fit_text("查看工位与等待订单的进度和预计时间。" if id=="repair" else "军衔、升级声望及属性均可在档案查看。",Vector2(1214,400),363,17,MUTED)
	if not special: _upgrade_progress(id,Vector2(1214,541),363)
	var page="repair" if id=="repair" else "commander" if id=="academy" else "factory" if id in ["factory","factory2","refit"] else "research" if id=="lab" else "queues" if id=="hq" else "inventory"
	var label={"repair":"进入维修车间","commander":"打开指挥官档案","factory":"进入改装车间" if id=="refit" else "进入生产车间","research":"打开科研树","queues":"全基地作业调度","inventory":"查看资源库存与用途"}[page]
	_button("sceneFunction",label+" →",Rect2(1214,584,363,43),page,true)
	if id=="warehouse":
		_button("warehouseProtection","保护 / 可掠夺库存详情",Rect2(1214,642,363,38))
		_fit_text("升级仓库可提高容量与保护比例",Vector2(1214,692),363,18,GOLD)
		_fit_text("单机 NPC 据点同样保留保护库存。",Vector2(1214,713),363,15,MUTED)
	elif id in ["factory","factory2","refit","lab","repair"]:
		var station="research" if id=="lab" else id
		_draw_dispatch_station(_dispatch_station(station),Rect2(1214,642,363,78),true)
		if special: _fit_text("点击工位可直接安排作业或查看等待订单",Vector2(1214,744),363,16,MUTED)
	else:
		_fit_text("设施升级与作业完成后，区域信息立即同步。",Vector2(1214,650),363,17,MUTED)
	if not special: _button("upgradeBenefits","升级收益与解锁 →",Rect2(1214,728,363,33),id)
	_button("nav:regionHome","← 返回主基地",Rect2(1214,779,363,35),"base")

func _protection_details():
	var lines:Array[String]=["仓储保护：当前 %.2f%%，最高40%%。"%(info.protection.bps/100.0),"比例 = 20% + 20% × (仓库等级 − 1) / 119，按基点向下取整。","每项保护额度 = 当前仓储容量 × 保护比例。升级仓库同时增加容量和比例。","仓储科技及 VIP 增加容量，因此也增加保护额度；保护库存仍可正常用于建设、生产和科研。","", "资源    受保护库存 / 可被掠夺库存"]
	for r in RES:
		if r=="gold": continue
		var row=info.protection.resources[r]
		lines.append("%s    %s / %s"%[catalog.resourceNames[r],_amount(row.protectedStock),_amount(row.lootable)])
	lines.append("\n金币、核心、车辆与在途/订单物资不参与仓库掠夺。奖励超仓后超过保护额度的部分仍属于可掠夺库存。")
	lines.append("单机说明：当前没有真人联网或自动来袭；玩家仓库展示保护规则与风险口径，世界突袭 NPC 据点时实际按对方保护额度结算。旧版在途远征目标保持原保护规则直至部队归队。")
	_details("仓库保护与掠夺规则","\n".join(lines))

func _library29_fail(reason):
	push_error("V29_FAILED: "+reason)
	return false

func _library29_qa(out):
	if "smoke" not in save_root: return _library29_fail("save isolation")
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	var inventory=s.available.duplicate(true)
	var presets=s.presets.duplicate(true)
	var candidate="rocket_t6"
	_navigate("army")
	reserve_class="all"
	reserve_tier=0
	reserve_filter="owned"
	reserve_sort=false
	reserve_page=0
	if not await _dispatch_qa_click("selectReserve"): return false
	if compare_unit!=candidate: return _library29_fail("candidate selection")
	for i in range(3):
		if not await _dispatch_qa_click("slot:"+str(i)): return false
		if compare_unit!=candidate: return _library29_fail("slot cleared candidate")
		if not await _dispatch_qa_click("assign:"+candidate): return false
		if draft[i].count!=[250,250,130][i] or compare_unit!=candidate: return _library29_fail("repeat allocation")
	if not await _dispatch_qa_click("slot:3"): return false
	await _qa_capture(out,"formation-stock-exhausted")
	if _free_for_slot(candidate)!=0 or not buttons.any(func(b):return b.id=="assign:"+candidate and not b.enabled): return _library29_fail("stock exhaustion")
	var before=draft.duplicate(true)
	_assign(candidate)
	if draft!=before: return _library29_fail("zero stock changed formation")
	if s.available!=inventory or s.presets!=presets: return _library29_fail("draft changed inventory or presets")
	if not await _dispatch_qa_click("slot:0"): return false
	if _free_for_slot(candidate)!=250: return _library29_fail("current slot released stock incorrectly")
	if not await _dispatch_qa_click("assign:"+candidate): return false
	if not await _dispatch_qa_click("formationSave"): return false
	await _settled()
	# JSON round trips represent counts as floats; normalize the expected snapshot too.
	if s.formation!=JSON.parse_string(JSON.stringify(before)) or s.available!=inventory:
		return _library29_fail("saved allocation")
	# Repeat through the shared pre-battle screen after explicitly clearing its local draft.
	_navigate("campaign")
	_begin_deployment({"type":"battle","stage":0,"training":true})
	draft=[null,null,null,null,null,null]
	for i in range(3):
		if not await _dispatch_qa_click("slot:"+str(i)): return false
		if compare_unit!=candidate: return _library29_fail("prebattle cleared candidate")
		if not await _dispatch_qa_click("assign:"+candidate): return false
	if _deployment_problem()!="" or s.presets!=presets: return _library29_fail("prebattle validation")
	await _qa_capture(out,"repeat-deployment")
	if not await _dispatch_qa_click("deploymentConfirm"): return false
	await _settled()
	if screen!="battle" or report.initial[0].reduce(func(n,st):return n+st.count,0)!=630: return _library29_fail("battle snapshot")
	_action("battleSkip")
	if not settlement_visible or s.available!=inventory: return _library29_fail("training settlement")
	_navigate("library")
	if _library_entries().size()!=39: return _library29_fail("catalog count")
	for entry in _library_entries():
		_library_choose(entry.id)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		if library_reader.get_v_scroll_bar().value!=0: return _library29_fail("new article starts mid-page "+entry.id)
		if not library_reader.text.contains(entry.sections[-1].text): return _library29_fail("missing article section")
	# Reading positions must be independent even for long new reference tables.
	_library_choose("research-paths")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await _qa_capture(out,"library-research-paths")
	library_reader.get_v_scroll_bar().value=120
	_library_choose("research-cost")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await _qa_capture(out,"library-research-cost")
	if library_reader.get_v_scroll_bar().value!=0: return _library29_fail("scroll contamination")
	_library_choose("research-paths")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await _qa_capture(out,"library-research-paths-restored")
	if library_reader.get_v_scroll_bar().value<100: return _library29_fail("article position not restored")
	library_category="all"
	library_query="钛矿 50%"
	library_search.text=library_query
	_library_filter_changed()
	if not _library_filtered().any(func(e):return e.id=="research-cost"): return _library29_fail("search")
	_library_choose("research-cost")
	if not await _dispatch_qa_click("libraryGo"): return false
	if screen!="research": return _library29_fail("article destination")
	research_branch="combat"
	selected_tech="attack"
	var cost=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("research-expected.json")))
	if info.researchQuotes.attack.unitCost!=cost: return _library29_fail("research UI quote")
	await _qa_capture(out,"research-quote")
	if not await _dispatch_qa_click("research:attack"): return false
	await _settled()
	if s.jobs.research.unitCost!=cost: return _library29_fail("research actual price")
	command({"type":"cancel","kind":"research"})
	await _settled()
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["army","library","research"]:
				_navigate(page)
				if page=="library":
					library_query=""
					library_search.text=""
					library_scroll["presets"]=0
					_library_choose("presets")
				var name="%s-%dx%d-%d"%[page,window_size.x,window_size.y,roundi(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	ui_scale=1.0
	_navigate("library")
	_toggle_fullscreen()
	await _qa_capture(out,"library-fullscreen")
	_toggle_fullscreen()
	get_window().size=Vector2i(1280,720)
	_navigate("army")
	selected_slot=0
	poll=0
	FileAccess.open(out.path_join("library29-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"save_root":save_root,"continuous_deployment":[250,250,130],"inventory_and_presets_unchanged":true,"prebattle_snapshot":630,"articles":39,"independent_scroll":true,"research_quote_and_charge":cost,"captures":captures,"fullscreen":true},"  "))
	return true

func _districts28_fail(reason):
	print("V28_FAILED: ",reason)
	return false

func _districts28_qa(out):
	if "smoke" not in save_root: return _districts28_fail("save isolation")
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	_navigate("base")
	if not await _dispatch_qa_click("district:resources"): return false
	if screen!="resources": return _districts28_fail("resources scene")
	if not await _dispatch_qa_click("sceneBuilding:iron"): return false
	if not await _dispatch_qa_click("constructUpgrade:iron"): return false
	if not confirm_dialog.visible: return _districts28_fail("upgrade confirmation")
	confirm_dialog.confirmed.emit()
	confirm_dialog.hide()
	await _settled()
	if not info.jobs.any(func(j):return j.kind=="building" and j.target=="iron"): return _districts28_fail("upgrade from scene")
	if screen!="resources": return _districts28_fail("upgrade navigated away")
	if not await _dispatch_qa_click("sceneBuilding:warehouse"): return false
	if not await _dispatch_qa_click("warehouseProtection"): return false
	if not details_dialog.visible or not details_text.text.contains("可被掠夺"): return _districts28_fail("protection details")
	await _qa_capture(out,"warehouse-protection")
	details_dialog.hide()
	if not await _dispatch_qa_click("upgradeBenefits"): return false
	if not details_text.text.contains("仓储保护比例"): return _districts28_fail("warehouse upgrade benefit")
	details_dialog.hide()
	if not await _dispatch_qa_click("nav:base"): return false
	if not await _dispatch_qa_click("district:industry"): return false
	for id in ["factory","factory2","refit","repair"]:
		if not await _dispatch_qa_click("sceneBuilding:"+id): return false
		if not await _dispatch_qa_click("sceneFunction"): return false
		if screen!=("repair" if id=="repair" else "factory"): return _districts28_fail("workshop navigation "+id)
		if id!="repair" and selected_factory!=id: return _districts28_fail("wrong factory")
		_navigate("industry")
	_navigate("base")
	if not await _dispatch_qa_click("district:research"): return false
	if district_building!="lab" or screen!="command_zone": return _districts28_fail("research scene")
	if not await _dispatch_qa_click("sceneFunction"): return false
	if screen!="research": return _districts28_fail("research tree")
	_navigate("campaign")
	if catalog.stages.size()!=192: return _districts28_fail("campaign size")
	if not await _dispatch_qa_click("chapterPage"): return false
	if not await _dispatch_qa_click("chapter:7"): return false
	if selected_stage!=112 or not info.stageStatus[112].unlocked: return _districts28_fail("chapter 8 gate")
	if not await _dispatch_qa_click("training"): return false
	if not await _dispatch_qa_click("deploymentConfirm"): return false
	await _settled()
	if screen!="battle": return _districts28_fail("chapter 8 battle")
	_action("battleSkip")
	if not settlement_visible: return _districts28_fail("chapter 8 settlement")
	await _qa_capture(out,"chapter8-settlement")
	_navigate("world")
	selected_site=s.world.filter(func(v):return v.kind=="npc")[0].id
	command({"type":"scout","targetId":selected_site})
	await _settled()
	_scout_details()
	if not details_text.text.contains("可掠夺"): return _districts28_fail("NPC protected loot display")
	await _qa_capture(out,"npc-protection")
	details_dialog.hide()
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["base","resources","industry","command_zone","campaign"]:
				district_building={"resources":"warehouse","industry":"refit","command_zone":"lab"}.get(page,"hq")
				selected_stage=191
				_navigate(page)
				var name="%s-%dx%d-%d"%[page,window_size.x,window_size.y,roundi(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("base")
	_toggle_fullscreen()
	await _qa_capture(out,"base-fullscreen")
	_toggle_fullscreen()
	poll=0
	FileAccess.open(out.path_join("districts28-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"save_root":save_root,"direct_upgrade":"pass","all_workshop_routes":"pass","research_scene":"pass","warehouse_ledger":"pass","chapter8_training_settlement":"pass","chapters":12,"stages":192,"captures":captures,"fullscreen":true},"  "))
	return true

func _workshops30_fail(reason):
	push_error("V30_FAILED: "+reason)
	return false

func _workshops30_qa(out):
	if "smoke" not in save_root: return _workshops30_fail("save isolation")
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	if catalog.productionBatchLimit!=500: return _workshops30_fail("shared batch limit")
	_navigate("base")
	await _qa_capture(out,"base-protection")
	if buttons.any(func(b):return b.id in ["nav:factory","nav:research"] and b.rect.position.y>=836): return _workshops30_fail("removed navigation")
	var factory_times={}
	for id in ["factory","factory2","refit"]:
		_navigate("industry")
		if not await _dispatch_qa_click("sceneBuilding:"+id): return false
		if not await _dispatch_qa_click("sceneFunction"): return false
		if screen!="factory" or selected_factory!=id or production_mode!=("refit" if id=="refit" else "produce"): return _workshops30_fail("facility routing "+id)
		selected_class=0
		tier=7
		if not await _dispatch_qa_click("quantity:2"): return false
		if quantity!=500 or _factory_quote().max!=500: return _workshops30_fail("preset / MAX "+id+" "+str(quantity)+" / "+str(_factory_quote().max))
		await _qa_capture(out,id+"-quote")
		if buttons.any(func(b):return b.id.begins_with("facility:") or b.id.begins_with("productionMode:")): return _workshops30_fail("mixed workshop controls")
		factory_times[id]=_factory_quote().duration
		var q=_factory_quote().duplicate(true)
		var cores=s.arsenal.cores.tank_core7
		if not await _dispatch_qa_click("produce"): return false
		await _settled()
		var jobs=info.jobs.filter(func(j):return j.kind=="production" and j.facility==id and j.total==500)
		if jobs.size()!=1 or s.arsenal.cores.tank_core7!=cores-500: return _workshops30_fail("500 order charge "+id)
		if jobs[0].unitCost!=q.unitCost or jobs[0].duration!=q.duration: return _workshops30_fail("quoted snapshot "+id)
		district_building="hq"
		if not await _dispatch_qa_click("goBack"): return false
		if screen!="industry" or district_building!=id: return _workshops30_fail("workshop breadcrumb "+id)
	if factory_times.factory2>=factory_times.factory: return _workshops30_fail("local factory speed")
	# Check quoted first/repeat rewards on their actual mission pages.
	campaign_mode="stage"
	_navigate("campaign")
	selected_stage=17
	await _qa_capture(out,"campaign-first")
	selected_stage=16
	await _qa_capture(out,"campaign-repeat")
	var repeat=catalog.stages[16].repeatGrowth
	if repeat.books!=0 or repeat.skillPoints!=0 or repeat.prestige!=floori(catalog.stages[16].growth.prestige/2) or catalog.stages[16].repeatReward.gold!=0: return _workshops30_fail("reward preview")
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["base","factory","refit","campaign"]:
				if page in ["factory","refit"]:
					selected_factory=page
					production_mode="refit" if page=="refit" else "produce"
				_navigate("factory" if page=="refit" else page)
				_set_quantity(500)
				var name="%s-%dx%d-%d"%[page,window_size.x,window_size.y,roundi(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("combat-fixtures.json")))
	var checked=[]
	var captured={}
	for fixture in fixtures:
		for speed in [1,2,4]:
			open_report(fixture)
			settlement_visible=false
			battle_paused=true
			battle_speed=speed
			var previous=-1
			var handoffs=0
			for n in range(16000):
				if _battle_done(): break
				_battle_step(0.025)
				if battle_index!=previous and not last_hit.is_empty():
					previous=battle_index
					if battle_index<report.events.size() and report.events[battle_index].side!=last_hit.side:
						var delay=0.74 if _volley_class()=="rocket" else 0.32
						if absf(battle_interval-(delay+(1.05-delay)*1.5))>0.0001: return _workshops30_fail("handoff timing")
						handoffs+=1
				var age=battle_clock-hit_time
				if speed==1 and fixture.id=="presentation-tank" and age>0.45 and age<0.52 and not last_hit.is_empty():
					var kind="critical" if last_hit.critical else "normal"
					if not last_hit.miss and not captured.has(kind):
						await _qa_capture(out,"hit-"+kind)
						captured[kind]=true
			if not _battle_done() or handoffs==0: return _workshops30_fail("battle completion")
			for side in range(2):
				for st in battle_armies[side]:
					var expected=report.final[side].filter(func(f):return f.slot==st.slot)
					if expected.size()!=1 or st.totalHp!=expected[0].totalHp or st.count!=ceili(float(expected[0].totalHp)/expected[0].hp): return _workshops30_fail("playback final snapshot")
			if fixture.id=="presentation-rocket" and battle_craters.is_empty(): return _workshops30_fail("rocket craters")
			checked.append({"fixture":fixture.id,"speed":speed,"handoffs":handoffs})
	if not captured.has("normal") or not captured.has("critical"): return _workshops30_fail("hit styles")
	if _hit_number_style({"miss":false,"critical":true,"damage":500}).color==_hit_number_style({"miss":false,"critical":false,"damage":500}).color: return _workshops30_fail("colors")
	_navigate("base")
	_toggle_fullscreen()
	await _qa_capture(out,"fullscreen")
	_toggle_fullscreen()
	get_window().size=Vector2i(1280,720)
	_action("facility:factory2","factory2")
	_set_quantity(500)
	FileAccess.open(out.path_join("workshops30-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"save_root":save_root,"batch":500,"factory_times":factory_times,"independent_workshops":true,"reward_preview":true,"hit_styles":captured,"playback":checked,"resolutions":4,"scales":[100,120],"fullscreen":true,"captures":captures},"  "))
	return true

func _archive_type_label(kind):
	if kind=="receipts": return "全部归队收据"
	return {"all":"全部类型","stage":"主线副本","dungeon":"核心副本","mine":"资源点进攻","raid":"据点突袭","gather-return":"采集资源归队","raid-return":"突袭部队归队","training":"战术演习","world":"历史世界行动"}.get(kind,"历史世界行动")

func _wallet_total(wallet):
	var total=0
	for key in wallet: total+=wallet[key]
	return total

func _return_receipt(id):
	for row in info.archive:
		if row.id!=id: continue
		var lines: Array[String]=[row.title,_archive_type_label(row.category)+" · "+("成功归队" if row.winner==0 else "行动失败"),Time.get_datetime_string_from_unix_time(int(row.at/1000)+28800,true),"", "带回物资："+(_cost_text(row.cargo) if _wallet_total(row.cargo)>0 else "0"),"实际入库："+(_cost_text(row.rewards) if _wallet_total(row.rewards)>0 else "0"),"超过仓库容量丢弃："+(_cost_text(row.discarded) if _wallet_total(row.discarded)>0 else "0"),"", "生还 %d 辆"%row.survivors]
		for c in row.casualties: lines.append("%s：损失%d / 可修%d / 永久%d"%[catalog.units[c.unitId].name,c.lost,c.repairable,c.destroyed])
		lines.append("\n"+("采集返城按归队时的剩余仓容入库，超出部分丢弃。" if row.category=="gather-return" else "据点突袭战利品按原奖励规则入库，可超过仓储上限。")+"查看本收据不会重复领取。")
		if not row.confirmed: lines.append("旧档归队凭据：沿用当时入库量，没有独立的溢出统计。")
		_details("归队结算 / "+row.title,"\n".join(lines))
		return

func _expeditions31_qa(out):
	if "smoke" not in save_root: return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	if not fatal.is_empty() or s.marches.size()!=1 or s.marches[0].phase!="gathering": return false
	var stats=info.commanderStats.duplicate(true)
	selected_site="site-0"
	_navigate("world")
	await _dispatch_qa_click("gather")
	if screen!="deployment" or _formation_tactics(draft,true)!=stats: return false
	var snapshot=draft.duplicate(true)
	draft=[{"unitId":"tank_t1","count":1},null,null,null,null,null]
	if _formation_tactics(draft,true)!=stats: return false
	draft=snapshot
	await _qa_capture(out,"departure-capacity")
	await _dispatch_qa_click("departurePlan")
	await _qa_capture(out,"departure-plan")
	details_dialog.hide()
	await _dispatch_qa_click("deploymentCancel")
	_navigate("base")
	var receipt_count=s.get("expeditionLog",[]).size()
	rest_input.text="8"
	rest_input.text_changed.emit("8")
	if not await _dispatch_qa_click("restCustom"): return false
	await _settled()
	if not rest_summary.visible or confirm_dialog.visible or not s.marches.is_empty() or s.expeditionLog.size()!=receipt_count+1: return false
	var receipt=s.expeditionLog[0]
	if receipt.stored.iron<=0 or receipt.cargo.iron!=receipt.stored.iron: return false
	await _qa_capture(out,"rest-credited")
	rest_summary.hide()
	_navigate("reports")
	var captured=[]
	for size_value in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=size_value
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			report_type="all"
			report_result="all"
			report_page=0
			var name="archive-%dx%d-%d"%[size_value.x,size_value.y,int(scale_value*100)]
			await _qa_capture(out,name)
			captured.append(name)
			_return_receipt("return:"+receipt.marchId)
			await _qa_capture(out,"receipt-%dx%d-%d"%[size_value.x,size_value.y,int(scale_value*100)])
			details_dialog.hide()
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	for type_value in ["stage","dungeon","mine","raid","gather-return","raid-return"]:
		report_type=type_value
		if _filtered_reports().is_empty() or not _filtered_reports().all(func(v):return v.category==type_value): return false
	report_type="gather-return"
	report_result="loss"
	if _filtered_reports().is_empty() or not _filtered_reports().all(func(v):return v.winner==1): return false
	await _qa_capture(out,"filter-failed-return")
	var wallet=s.wallet.duplicate(true)
	var report_id=s.reports[0].id
	request({"op":"report","id":report_id})
	await _settled()
	if s.wallet!=wallet: return false
	_action("battleReplay")
	_action("battleSkip")
	if not settlement_visible or s.wallet!=wallet: return false
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("overflow-save.json"))})
	await _settled()
	command({"type":"rest","minutes":480})
	await _settled()
	if not s.marches.is_empty() or s.expeditionLog[0].discarded.iron<=0 or s.expeditionLog[0].stored.iron!=0: return false
	rest_summary.hide()
	_navigate("reports")
	report_type="gather-return"
	report_result="all"
	await _qa_capture(out,"overflow-archive")
	_return_receipt("return:"+s.expeditionLog[0].marchId)
	await _qa_capture(out,"overflow-receipt")
	details_dialog.hide()
	_toggle_fullscreen()
	await _qa_capture(out,"archive-fullscreen")
	_toggle_fullscreen()
	_navigate("world")
	await _dispatch_qa_click("gather")
	for size_value in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=size_value
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			await _qa_capture(out,"departure-%dx%d-%d"%[size_value.x,size_value.y,int(scale_value*100)])
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	await _dispatch_qa_click("deploymentCancel")
	_navigate("reports")
	report_type="all"
	FileAccess.open(out.path_join("expeditions31-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"commander_stats":stats,"credited":receipt.stored,"overflow_discarded":s.expeditionLog[0].discarded,"filters":6,"replay_idempotent":true,"captures":captured,"save_root":save_root},"  "))
	return true

func _base32_check(condition, label):
	if not condition: push_error("V32_FAILED: "+label)
	return condition

func _base32_mouse(pos):
	var event=InputEventMouseButton.new()
	event.position=pos
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	Input.parse_input_event(event)
	await get_tree().process_frame
	event=InputEventMouseButton.new()
	event.position=pos
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=false
	Input.parse_input_event(event)
	await get_tree().process_frame

func _base32_qa(out):
	if not _base32_check("smoke" in save_root,"save isolation"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	if not _base32_check(catalog.chapters.size()==36 and catalog.dungeons.size()==320,"chapter counts"): return false
	_navigate("base")
	for zone in ["hq","research","industry","resources"]:
		if not await _dispatch_qa_click("district:"+zone): return false
		var region=screen
		var ids=["hq","lab","academy"] if zone in ["hq","research"] else ["factory","factory2","refit","repair"] if zone=="industry" else ["iron","oil","lead","titanium","crystal","warehouse"]
		for building in ids:
			if not await _dispatch_qa_click("sceneBuilding:"+building): return false
			if not await _dispatch_qa_click("sceneFunction"): return false
			if building=="lab": await _qa_capture(out,"research-return")
			if building in ["factory","factory2","refit"] and not _base32_check(selected_factory==building,"correct workshop"): return false
			if not await _dispatch_qa_click("goBack"): return false
			if not _base32_check(screen==region and district_building==building,"region roundtrip "+building): return false
		if not await _dispatch_qa_click("nav:regionHome"): return false
	for page in ["library","settings","vip","attributes","commandTraining","objectives","presets","doctrine","prestige"]:
		_navigate(page)
		if not await _dispatch_qa_click("goBack"): return false
		if not _base32_check(screen=="base","page return "+page): return false
	# Begin from the building button, confirm cost, then use its inline gold acceleration.
	await _dispatch_qa_click("district:resources")
	await _dispatch_qa_click("constructUpgrade:iron")
	_confirm_action()
	await _settled()
	await _qa_capture(out,"building-countdown")
	var row=info.construction.filter(func(r):return r.id=="iron")[0]
	if not _base32_check(row.booked!=null,"upgrade started"): return false
	var gold_before=s.wallet.gold
	var quoted=row.booked.acceleration
	if not await _dispatch_qa_click("accelerate:"+str(int(row.booked.seq))): return false
	_confirm_action()
	await _settled()
	if not _base32_check(s.buildings.iron==41 and s.wallet.gold==gold_before-quoted,"accelerate fee and completion"): return false
	await _dispatch_qa_click("constructUpgrade:iron")
	_confirm_action()
	await _settled()
	await _dispatch_qa_click("nav:regionHome")
	base_panel="construction"
	base_build_page=1
	await _qa_capture(out,"construction-inline")
	base_panel="dispatch"
	rest_input.text="120"
	rest_input.text_changed.emit("120")
	var offset=s.timeOffset
	await _dispatch_qa_click("restCustom")
	await _settled()
	if not _base32_check(rest_summary.visible and not confirm_dialog.visible and screen=="base","direct overlay"): return false
	if not _base32_check(s.timeOffset==offset+120*3600000 and rest_input.text=="120" and rest_hours==120,"hours retained"): return false
	await _qa_capture(out,"rest-debug")
	FileAccess.open(out.path_join("progress-debug.json"),FileAccess.WRITE).store_string(JSON.stringify(progress_report,"  "))
	if not _base32_check(s.marches.is_empty() and progress_report.buildings.size()>0 and progress_report.produced>0 and progress_report.research.size()>0 and info.repairSummary.repairing==0,"rest settles all projects"): return false
	if not _base32_check(rest_summary.find_children("*","BaseButton",true,false).is_empty(),"no overlay buttons"): return false
	await _qa_capture(out,"rest-debug")
	if not _base32_check(rest_summary.find_children("*","TextureRect",true,false).filter(func(v):return v.has_meta("resource_icon")).size()==6,"resource icons"): return false
	var captures=[]
	for size_value in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=size_value
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			rest_summary.show_summary(self,progress_report)
			var name="rest-%dx%d-%d"%[size_value.x,size_value.y,int(scale_value*100)]
			await _qa_capture(out,name)
			captures.append(name)
			rest_summary.hide()
			await _qa_capture(out,"base-%dx%d-%d"%[size_value.x,size_value.y,int(scale_value*100)])
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	rest_summary.show_summary(self,progress_report)
	offset=s.timeOffset
	# A real viewport click above the underlying rest button must close without advancing.
	await _base32_mouse(Vector2(1070,770))
	await _settled()
	if not _base32_check(not rest_summary.visible and s.timeOffset==offset,"close without click-through"): return false
	await _dispatch_qa_click("restCustom")
	await _settled()
	if not _base32_check(s.timeOffset==offset+120*3600000 and rest_summary.visible and rest_input.text=="120","repeat same hours"): return false
	rest_summary.hide()
	await _dispatch_qa_click("lastProgress")
	if not _base32_check(rest_summary.visible,"reopen summary"): return false
	rest_summary.hide()
	_navigate("campaign")
	campaign_mode="stage"
	selected_stage=0
	campaign_chapter_page=0
	await _dispatch_qa_click("chapterPage")
	await _dispatch_qa_click("chapterPage")
	await _dispatch_qa_click("chapter:17")
	if not _base32_check(selected_stage==287,"last normal chapter reachable"): return false
	await _qa_capture(out,"chapter-18")
	await _dispatch_qa_click("campaignMode:dungeon")
	core_chapter_page=0
	await _dispatch_qa_click("coreChapterPage")
	await _dispatch_qa_click("coreChapter:8")
	if not _base32_check(selected_dungeon==143,"last core chapter reachable"): return false
	await _qa_capture(out,"core-chapter-9")
	_navigate("base")
	var dense=progress_report.duplicate(true)
	for i in range(12):
		dense.buildings.append({"id":"iron","from":40+i,"to":41+i})
		dense.research.append({"id":"resourceOutput","from":40+i,"to":41+i})
		dense.returns.append({"title":"压力测试归队%d"%i,"targetId":"site-0","outcome":"returned","survivors":10,"cargo":{"iron":100},"stored":{"iron":100},"discarded":{},"losses":{"repairable":2,"destroyed":1}})
	rest_summary.show_summary(self,dense)
	await _qa_capture(out,"rest-long-top")
	rest_summary.scroll.scroll_vertical=int(rest_summary.scroll.get_v_scroll_bar().max_value)
	await _qa_capture(out,"rest-long-bottom")
	if not _base32_check(rest_summary.scroll.scroll_vertical>0 and rest_summary.panel.get_rect().end.y<835,"long report remains bounded and scrollable"): return false
	rest_summary.hide()
	_toggle_fullscreen()
	rest_summary.show_summary(self,progress_report)
	await _qa_capture(out,"rest-fullscreen")
	_toggle_fullscreen()
	FileAccess.open(out.path_join("v32-regression.json"),FileAccess.WRITE).store_string(JSON.stringify({"entrances_and_returns":"pass","building_timer_gold":"pass","direct_rest":"pass","remember_hours":"pass","overlay_icons_no_buttons":"pass","mouse_close_no_clickthrough":"pass","projects_and_returns":"pass","chapter_pagination":"pass","captures":captures},"  "))
	return true

func _command33_check(condition,label):
	if not condition: push_error("V33_FAILED: "+label)
	return condition

func _command33_qa(out):
	if not _command33_check("smoke" in save_root,"isolated save"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	_navigate("commandTraining")
	for amount in [1,10,100]:
		if not await _dispatch_qa_click("leadBatch:"+str(amount)): return false
		if not _command33_check(leadership_attempts==amount,"batch selection"): return false
		var gold=s.wallet.gold
		var records=s.leadershipHistory.size()
		await _dispatch_qa_click("trainGold")
		if not _command33_check(not confirm_dialog.visible,"direct spending"): return false
		await _settled()
		var last=s.leadershipHistory.back()
		if not _command33_check(screen=="commandTraining" and last.requested==amount and last.rolls.size()==amount and not last.success,"batch history"): return false
		if not _command33_check(s.wallet.gold==gold-amount*19 and s.leadershipHistory.size()==records+1,"actual payment"): return false
	await _qa_capture(out,"training-batches")
	await _dispatch_qa_click("leadHistory")
	if not _command33_check(screen=="leadHistory" and leadership_history_page==0,"history navigation"): return false
	await _qa_capture(out,"leadership-history")
	await _dispatch_qa_click("leadRecord:"+str(s.leadershipHistory.size()-1))
	if not _command33_check("第 100 次" in details_text.text and "第 1 次" in details_text.text,"all attempt results"): return false
	await _qa_capture(out,"history-detail")
	details_dialog.hide()
	await _dispatch_qa_click("leadHistoryPage:next")
	if not _command33_check(leadership_history_page==1,"older records"): return false
	await _dispatch_qa_click("leadRecord:0")
	if not _command33_check("未保存逐次" in details_text.text,"legacy explanation"): return false
	details_dialog.hide()
	await _dispatch_qa_click("goBack")
	if not _command33_check(screen=="commandTraining","back to training"): return false
	var captured=[]
	for size_value in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=size_value
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["commandTraining","leadHistory"]:
				_navigate(page)
				leadership_history_page=0
				var name="%s-%dx%d-%d"%[page,size_value.x,size_value.y,int(scale_value*100)]
				await _qa_capture(out,name)
				captured.append(name)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("world")
	var balance=JSON.parse_string(FileAccess.get_file_as_string(out.path_join("balance.json")))
	selected_site=balance.site
	map_center=Vector2(_site().x,_site().y)
	await _qa_capture(out,"expanded-mine")
	if not _command33_check(info.marchQuotes[selected_site].amount==info.marchQuotes[selected_site].load and info.mineCaps[selected_site]==balance.current,"full cargo quote"): return false
	_navigate("campaign")
	campaign_mode="dungeon"
	selected_dungeon=0
	await _qa_capture(out,"core-first-rewards")
	await _dispatch_qa_click("dungeonAttack")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	_action("battleSkip")
	await _settled()
	if not _command33_check(settlement_visible and report.growth.books==1,"first clear book"): return false
	await _qa_capture(out,"core-first-result")
	await _dispatch_qa_click("nav:campaign")
	_navigate("campaign")
	campaign_mode="dungeon"
	selected_dungeon=0
	await _qa_capture(out,"core-repeat-rewards")
	await _dispatch_qa_click("dungeonAttack")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	_action("battleSkip")
	await _settled()
	if not _command33_check(settlement_visible and report.growth.books==0 and report.growth.prestige==75 and report.growth.xp==300,"repeat half prestige no book"): return false
	await _qa_capture(out,"core-repeat-result")
	await _dispatch_qa_click("nav:campaign")
	_navigate("leadHistory")
	_toggle_fullscreen()
	await _qa_capture(out,"history-fullscreen")
	_toggle_fullscreen()
	FileAccess.open(out.path_join("command33-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"records":s.leadershipHistory.size(),"mine":balance,"captures":captured,"save_root":save_root},"  "))
	return true


func _operations34_check(ok,label):
	if not ok: print("V34_FAILED: ",label)
	return ok

func _operations34_mouse(pos):
	var motion=InputEventMouseMotion.new()
	motion.position=pos
	motion.global_position=pos
	get_viewport().push_input(motion,true)
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=pos
		event.global_position=pos
		event.button_index=MOUSE_BUTTON_LEFT
		event.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.pressed=pressed
		get_viewport().push_input(event,true)
	await get_tree().process_frame

func _operations34_wheel(pos):
	var event=InputEventMouseButton.new()
	event.position=pos
	event.global_position=pos
	event.button_index=MOUSE_BUTTON_WHEEL_DOWN
	event.pressed=true
	get_viewport().push_input(event,true)
	event=event.duplicate()
	event.pressed=false
	get_viewport().push_input(event,true)
	await get_tree().process_frame

func _operations34_qa(out):
	if not _operations34_check("smoke" in save_root,"save isolation"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("base")
	await _dispatch_qa_click("dispatchOpen:building")
	await get_tree().process_frame
	await get_tree().process_frame
	if not _operations34_check(construction_list.visible and construction_list.rows.size()==info.construction.size(),"all facilities in scroll"): return false
	await _qa_capture(out,"construction-top")
	var iron=construction_list.rows.iron
	for i in range(25):
		if iron.upgrade.get_global_rect().get_center().y<570: break
		await _operations34_wheel(Vector2(1490,510))
	await get_tree().create_timer(0.2).timeout
	var scroll=construction_list.scroll_vertical
	if not _operations34_check(scroll>0 and iron.upgrade.get_global_rect().get_center().y>240,"wheel reaches iron"): return false
	var level=s.buildings.iron
	await _operations34_mouse(iron.upgrade.get_global_rect().get_center())
	if not _operations34_check(not confirm_dialog.visible,"upgrade no confirmation"): return false
	await _settled()
	await get_tree().process_frame
	await _qa_capture(out,"construction-upgrading")
	if not _operations34_check(iron.speed.visible and construction_list.scroll_vertical==scroll,"upgrade keeps scroll and shows acceleration"):
		print("V34_STATE ",iron.speed.visible," scroll ",scroll," -> ",construction_list.scroll_vertical," jobs ",JSON.stringify(s.jobs)," toast ",toast)
		return false
	var quote=info.construction.filter(func(row):return row.id=="iron")[0].booked.acceleration
	var gold=s.wallet.gold
	await _operations34_mouse(iron.speed.get_global_rect().get_center())
	await _settled()
	if not _operations34_check(not confirm_dialog.visible and s.buildings.iron==level+1 and s.wallet.gold==gold-quote,"one click gold completion"): return false
	if not _operations34_check(construction_list.scroll_vertical==scroll,"acceleration keeps scroll"): return false
	# The queued-request guard must also cover clicks arriving before the bridge starts work.
	_action("constructUpgrade:iron","iron")
	_action("constructUpgrade:iron","iron")
	await _settled()
	if not _operations34_check(info.queues.building.active==1,"duplicate click blocked"): return false
	await _qa_capture(out,"construction-after-acceleration")
	# Native detail and back navigation keep the original list position.
	await _operations34_mouse(iron.view.get_global_rect().get_center())
	if not _operations34_check(screen=="resources" and district_building=="iron","facility detail link"): return false
	await _dispatch_qa_click("nav:regionHome")
	await get_tree().process_frame
	if not _operations34_check(screen=="base" and base_panel=="construction" and construction_list.scroll_vertical==scroll,"back retains list"): return false
	_navigate("commandTraining")
	for amount in [1,10,100,1000]:
		await _dispatch_qa_click("leadBatch:"+str(amount))
		if not _operations34_check(leadership_attempts==amount,"four batch choices"): return false
	var books=s.commander.books
	gold=s.wallet.gold
	await _dispatch_qa_click("buyBooks")
	await _settled()
	if not _operations34_check(not confirm_dialog.visible and s.commander.books==books+1000 and s.wallet.gold==gold-19000,"direct book purchase"): return false
	gold=s.wallet.gold
	await _dispatch_qa_click("trainGold")
	await _settled()
	if not _operations34_check(not confirm_dialog.visible and s.commander.leadership==121 and s.wallet.gold==gold-19,"level 121 and actual one attempt cost"): return false
	if not _operations34_check(s.leadershipHistory.back().requested==1000 and s.leadershipHistory.back().attempts==1,"1000 recorded with success stop"): return false
	await _qa_capture(out,"training-121")
	await _dispatch_qa_click("leadHistory")
	await _qa_capture(out,"training-history")
	await _dispatch_qa_click("goBack")
	_navigate("prestige")
	await _settled()
	if not _operations34_check(prestige_page==13 and info.prestige.level==131 and info.prestige.rank=="上将" and info.prestige.levels[0].level==131,"prestige beyond 120"): return false
	await _qa_capture(out,"prestige-131")
	await _dispatch_qa_click("prestigeNext")
	await _settled()
	if not _operations34_check(info.prestige.levels[0].level==141,"future prestige page"): return false
	# RepairAll now uses its queued quote immediately, with no bulk instant-completion bypass.
	_navigate("repair")
	await _dispatch_qa_click("repairAll")
	await _settled()
	if not _operations34_check(not confirm_dialog.visible and info.queues.repair.active==1 and s.damaged.tank_t7==0,"direct repair queues"): return false
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["base","commandTraining","prestige"]:
				_navigate(page)
				if page=="base": base_panel="construction"
				if page=="prestige": await _settled()
				var name="%s-%dx%d-%d"%[page,window_size.x,window_size.y,int(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	_toggle_fullscreen()
	_navigate("base")
	base_panel="construction"
	await _qa_capture(out,"construction-fullscreen")
	_toggle_fullscreen()
	FileAccess.open(out.path_join("operations34-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"scroll":scroll,"leadership":s.commander.leadership,"prestige":info.prestige.level,"captures":captures,"save_root":save_root},"  "))
	return true

func _research35_check(ok,label):
	if not ok: print("V35_FAILED: ",label," toast: ",toast)
	return ok

func _research35_qa(out):
	if not _research35_check("smoke" in save_root,"save isolation"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("queues")
	await _dispatch_qa_click("dispatchSelect:research")
	await _dispatch_qa_click("dispatchTab:arrange")
	for i in range(4): await _dispatch_qa_click("queueNext")
	if not _research35_check(queue_page==4,"research page reached"): return false
	var paid=s.wallet.duplicate(true)
	var cost=info.researchQuotes.attack.unitCost.duplicate(true)
	await _dispatch_qa_click("dispatchResearch:attack")
	await _settled()
	if not _research35_check(not confirm_dialog.visible and info.queues.research.active==1 and queue_page==4,"direct research stays on page"): return false
	for key in cost:
		if not _research35_check(s.wallet[key]==paid[key]-cost[key],"material paid once "+key): return false
	for tech in ["hp","ballistics","survey"]:
		await _dispatch_qa_click("dispatchResearch:"+tech)
		await _settled()
	if not _research35_check(info.queues.research.waiting==3,"three waiting projects"): return false
	await _qa_capture(out,"research-active-queue")
	var active=info.researchQuotes.attack.booked
	var gold=s.wallet.gold
	var level=s.tech.attack
	await _dispatch_qa_click("accelerate:research:"+str(int(active.seq)))
	await _settled()
	if not _research35_check(not confirm_dialog.visible and s.tech.attack==level+1 and s.wallet.gold==gold-active.acceleration and queue_page==4,"one click acceleration exact cost"): return false
	if not _research35_check(not info.researchQuotes.hp.booked.waiting and info.researchQuotes.ballistics.booked.waiting,"FIFO promotion"): return false
	await _qa_capture(out,"research-promoted")
	await _dispatch_qa_click("dispatchTechView:hp")
	if not _research35_check(screen=="research" and selected_tech=="hp","tree opens same technology"): return false
	active=info.researchQuotes.hp.booked
	gold=s.wallet.gold
	await _qa_capture(out,"research-tree-accelerate")
	await _dispatch_qa_click("accelerate:research:"+str(int(active.seq)))
	await _settled()
	if not _research35_check(not confirm_dialog.visible and s.tech.hp==31 and s.wallet.gold==gold-active.acceleration,"tree direct acceleration"): return false
	_navigate("queues")
	dispatch_selected="research"
	dispatch_tab="arrange"
	queue_page=4
	var captures=[]
	for size_value in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=size_value
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for view in ["research-queue","main36","core20"]:
				if view=="research-queue":
					_navigate("queues")
					dispatch_selected="research"
					dispatch_tab="arrange"
					queue_page=4
				else:
					_navigate("campaign")
					campaign_mode="stage" if view=="main36" else "dungeon"
					selected_stage=575
					campaign_chapter_page=5
					selected_dungeon=319
					core_chapter_page=3
				var name="%s-%dx%d-%d"%[view,size_value.x,size_value.y,int(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("campaign")
	campaign_mode="stage"
	campaign_chapter_page=0
	for i in range(5): await _dispatch_qa_click("chapterPage")
	await _dispatch_qa_click("chapter:35")
	await _dispatch_qa_click("stage:575")
	if not _research35_check(campaign_chapter_page==5 and selected_stage==575,"main chapter pagination"): return false
	await _dispatch_qa_click("attack")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	_action("battleSkip")
	if not _research35_check(settlement_visible and report.winner==0 and s.cleared.size()==576,"main endpoint settlement"): return false
	await _qa_capture(out,"main36-result")
	await _dispatch_qa_click("nav:campaign")
	await _dispatch_qa_click("campaignMode:dungeon")
	core_chapter_page=0
	for i in range(3): await _dispatch_qa_click("coreChapterPage")
	await _dispatch_qa_click("coreChapter:19")
	await _dispatch_qa_click("dungeon:319")
	if not _research35_check(selected_dungeon==319 and catalog.dungeons[319].guardTech==384,"core chapter pagination and strength"): return false
	await _dispatch_qa_click("dungeonAttack")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	_action("battleSkip")
	if not _research35_check(settlement_visible and report.winner==0 and s.arsenal.cleared.size()==320 and report.growth.books==20,"core endpoint settlement"): return false
	await _qa_capture(out,"core20-result")
	var snapshot=report.duplicate(true)
	var wallet=s.wallet.duplicate(true)
	var cores=s.arsenal.cores.duplicate(true)
	_action("battleReplay")
	if not _research35_check(not _battle_done() and battle_index==0,"replay entered"): return false
	_action("battleSkip")
	if not _research35_check(s.wallet==wallet and s.arsenal.cores==cores,"replay no re-credit"): return false
	request({"op":"load","id":s.id})
	await _settled()
	if not _research35_check(s.cleared.size()==576 and s.arsenal.cleared.size()==320 and s.reports[0].id==snapshot.id,"save reload new endpoints"): return false
	_navigate("queues")
	dispatch_selected="research"
	dispatch_tab="arrange"
	queue_page=4
	_toggle_fullscreen()
	await _qa_capture(out,"research-fullscreen")
	_toggle_fullscreen()
	FileAccess.open(out.path_join("research35-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"main_chapters":36,"core_chapters":20,"direct_research":true,"inline_acceleration":true,"fifo_promotion":true,"tree_acceleration":true,"page_retained":true,"save_reload":true,"replay_no_credit":true,"captures":captures,"save_root":save_root},"  "))
	return true

func _combat37_check(ok,label):
	if not ok: print("V37_FAIL: ",label," screen=",screen," fatal=",fatal," toast=",toast)
	return ok

func _combat37_qa(out):
	if not _combat37_check("smoke" in save_root,"isolated profile"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("commandTraining")
	for id in ["skill","initiativeSkill","extraFireSkill"]:
		await _dispatch_qa_click(id)
		await _settled()
	if not _combat37_check(screen=="commandTraining" and s.commander.skillPoints==0 and s.commander.attackSkill==121 and s.commander.initiativeSkill==121 and s.commander.extraFireSkill==121 and info.leadership==2723,"three skills above 120 and new capacity"): return false
	_navigate("base")
	await _dispatch_qa_click("dispatchOpen:research")
	await _qa_capture(out,"base-expanded")
	if not _combat37_check(await _research36_seek("defense"),"scroll to new research"): return false
	var row=research_list.rows.defense
	var cost=info.researchQuotes.defense.unitCost.duplicate(true)
	var wallet=s.wallet.duplicate(true)
	await _operations34_mouse(row.upgrade.get_global_rect().get_center())
	await _settled()
	for key in cost:
		if not _combat37_check(s.wallet[key]==wallet[key]-cost[key],"research charge "+key): return false
	var job=info.researchQuotes.defense.booked
	var gold=s.wallet.gold
	await _qa_capture(out,"defense-working")
	research_list.scroll_vertical+=maxi(0,int(row.speed.get_global_rect().get_center().y-620))
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await _operations34_mouse(row.speed.get_global_rect().get_center())
	await _settled()
	await _qa_capture(out,"defense-completed")
	if not _combat37_check(s.tech.defense==31 and s.wallet.gold==gold-job.acceleration and info.unitStats.tank_t7.damageReduction==775 and not confirm_dialog.visible,"research completion feeds real attributes"): return false
	_navigate("research")
	research_branch="combat"
	selected_tech="defense"
	await _qa_capture(out,"research-combat")
	if not _combat37_check(buttons.filter(func(b):return b.id.begins_with("techSelect:") and b.rect.size==Vector2(282,105)).size()==10,"ten visible combat nodes"): return false
	for node in catalog.researchTree:
		if node.branch=="combat" and not _combat37_check(Rect2(40,268,1054,480).encloses(_tech_rect(node)),"node bounds "+node.id): return false
	# Actual UI path: challenge -> deployment -> result -> next battle (no deployment).
	_navigate("campaign")
	campaign_mode="stage"
	selected_stage=0
	await _dispatch_qa_click("attack")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	_action("battleSkip")
	await _qa_capture(out,"result-next")
	if not _combat37_check(report.winner==0 and settlement_visible,"first victory"): return false
	var reports=s.reports.size()
	_action("battleNext")
	_action("battleNext")
	await _settled()
	if not _combat37_check(screen=="battle" and report.target.stage==1 and s.reports.size()==reports+1 and not _battle_done(),"direct next and duplicate click guard"): return false
	_action("battleSkip")
	_report_details()
	if not _combat37_check("比例减伤" in details_text.text and "暴击额外伤害" in details_text.text,"historical properties present"): return false
	details_dialog.hide()
	_navigate("campaign")
	campaign_mode="dungeon"
	selected_dungeon=0
	await _dispatch_qa_click("dungeonAttack")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	_action("battleSkip")
	if not _combat37_check(report.winner==0 and not _next_battle_target().is_empty(),"core first victory"): return false
	await _dispatch_qa_click("battleNext")
	await _settled()
	if not _combat37_check(screen=="battle" and report.target.dungeonId==catalog.dungeons[1].id and not _battle_done(),"core direct next"): return false
	_action("battleSkip")
	var result_id=report.id
	reports=s.reports.size()
	command({"type":"formation","slots":[null,null,null,null,null,null]})
	await _settled()
	await _dispatch_qa_click("battleNext")
	await _settled()
	if not _combat37_check(report.id==result_id and s.reports.size()==reports and screen=="battle" and _battle_done() and not toast.is_empty(),"empty army blocks next without losing result"): return false
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			for page in ["commandTraining","research","attributes"]:
				_navigate(page)
				if page=="research":
					research_branch="combat"
					selected_tech="defense"
				if page=="attributes":
					attribute_scope="unit"
					selected_class=0
					tier=7
				var name="%s-%dx%d-%d"%[page,window_size.x,window_size.y,int(scale_value*100)]
				await _qa_capture(out,name)
				captures.append(name)
	_toggle_fullscreen()
	await _qa_capture(out,"attributes-fullscreen")
	_toggle_fullscreen()
	get_window().size=Vector2i(1280,720)
	_navigate("library")
	library_category="all"
	library_query=""
	_library_choose("defense")
	await _qa_capture(out,"library-defense")
	if not _combat37_check(_library_entries().size()==40 and "目标组总防御" in library_reader.text,"current library formulas"): return false
	await _dispatch_qa_click("libraryGo")
	if not _combat37_check(screen=="research" and research_branch=="combat" and selected_tech=="defense","library research destination"): return false
	# Read an old ruleset through the packaged bridge; replay and skip never pay again.
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("legacy-save.json"))})
	await _settled()
	if not _combat37_check(s.tech.defense==0 and s.tech.criticalDamage==0,"old research defaults"): return false
	wallet=s.wallet.duplicate(true)
	var original=s.reports[0].duplicate(true)
	request({"op":"report","id":original.id})
	await _settled()
	_action("battleSkip")
	_action("battleReplay")
	_action("battleSkip")
	if not _combat37_check(s.wallet==wallet and s.reports[0]==original and report.ruleset=="classic-combat-v0.31","old replay preserved and idempotent"): return false
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("large-save.json"))})
	await _settled()
	_navigate("army")
	selected_slot=0
	await _dispatch_qa_click("slotcount")
	name_input.text="123456"
	_text_confirmed()
	text_dialog.hide()
	await _dispatch_qa_click("formationSave")
	await _settled()
	if not _combat37_check(info.leadership==323765 and s.formation[0].count==123456,"large capacity manual deployment"): return false
	FileAccess.open(out.path_join("combat37-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"save_root":save_root,"skills_above_120":true,"capacity_at_192":2723,"combat_nodes":10,"research_payment_completion":true,"direct_next_main_core":true,"duplicate_click_guard":true,"empty_next_blocked":true,"large_manual_count":123456,"library_formula_destination":true,"old_replay_unchanged":true,"captures":captures,"fullscreen":true},"  "))
	return true

func _research36_check(ok,label):
	if not ok: print("V36_FAILED: ",label," toast: ",toast)
	return ok

func _research36_seek(id):
	# A bridge response can arrive before native controls clear their pending state.
	# Wait for the rendered layout before measuring/clicking a compact row.
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var button=research_list.rows[id].upgrade
	for i in range(300):
		var visible_area=research_list.get_global_rect().grow(-4)
		if visible_area.encloses(button.get_global_rect()): return true
		await _operations34_wheel(visible_area.get_center())
	print("RESEARCH_SEEK_FAILED: ",id," y=",button.get_global_rect().get_center().y," scroll=",research_list.scroll_vertical," visible=",research_list.visible)
	return false

func _research36_qa(out):
	if not _research36_check("smoke" in save_root,"isolated profile"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_navigate("base")
	await _dispatch_qa_click("dispatchOpen:research")
	await _qa_capture(out,"research-expanded")
	if not _research36_check(screen=="base" and base_panel=="research" and research_list.visible and research_list.rows.size()==catalog.researchTree.size(),"opens in base all technologies"): return false
	if not _research36_check(not construction_list.visible and research_list.rows.resourceOutput.upgrade.disabled,"maxed and exclusive panel"): return false
	if not _research36_check(await _research36_seek("attack"),"wheel reaches combat research"): return false
	var scroll=research_list.scroll_vertical
	var row=research_list.rows.attack
	var gold=s.wallet.gold
	var materials=s.wallet.duplicate(true)
	var cost=info.researchQuotes.attack.unitCost.duplicate(true)
	await _operations34_mouse(row.upgrade.get_global_rect().get_center())
	await _settled()
	await _qa_capture(out,"research-working")
	if not _research36_check(not confirm_dialog.visible and screen=="base" and row.speed.visible and research_list.scroll_vertical==scroll,"direct research and scroll retained"): return false
	for key in cost:
		if not _research36_check(s.wallet[key]==materials[key]-cost[key],"single payment "+key): return false
	# A timer-driven refresh cannot recreate the row or reset its scroll position.
	var row_identity=row.upgrade.get_instance_id()
	request({"op":"tick"})
	await _settled()
	await _qa_capture(out,"research-timer")
	if not _research36_check(row.upgrade.get_instance_id()==row_identity and research_list.scroll_vertical==scroll,"refresh stable controls"): return false
	# Enter from a focused native button, as well as mouse operation.
	row.view.grab_focus()
	var enter=InputEventKey.new()
	enter.keycode=KEY_ENTER
	enter.pressed=true
	get_viewport().push_input(enter,true)
	enter=InputEventKey.new()
	enter.keycode=KEY_ENTER
	enter.pressed=false
	get_viewport().push_input(enter,true)
	await get_tree().process_frame
	if not _research36_check(screen=="research" and selected_tech=="attack","keyboard detail entry"): return false
	await _dispatch_qa_click("goBack")
	await _qa_capture(out,"research-return")
	if not _research36_check(screen=="base" and base_panel=="research" and research_list.scroll_vertical==scroll,"detail return retains list"): return false
	var job=info.researchQuotes.attack.booked
	gold=s.wallet.gold
	await _operations34_mouse(row.speed.get_global_rect().get_center())
	await _settled()
	await _qa_capture(out,"research-completed")
	if not _research36_check(s.tech.attack==31 and s.wallet.gold==gold-job.acceleration and not row.speed.visible and not row.upgrade.disabled and research_list.scroll_vertical==scroll and not confirm_dialog.visible,"one click gold finish"): return false
	# Collapse/reopen retains research position independently of construction.
	await _dispatch_qa_click("basePanel:dispatch")
	await _dispatch_qa_click("dispatchOpen:building")
	await _qa_capture(out,"construction-independent")
	if not _research36_check(construction_list.visible and not research_list.visible and construction_list.scroll_vertical==0,"construction independent scroll"): return false
	await _dispatch_qa_click("basePanel:dispatch")
	await _dispatch_qa_click("dispatchOpen:research")
	await _qa_capture(out,"research-reopened")
	if not _research36_check(research_list.scroll_vertical==scroll,"collapse remembers position"): return false
	# Same row cannot enqueue twice before a command response arrives.
	row.upgrade.pressed.emit()
	row.upgrade.pressed.emit()
	await _settled()
	if not _research36_check(info.queues.research.active==1 and info.queues.research.waiting==0,"duplicate press guarded"): return false
	if not _research36_check(await _research36_seek("hp"),"scroll to next technology"): return false
	var hp=research_list.rows.hp
	await _operations34_mouse(hp.upgrade.get_global_rect().get_center())
	await _settled()
	await _qa_capture(out,"research-waiting")
	if not _research36_check(info.researchQuotes.hp.booked.waiting and hp.upgrade.disabled and not hp.speed.visible,"waiting project no bypass"): return false
	for tech in ["ballistics","armorPlating"]:
		if not await _research36_seek(tech): return false
		await _operations34_mouse(research_list.rows[tech].upgrade.get_global_rect().get_center())
		await _settled()
	await _qa_capture(out,"research-full-queue")
	if not _research36_check(info.queues.research.waiting==3 and research_list.rows.survey.upgrade.disabled and "队列已满" in research_list.rows.survey.status.text,"full queue reason"): return false
	# Completing the active project promotes hp in-place and preserves the current scroll.
	job=info.researchQuotes.attack.booked
	command({"type":"accelerate","kind":"research","seq":int(job.seq)})
	await _settled()
	research_list.scroll_vertical=scroll
	await _qa_capture(out,"research-promoted")
	if not _research36_check(not info.researchQuotes.hp.booked.waiting and hp.speed.visible,"waiting becomes active"): return false
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			# Frame the full active card for screenshots after each typography reflow.
			research_list.scroll_vertical+=int(hp.title.get_global_rect().position.y-235)
			await get_tree().process_frame
			var name="base-research-%dx%d-%d"%[window_size.x,window_size.y,int(scale_value*100)]
			await _qa_capture(out,name)
			captures.append(name)
			for parts in research_list.rows.values():
				if not _research36_check(parts.cost.get_line_count()<=4,"full materials visible"): return false
			if not _research36_check(research_list.get_rect()==Rect2(1207,215,377,554),"sidebar boundaries"): return false
	_toggle_fullscreen()
	await _qa_capture(out,"research-fullscreen")
	_toggle_fullscreen()
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	# Gold shortage is visible and cannot charge or complete the job.
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("no-gold-save.json"))})
	await _settled()
	await _dispatch_qa_click("dispatchOpen:research")
	await _qa_capture(out,"research-new-save-top")
	if not _research36_check(research_list.scroll_vertical==0,"new save resets scroll"): return false
	if not await _research36_seek("attack"): return false
	await _qa_capture(out,"research-gold-shortage")
	row=research_list.rows.attack
	if not _research36_check(row.speed.disabled and "金币不足" in row.speed.tooltip_text,"gold shortage feedback"): return false
	await _operations34_mouse(row.speed.get_global_rect().get_center())
	await _settled()
	if not _research36_check(s.wallet.gold==0 and s.tech.attack==30,"disabled acceleration no effect"): return false
	var escape=InputEventKey.new()
	escape.keycode=KEY_ESCAPE
	escape.pressed=true
	_unhandled_key_input(escape)
	await _qa_capture(out,"research-collapsed")
	if not _research36_check(screen=="base" and base_panel=="dispatch" and not research_list.visible,"escape collapses"): return false
	FileAccess.open(out.path_join("research36-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"native_inline_research":true,"scroll":scroll,"stable_rows":true,"direct_acceleration":true,"fifo":true,"full_queue":true,"gold_shortage":true,"detail_back":true,"keyboard":true,"captures":captures,"save_root":save_root},"  "))
	return true

func _campaign38_check(ok,label):
	if not ok: print("V38_FAIL: ",label," screen=",screen," fatal=",fatal," toast=",toast)
	return ok

func _campaign38_qa(out):
	if not _campaign38_check("smoke" in save_root,"isolated profile"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	campaign_mode="stage"
	_navigate("campaign")
	selected_stage=0
	campaign_chapter_page=0
	await _qa_capture(out,"main-first")
	if not _campaign38_check(not buttons.filter(func(b):return b.id=="chapterPagePrev")[0].enabled,"main first boundary"): return false
	for i in range(5):
		if not await _dispatch_qa_click("chapterPage"): return false
	if not _campaign38_check(campaign_chapter_page==5,"main forward"): return false
	await _qa_capture(out,"main-last")
	if not _campaign38_check(not buttons.filter(func(b):return b.id=="chapterPage")[0].enabled,"main last boundary"): return false
	await _dispatch_qa_click("chapterPagePrev")
	await _dispatch_qa_click("chapter:24")
	var selected=selected_stage
	var toggle=buttons.filter(func(b):return b.id=="campaignMode:dungeon")[0].rect
	await _dispatch_qa_click("campaignMode:dungeon")
	core_chapter_page=0
	await _qa_capture(out,"core-first")
	if not _campaign38_check(toggle==buttons.filter(func(b):return b.id=="campaignMode:stage")[0].rect,"same toggle position"): return false
	if not _campaign38_check(not buttons.filter(func(b):return b.id=="coreChapterPagePrev")[0].enabled,"core first boundary"): return false
	for i in range(3): await _dispatch_qa_click("coreChapterPage")
	await _qa_capture(out,"core-last")
	if not _campaign38_check(core_chapter_page==3 and not buttons.filter(func(b):return b.id=="coreChapterPage")[0].enabled,"core last boundary"): return false
	await _dispatch_qa_click("coreChapterPagePrev")
	await _dispatch_qa_click("coreChapter:10")
	var core_selected=selected_dungeon
	for i in range(3):
		await _dispatch_qa_click("campaignMode:stage")
		await _dispatch_qa_click("campaignMode:dungeon")
	if not _campaign38_check(selected_stage==selected and selected_dungeon==core_selected and campaign_chapter_page==4 and core_chapter_page==2,"toggle preserves both positions"): return false
	await _dispatch_qa_click("enemyAttributes")
	if not _campaign38_check(details_dialog.visible and "指挥官" in details_text.text and "暴击额外伤害" in details_text.text and "抗暴装甲" in details_text.text and "在场车系光环" in details_text.text,"complete core modifiers"): return false
	await _qa_capture(out,"core-attributes")
	details_dialog.hide()
	await _dispatch_qa_click("campaignMode:stage")
	await _dispatch_qa_click("enemyAttributes")
	if not _campaign38_check("攻击加成 +0.0%" in details_text.text and "先手 100" in details_text.text,"main base enemy stats"): return false
	await _qa_capture(out,"main-attributes")
	details_dialog.hide()
	selected_stage=0
	await _dispatch_qa_click("training")
	await _dispatch_qa_click("deploymentEnemy")
	await _dispatch_qa_click("enemyAttributes")
	if not _campaign38_check(details_dialog.visible and "先手 100" in details_text.text,"deployment attributes"): return false
	details_dialog.hide()
	await _dispatch_qa_click("deploymentCancel")
	_navigate("world")
	for site in s.world:
		if site.level>=60 and site.kind=="mine":
			selected_site=site.id
			break
	await _dispatch_qa_click("scoutDetails")
	await _dispatch_qa_click("enemyAttributes")
	if not _campaign38_check("守军属性未知" in details_text.text,"unknown guards hidden"): return false
	details_dialog.hide()
	await _dispatch_qa_click("scout")
	await _settled()
	await _qa_capture(out,"world-intelligence")
	await _dispatch_qa_click("enemyAttributes")
	if not _campaign38_check("已侦察" in details_text.text and "攻击加成" in details_text.text,"known world bonuses"): return false
	await _qa_capture(out,"world-attributes")
	details_dialog.hide()
	var known=_world_enemy_attributes(selected_site)
	known.stale=true
	if not _campaign38_check("情报已过期" in _enemy_attribute_text(known),"stale label"): return false
	await _dispatch_qa_click("gather")
	await _dispatch_qa_click("deploymentEnemy")
	await _dispatch_qa_click("enemyAttributes")
	if not _campaign38_check("已侦察" in details_text.text and deployment.attributes.commander==info.knownGuardCommanders[selected_site],"world deployment same snapshot"): return false
	details_dialog.hide()
	await _dispatch_qa_click("deploymentCancel")
	campaign_mode="dungeon"
	_navigate("campaign")
	selected_dungeon=0
	core_chapter_page=0
	await _dispatch_qa_click("dungeonTraining")
	await _dispatch_qa_click("deploymentConfirm")
	await _settled()
	battle_paused=true
	if not _campaign38_check(screen=="battle" and report.initial[1]==catalog.dungeons[0].enemy.army and report.tactics.teams[1]==catalog.dungeons[0].enemy.commander,"actual battle matches preview"): return false
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1920,1080)]:
		get_window().size=window_size
		for scale_value in [1.0,1.2]:
			ui_scale=scale_value
			screen="battle"
			var suffix="%dx%d-%d"%[window_size.x,window_size.y,int(scale_value*100)]
			await _qa_capture(out,"battle-"+suffix)
			for mode in ["stage","dungeon"]:
				campaign_mode=mode
				screen="campaign"
				if mode=="stage": selected_stage=395;campaign_chapter_page=4
				else: selected_dungeon=95;core_chapter_page=1
				await _qa_capture(out,mode+"-"+suffix)
			captures.append(suffix)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("legacy-save.json"))})
	await _settled()
	var original=s.reports[0].duplicate(true)
	var prestige=s.commander.prestige
	request({"op":"report","id":original.id})
	await _settled()
	_action("battleSkip")
	_action("battleReplay")
	_action("battleSkip")
	if not _campaign38_check(s.reports[0]==original and s.commander.prestige==prestige,"historical rewards unchanged"): return false
	FileAccess.open(out.path_join("campaign38-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"two_way_navigation":true,"bounded_pages":true,"fixed_toggle_and_retained_selection":true,"main_core_enemy_attributes":true,"world_scout_privacy":true,"deployment_same_stats":true,"battle_snapshot_matches":true,"historical_rewards_unchanged":true,"captures":captures,"save_root":save_root},"  "))
	return true

func _defense39_qa(out):
	if not _campaign38_check("smoke" in save_root,"v39 isolated profile"): return false
	muted=true
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("ready-save.json"))})
	await _settled()
	poll=-10000
	var st=info.unitStats.tank_t7
	if not _campaign38_check(st.baseDefense==92 and st.defense==147 and st.damageReduction==750,"vehicle defense and independent reduction"): return false
	if not _campaign38_check(info.attributes.byUnit.tank_t7.rows.size()==11,"eleven attribute rows"): return false
	var captures=[]
	for window_size in [Vector2i(1180,680),Vector2i(1920,1080)]:
		get_window().size=window_size
		ui_scale=1.2 if window_size.x==1180 else 1.0
		selected_class=0
		tier=7
		attribute_scope="unit"
		for page in ["attributes","factory","research"]:
			_navigate(page)
			if page=="factory": selected_factory="factory";production_mode="produce"
			if page=="research": research_branch="combat";selected_tech="armorPlating"
			var name="%s-%dx%d"%[page,window_size.x,window_size.y]
			await _qa_capture(out,name)
			captures.append(name)
	get_window().size=Vector2i(1280,720)
	ui_scale=1.0
	_compare_details("tank_t7")
	if not _campaign38_check("防御 147" in details_text.text and "比例减伤" in details_text.text and "指挥官先手" in details_text.text,"vehicle details"): return false
	await _qa_capture(out,"vehicle-defense")
	details_dialog.hide()
	_enemy_attributes(catalog.dungeons[0].enemy)
	if not _campaign38_check("本组总防御" in details_text.text and "比例减伤" in details_text.text,"enemy defense display"): return false
	await _qa_capture(out,"enemy-defense")
	details_dialog.hide()
	_navigate("library")
	_library_choose("defense")
	if not _campaign38_check("攻击不超过防御时为0伤害" in library_reader.text and "比例减伤" in library_reader.text,"library damage order"): return false
	await _qa_capture(out,"library-defense")
	command({"type":"battle","stage":0,"training":true})
	await _settled()
	_action("battleSkip")
	_report_details()
	if not _campaign38_check(report.ruleset=="classic-combat-v0.39" and "目标组总防御" in details_text.text and "车辆防御" in details_text.text,"new battle snapshot formula"): return false
	await _qa_capture(out,"report-defense")
	details_dialog.hide()
	if not _campaign38_check(_hit_number_style({"miss":false,"critical":true,"damage":0}).label=="未破防","zero hit feedback"): return false
	request({"op":"import","text":FileAccess.get_file_as_string(out.path_join("legacy-save.json"))})
	await _settled()
	var original=s.reports[0].duplicate(true)
	request({"op":"report","id":original.id})
	await _settled()
	_action("battleSkip")
	_action("battleReplay")
	_action("battleSkip")
	if not _campaign38_check(s.reports[0]==original,"old replay unchanged"): return false
	FileAccess.open(out.path_join("defense39-ui.json"),FileAccess.WRITE).store_string(JSON.stringify({"pass":true,"base_defense":92,"effective_defense":147,"reduction_rating":750,"eleven_rows":true,"enemy_and_vehicle_details":true,"new_report_formula":true,"zero_hit_feedback":true,"old_replay_unchanged":true,"captures":captures,"save_root":save_root},"  "))
	return true
