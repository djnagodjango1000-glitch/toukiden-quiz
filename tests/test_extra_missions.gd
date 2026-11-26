extends SceneTree

const Battle = preload("res://scripts/battle.gd")
const SaveStore = preload("res://scripts/save_store.gd")
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)

func _initialize() -> void:
	var data := {}
	for name in ["balance", "mitama", "oni", "missions", "effects", "questions", "challenges"]:
		data[name] = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + name + ".json"))
	var ids := []
	for mission in data.missions:
		check(not mission.id in ids, "任務IDが一意")
		ids.append(mission.id)
		for wave in mission.waves:
			check(not wave.is_empty() and wave.size()<=2, "敵の数が表示範囲内")
			for enemy_id in wave:
				check(data.oni.any(func(enemy): return enemy.id==enemy_id), "出現する鬼が存在")
	for index in range(6,11):
		var id := "trial%02d" % index
		var mission: Dictionary = data.missions.filter(func(m): return m.id==id)[0]
		var previous: Dictionary = data.missions.filter(func(m): return m.id=="trial%02d" % (index-1))[0]
		check(id in previous.unlocks, "直前の任務から解放")
		check(mission.provisional and data.challenges.has(id), "創作任務と挑戦目標")
		var party: Array = data.mitama.slice(0,4).duplicate(true)
		for member in party:
			member.hp = 1500
			member.attack = 500
		var battle := Battle.new()
		battle.setup(party,mission,data.oni,data.balance,index,data.effects.definitions)
		var turns := 0
		while battle.status=="scrolls" and turns<100:
			var question: Dictionary = data.questions[0].duplicate(true)
			question.difficulty = 3
			battle.begin_question(question,0)
			battle.resolve_answer(int(question.answer),5000)
			turns += 1
		check(battle.status=="won", "新しい連戦を最後まで討伐")
		var store := SaveStore.new()
		var state := store.reward(store.initial(),mission,"test-"+id)
		check(id in state.cleared and state.haku==mission.rewards.haku, "任務結果と報酬")
	print("EXTRA MISSIONS: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
