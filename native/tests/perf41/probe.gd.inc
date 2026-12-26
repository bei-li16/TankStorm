# Appended only to a copy of game.gd. Both builds must use this same probe.
var probe_start = 0
var probe_calls = []
var probe_dir = ""

func _probe_mark(tag, data = {}):
	var file = FileAccess.open(probe_dir.path_join("mark.json"), FileAccess.WRITE)
	data.tag = tag
	data.t = Time.get_ticks_msec()
	file.store_string(JSON.stringify(data))
	file.close()
	print("PROBE ", JSON.stringify(data))

func _probe_scene(page, replay, warmup, duration):
	_probe_mark("warm-" + page)
	for part in [warmup, duration]:
		if part == duration:
			_probe_mark(page, {
				"size": str(get_window().size),
				"mode": get_window().mode,
				"page": screen,
			})
			probe_calls = []
		var frames = []
		var last = Time.get_ticks_usec()
		var until = last + part * 1000000
		var cycles = 0
		while last < until:
			await get_tree().process_frame
			var tick = Time.get_ticks_usec()
			frames.append((tick - last) / 1000.0)
			last = tick
			if screen == "battle" and _battle_done():
				open_report(replay)
				cycles += 1
		if part == duration:
			frames.sort()
			_probe_mark("stop-" + page, {
				"n": frames.size(),
				"med": frames[frames.size() / 2],
				"p95": frames[int(frames.size() * 0.95)],
				"cycles": cycles,
				"gpuMiB": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0,
				"rpc": probe_calls,
			})
			await get_tree().create_timer(0.5).timeout

func _profile():
	probe_dir = OS.get_environment("PROBE_DIR")
	var fixture = probe_dir.get_base_dir()
	var short = OS.get_environment("PROBE_SHORT") == "yes"
	var warmup = 1 if short else 30
	var duration = 3 if short else 60
	while s.is_empty() and fatal == "":
		await get_tree().process_frame
	if not fatal.is_empty():
		printerr(fatal)
		get_tree().quit(5)
		return
	await RenderingServer.frame_post_draw
	_probe_mark("ready", {
		"size": str(get_window().size),
		"gpu": RenderingServer.get_video_adapter_name(),
		"calls": probe_calls,
	})
	var fixture_report = JSON.parse_string(FileAccess.get_file_as_string(fixture.path_join("battle.json")))
	for page in ["base", "jobs", "min", "world", "reports", "1x", "4x"]:
		if page in ["jobs", "reports"]:
			var path = "archive.json" if page == "reports" else "full.json"
			request({"op": "import", "text": FileAccess.get_file_as_string(fixture.path_join(path))})
			await _settled()
			if s.get("jobBacklog", []).size() != 15 or (page == "reports" and s.reports.size() != 400):
				printerr("Bad fixture ", page, " ", toast)
				get_tree().quit(7)
				return
		if page == "min":
			get_window().mode = Window.MODE_MINIMIZED
		if page == "world":
			get_window().mode = Window.MODE_WINDOWED
			get_window().size = Vector2i(1920, 1080)
		if page in ["base", "world", "reports"]:
			_navigate(page)
		if page in ["1x", "4x"]:
			open_report(fixture_report)
			battle_speed = 1.0 if page == "1x" else 4.0
		await _probe_scene(page, fixture_report, warmup, duration)

	_navigate("base")
	await get_tree().create_timer(3).timeout
	_probe_mark("pre-switch")
	await get_tree().create_timer(1).timeout
	var lat = []
	for i in range(100):
		var at = Time.get_ticks_usec()
		_navigate(["world", "reports", "army", "base"][i % 4])
		await RenderingServer.frame_post_draw
		lat.append((Time.get_ticks_usec() - at) / 1000.0)
	lat.sort()
	await get_tree().create_timer(5).timeout
	_probe_mark("post-switch", {"p95": lat[95], "med": lat[50]})
	await get_tree().create_timer(1).timeout
	var at = Time.get_ticks_msec()
	command({"type": "rest", "minutes": 43200})
	await _settled()
	_probe_mark("rest", {
		"elapsed": Time.get_ticks_msec() - at,
		"remaining": s.jobBacklog.size(),
		"toast": toast,
	})
	await get_tree().create_timer(1).timeout
	get_tree().quit()
