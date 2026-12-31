extends SceneTree
## Run headless for isolated disk tests, or with a display for UI screenshots.
var game
var failed=false

func _initialize():
	run.call_deferred()

func check(ok,description):
	if not ok:
		failed=true
		push_error(description)

func capture(file):
	if DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+file+".png")

func run():
	game=load("res://main.tscn").instantiate()
	var saves=game.saves
	var temp=DirAccess.create_temp("lingshou")
	if temp==null:
		push_error("Cannot create isolated save directory")
		quit(1)
		return
	saves.directory=temp.get_current_dir()
	root.add_child(game)
	var menu=game.title_menu
	check(game.mode=="title" and not menu.has_save,"starts on title")
	await capture("title")
	game.action("continue")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(menu.screen=="home" and not FileAccess.file_exists(saves.path(1)),"no implicit save")
	for n in range(1,7):
		game.action("new_game")
		game.action("save"+str(n))
		check(game.mode=="world" and game.active_slot==n and saves.read_slot(n).has("data"),"new slot "+str(n))
		check(game.b.coins==0 and game.b.team.size()==1 and game.b.tokens[4]==1,"fresh adventure")
		game.b.coins=100*n
		game.b.unlocked=n-1
		game.b.stage=n-1
		game.b.team[0].lv=n
		game.quiet=n==2
		game.action("help")
		game.action("title")
		check(game.active_slot==0 and menu.has_save,"save and return")
		if n==3:
			game.action("continue")
			await capture("title-slots")
			game.action("save4")
			check(game.mode=="title","empty slot cannot load")
			game.toggle_pause()
	game.action("new_game")
	game.action("save4")
	game.buttons["overwrite"]=game.area(748,456,276,76)
	game.pointer(0,game.pos(800,490)+Vector2(0,game.offset_y),true)
	check(game.mode=="title" and saves.read_slot(4).data.coins==400,"ignore accidental double tap")
	game.action("cancel")
	game.action("save2")
	await capture("title-confirm")
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(menu.screen=="overwrite" and saves.read_slot(2).data.coins==200,"overwrite pending")
	game.action("cancel")
	game.toggle_pause()
	game.action("continue")
	game.action("save2")
	check(game.b.coins==200 and game.quiet and game.b.stage==1,"cancel kept progress")
	game.toggle_pause()
	game.action("new_game")
	game.action("save2")
	game.action("overwrite")
	check(game.b.coins==0 and saves.read_slot(2).data.coins==0 and not game.quiet,"replace only chosen slot")
	game.toggle_pause()
	for n in [1,3,4,5,6]:
		game.action("continue")
		game.action("save"+str(n))
		check(game.b.coins==100*n and game.b.level==n,"independent slot "+str(n))
		game.toggle_pause()
	var previous=ConfigFile.new()
	var data=saves.read_slot(6).data
	data.team[0].erase("luck")
	data.stars=[3,2,1,1,2,0]
	data.claims=[0,1,2]
	previous.set_value("game","journey",data)
	previous.save(saves.path(6))
	game.action("continue")
	game.action("save6")
	var migrated=saves.read_slot(6).data
	check(migrated.team[0].luck==game.b.primary().luck and not migrated.has("stars") and not migrated.has("claims"),"immediate luck migration")
	check(game.b.completed(4) and not game.b.completed(5) and game.b.coins==600,"progress retained")
	game.action("lottery")
	game.action("draw_ten")
	game.action("draw_one")
	var balance=100+20*game.prizes.filter(func(d): return d.type=="coin").size()
	check(game.prizes.size()==10 and game.b.coins==balance and saves.read_slot(6).data==game.b.export_data(),"draw saved and repeated tap ignored")
	var drawn=game.b.export_data()
	game.action("skip")
	check(game.spin_until<=game.clock and drawn==game.b.export_data(),"skip keeps exact rewards")
	game.toggle_pause()
	game.toggle_pause()
	game.action("continue")
	game.action("save6")
	check(game.b.primary().luck==migrated.team[0].luck and game.b.coins==balance and saves.read_slot(5).data.coins==500,"luck persists, lottery isolated")
	game.toggle_pause()
	game.action("continue")
	game.action("save6")
	var item=game.b.give_item(0)
	var sale=game.b.sale_price(item)
	game.action("gear")
	game.action("sell"+str(item))
	game.action("sell_yes")
	game.toggle_pause()
	game.toggle_pause()
	game.action("continue")
	game.action("save6")
	check(game.b.coins==balance+sale and game.b.sale_price(item)==0 and game.b.catalog.has(0),"sale saved")
	game.action("tower")
	game.action("start")
	game.b.strike(game.b.foes[0],99999,true)
	var progress=game.b.primary().xp
	game.toggle_pause()
	game.action("world")
	game.toggle_pause()
	game.action("continue")
	game.action("save6")
	check(progress>0 and game.b.primary().xp==progress and game.b.stage==5 and not game.b.tower,"tower XP persists independently")
	game.toggle_pause()
	var old=ConfigFile.new()
	old.set_value("game","level",4)
	old.set_value("game","coins",87)
	old.save(saves.path(1))
	old.set_value("game","journey",{"team":[]})
	old.save(saves.path(3))
	menu.home()
	game.action("continue")
	game.action("save3")
	check(game.active_slot==0,"invalid save blocked")
	game.action("save1")
	check(game.b.coins==87 and game.b.level==4 and FileAccess.file_exists(saves.path(1)+".v02"),"legacy slot one")
	game.toggle_pause()
	var update=menu.updates
	update.version="0.9.0"
	var apk=update.RELEASES+"/download/v0.10.0/LingShou-0.10.0.apk"
	var release={"tag_name":"v0.10.0","assets":[{"name":"map.png"},{"name":"LingShou-0.10.0.apk","browser_download_url":apk}]}
	update.completed(HTTPRequest.RESULT_SUCCESS,200,[],JSON.stringify(release).to_utf8_buffer())
	check(update.link==apk,"numeric comparison and download")
	release.assets[1].browser_download_url="https://example.com/file.apk"
	update.evaluate(release)
	check(update.link==update.RELEASES+"/latest","untrusted link rejected")
	update.version="0.10.0"
	update.evaluate(release)
	check(update.link=="" and update.message=="已是最新版本","equal version")
	update.version="1.0.0"
	update.evaluate(release)
	check(update.link=="" and update.message.contains("暂无更新"),"no downgrade")
	update.completed(HTTPRequest.RESULT_TIMEOUT,0,[],PackedByteArray())
	check(not update.checking and update.message.contains("失败"),"failure state")
	if "--online" in OS.get_cmdline_user_args():
		update.version=ProjectSettings.get_setting("application/config/version")
		game.action("update")
		while update.checking:
			await process_frame
		print("GitHub: ",update.message)
		check(update.link!=update.RELEASES+"/latest","GitHub response")
		await capture("title-update")
		game.action("cancel")
		update.version="0.0.0"
		game.action("update")
		while update.checking:
			await process_frame
		check(update.link.ends_with(".apk"),"actual GitHub APK for a previous version")
		print("APK: ",update.link)
		await capture("title-download")
	# Headless runs can simulate all the taps in a single frame.
	for player in game.channels:
		player.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	await process_frame
	print("FAIL" if failed else "PASS")
	quit(int(failed))
