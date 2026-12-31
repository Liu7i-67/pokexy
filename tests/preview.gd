extends SceneTree
var game
func _initialize():
	run.call_deferred()

func shot(screen,name=""):
	game.go(screen)
	game.until=0
	game.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+(name if name else screen)+".png")

func run():
	game=load("res://main.tscn").instantiate()
	game.readonly=true
	root.add_child(game)
	game.quiet=true
	game.set_physics_process(false)
	var b=game.b
	await shot("world")
	await shot("stage")
	b.stage=5
	await shot("stage","summit")
	b.stage=0
	game.action("seal")
	await shot("seal")
	game.action("contract")
	await shot("team")
	await shot("boon")
	await shot("moves")
	await shot("dex")
	await shot("help")
	await shot("stars")
	b.begin()
	await shot("play","start")
	b.act("flare",0)
	for i in 14:
		b.tick(1.0/60,1,true)
	await shot("play","action")
	await shot("pause")
	b.earned=b.complete(.9,31)
	await shot("win")
	await shot("gear")
	await shot("index")
	await shot("forge")
	b.adopt(b.individual(6))
	b.leader=2
	b.stage=4
	b.begin()
	b.wave=2
	b.spawn()
	b.ready=false
	await shot("play","snowfield")
	game.queue_free()
	await process_frame
	quit()
