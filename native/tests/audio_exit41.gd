extends SceneTree

# Run with a real audio driver. Repeat with and without -- --drain and check
# stderr for shutdown diagnostics, which Godot can emit after the final print.
func _initialize():
	call_deferred("_run_test")

func _run_test():
	var game = load("res://scripts/game.gd").new()
	game.test_mode = true
	game.screen = "battle"
	for i in range(16):
		var voice = AudioStreamPlayer.new()
		root.add_child(voice)
		game.battle_voices.append(voice)
	game.battle_audio.rocket_impact = load("res://assets/audio/rocket_impact.wav")
	game.battle_audio.rocket_fire = load("res://assets/audio/rocket_fire.wav")
	game._battle_sound("rocket", "fire")
	var ok = game.battle_voices[0].playing
	await create_timer(0.08).timeout
	game._battle_sound("rocket", "impact")
	ok = ok and game.battle_voices[4].playing and game.battle_audio_events.size() == 2
	await create_timer(0.09).timeout
	game.battle_paused = true
	game._sync_battle_audio()
	ok = ok and game.battle_voices[4].stream_paused
	await create_timer(0.09).timeout
	game.muted = true
	game._sync_battle_audio()
	for player in game.battle_voices:
		ok = ok and not player.playing
	game.muted = false
	game._sync_battle_audio()
	game._stop_battle_audio()
	var drain = "--drain" in OS.get_cmdline_user_args()
	if drain:
		await create_timer(0.10).timeout
	print("AUDIO_EXIT41 ", ok, " ", AudioServer.get_driver_name(), " drain=", drain)
	game.free()
	quit(0 if ok else 1)
