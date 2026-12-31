extends SceneTree

func _initialize():
	run.call_deferred()

func shot(name):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+name+".png")

func run():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.quiet = true
	scene.b.level=1
	scene.b.stage=0
	scene.b.coins=0
	scene.b.partner=-1
	scene.b.collected=0
	scene.b.begin()
	await shot("start")
	scene.mode="guide"
	scene.queue_redraw()
	await shot("guide")
	scene.mode="play"
	scene.b.stage=1
	scene.queue_redraw()
	await shot("gate")
	scene.b.stage=2
	scene.b.unlocked=2
	scene.b.wave=2
	scene.b.partner=1
	scene.b.collected=7
	scene.b.spawn()
	scene.b.hero.x=scene.W*0.55
	scene.b.act("flare",0)
	scene.b.cooldown["flare"]=2.6
	for i in 8:
		scene.b.tick(1.0/60,1,true)
	scene.queue_redraw()
	await shot("action")
	scene.mode="pause"
	scene.queue_redraw()
	await shot("pause")
	scene.queue_free()
	await process_frame
	quit()
