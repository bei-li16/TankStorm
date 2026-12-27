extends SceneTree

func _initialize():
	var game = load("res://scripts/game.gd").new()
	game.sprite_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites.json"))
	game.battle_sprite_meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/battle-sprites.json"))
	if not game.has_method("_asset") or not game.has_method("_expand_enemies"):
		printerr("Missing lazy texture cache or enemy profile expansion")
		quit(1)
		return
	var pack = {"enemyProfiles":[{"unitId":"tank_t2","hp":101}],"stages":[{"enemy":{"army":[[0,1,12,1212],[0,3,8,808]]}}],"dungeons":[]}
	game._expand_enemies(pack)
	var rows = pack.stages[0].enemy.army
	if rows[0].slot!=1 or rows[0].count!=12 or rows[1].totalHp!=808 or rows[0].hp!=101 or pack.has("enemyProfiles"):
		quit(2)
		return
	if game._asset("resources") == null or game.textures.has("worldmap"):
		quit(3)
		return
	for name in ["base","worldmap","district_command","district_resources","district_industry","tank","emblem","battle_edges","combat_fx","destruction_fx","ground_fortress","ground_industrial","ground_proving","ground_oilfield","battle_terrain"]:
		if not game._asset(name): quit(4); return
	for cls in game.CLASSES:
		for t in [6,7]:
			var core = game._asset(game._core_texture(cls+"_core"+str(t)))
			if not core or (core is AtlasTexture and not core.atlas): quit(5); return
	for data in game.battle_sprite_meta.values():
		if not game._asset(data.atlas): quit(6); return
	for cls in game.CLASSES:
		for phase in ["fire", "impact"]:
			if not _check_sound(cls+"_"+phase): quit(7); return
	if not _check_sound("vehicle_destroyed"): quit(8); return
	print("RENDER41_PASS ",game.textures.size())
	game.free()
	quit(0)

func _check_sound(key: String) -> bool:
	var sound = load("res://assets/audio/" + key + ".wav")
	return sound is AudioStreamWAV and sound.get_length() > 0
