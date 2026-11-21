extends SceneTree

const SAVE_PATH := "user://offline-restart-check.json"
var app
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("OFFLINE UI FAIL: ",message)

func open_app() -> void:
	app = load("res://main.tscn").instantiate()
	app.store.base_path = SAVE_PATH
	root.add_child(app)

func press(text: String, exact: bool = true) -> bool:
	for candidate in app.content.find_children("*","Button",true,false):
		if (candidate.text == text if exact else candidate.text.begins_with(text)) and not candidate.disabled:
			candidate.pressed.emit()
			return true
	check(false,"ボタンを押せること: " + text)
	return false

func start_first_mission() -> bool:
	return press("里へ") and press("任務 ── 領域を選ぶ") and press("仮の領域へ") and press("仮任務一",false) and press("出陣")

func close_app() -> void:
	app.music.configure({"bgm_muted":true})
	app.queue_free()
	await process_frame
	app = null

func run() -> void:
	# このファイルはテスト専用のユーザーディレクトリ内で使う。
	if FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_PATH+".bak"):
		printerr("Pass a new XDG_DATA_HOME directory for each offline smoke test.")
		quit(1)
		return
	open_app()
	check(app.screen=="title" and app.save.haku==0,"データがない状態からタイトルまで起動")
	if not start_first_mission():
		await close_app()
		quit(1)
		return
	check(app.save.energy==27 and app.save.mission_energy_hold==3,"出陣時に行動力を記録")
	await close_app()
	open_app()
	check(app.save.energy==30 and not app.save.has("mission_energy_hold"),"中断後の初回起動で行動力を自動復元")
	if not start_first_mission():
		await close_app()
		quit(1)
		return
	while app.screen=="battle" and app.model.answered<8:
		var offered: Dictionary=app.offered_scrolls[0]
		if not press("%s　%s　予想" % [["初級","中級","上級"][int(offered.difficulty)-1],offered.genre],false):
			break
		while app.busy: await process_frame
		if not press("%d．" % (int(offered.answer)+1),false): break
		while app.busy: await process_frame
	check(app.screen=="result" and app.model.status=="won","収録問題を選択して討伐")
	check(app.save.haku==170 and not app.save.has("mission_energy_hold"),"報酬と出陣の確定を同時に保存")
	await close_app()
	open_app()
	check(app.save.haku==170 and "trial01" in app.save.cleared,"再起動時に報酬と任務達成を復元")
	check(app.save.energy==27 and app.unlocked(app.data.missions[1]),"報酬の確定後は行動力を戻さず次の任務を解放")
	if start_first_mission():
		press("撤退して里へ（報酬なし）")
		check(app.screen=="home" and not app.save.has("mission_energy_hold"),"撤退で出陣を確定")
	await close_app()
	open_app()
	check(app.save.energy==24 and app.save.haku==170,"撤退後の再起動で重複処理なし")
	await close_app()
	print("OFFLINE UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
