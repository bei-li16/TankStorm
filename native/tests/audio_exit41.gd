extends SceneTree

# Run with --display-driver headless --audio-driver WASAPI (and Dummy).
# Add -- --active for all 16 voices, -- --paused to close mid-pause, or
# -- --idle for the no-playback path. Check stderr *after* Godot exits.
class AudioGame extends "res://scripts/game.gd":
	func _ready():
		# Exercise the production close handler without booting a save session.
		set_process(false)
		hide()

func _initialize():
	call_deferred("_run_test")

func _run_test():
	var game = AudioGame.new()
	root.add_child(game)
	game.test_mode = true
	game.screen = "battle"
	game.player = AudioStreamPlayer.new()
	game.add_child(game.player)
	for i in range(16):
		var voice = AudioStreamPlayer.new()
		game.add_child(voice)
		game.battle_voices.append(voice)
	game.battle_audio.rocket_impact = load("res://assets/audio/rocket_impact.wav")
	game.battle_audio.rocket_fire = load("res://assets/audio/rocket_fire.wav")
	game.battle_audio.vehicle_destroyed = load("res://assets/audio/vehicle_destroyed.wav")
	var args = OS.get_cmdline_user_args()
	var ok = true
	# Keep stress bursts local to the mixer, not the user's speakers.
	AudioServer.set_bus_mute(0, true)
	if "--active" in args:
		for i in range(4):
			game._battle_sound("rocket", "fire")
			game._battle_sound("rocket", "impact")
			game._battle_sound("rocket", "impact")
			game._battle_sound("vehicle", "destroyed")
		await create_timer(0.025).timeout
		game._sound(false)
		ok = game.player.playing and game.battle_voices.all(func(v): return v.playing)
	elif not "--idle" in args:
		game._battle_sound("rocket", "fire")
		ok = game.battle_voices[0].playing
		await create_timer(0.08).timeout
		game._battle_sound("rocket", "impact")
		ok = ok and game.battle_voices[4].playing and game.battle_audio_events.size() == 2
		await create_timer(0.09).timeout
		game.battle_paused = true
		game._sync_battle_audio()
		ok = ok and game.battle_voices[4].stream_paused
		await create_timer(0.09).timeout
		if not "--paused" in args:
			game.muted = true
			game._sync_battle_audio()
			for player in game.battle_voices:
				ok = ok and not player.playing
			game.muted = false
			game._sync_battle_audio()
			game._stop_battle_audio()
			if "--drain" in args:
				await create_timer(0.10).timeout
	var refs = game.battle_audio.values().map(func(stream): return weakref(stream))
	if game.player.stream:
		refs.append(weakref(game.player.stream))
	var frame = Engine.get_process_frames()
	await game._request_quit()
	ok = ok and game.shutting_down and not game.can_process()
	ok = ok and refs.all(func(ref): return ref.get_ref() == null)
	ok = ok and game.battle_voices.all(func(v): return not v.has_stream_playback() and v.stream == null)
	if "--idle" in args:
		ok = ok and frame == Engine.get_process_frames()
	game._sound(false)
	game._battle_sound("rocket", "impact")
	ok = ok and game.player.stream == null and game.battle_audio.is_empty()
	print("AUDIO_EXIT41 ", ok, " ", AudioServer.get_driver_name(), " ", args, " frames=", Engine.get_process_frames() - frame)
	if not ok:
		push_error("Shutdown did not release audio")
		quit(1)
