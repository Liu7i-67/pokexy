extends SceneTree

# Offline specimen tour with an isolated collection. Does not unlock anything in a save.
const KINDS=[3,0,8,1,9,2,4,5,6,7,10,11,12,13,14,15,16,17,18,19]
var scene
var tick=0

func _initialize():
	start.call_deferred()

func start():
	scene=load("res://main.tscn").instantiate()
	scene.readonly=true
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.b.rng.seed=81
	for k in KINDS:
		if k!=3:
			scene.b.adopt(scene.b.individual(k))
	scene.action("dex")

func _process(_delta):
	if scene==null:
		return false
	var i=int(tick/138)
	if i>=KINDS.size():
		return true
	if tick%138==0:
		scene.action("kind"+str(KINDS[i]))
	if tick%138==23:
		scene.action("show")
	if tick%138==70:
		scene.action("combo")
	scene.clock+=1.0/30
	scene.queue_redraw()
	tick+=1
	return false
