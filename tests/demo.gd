extends SceneTree

class Playback extends "res://src/game.gd":
	func save_game():
		pass
	func _notification(what):
		if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
			mode="play"

var game
var count = 0
var stage = 0
var frame = 0
var intro = 0

func _initialize():
	start.call_deferred()

func start():
	game = Playback.new()
	root.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.set_physics_process(false)
	game.b = game.Battle.new()
	game.b.cue.connect(game.sound)
	game.b.settled.connect(game.finish)
	game.b.width=game.W
	game.quiet=false
	game.b.begin()

func _process(_d):
	if game==null:
		return false
	var b = game.b
	if intro<79:
		intro+=1
		game.mode="guide" if intro<79 else "play"
		game.queue_redraw()
		return false
	for i in 2:
		if b.ended:
			count+=1
			if count>78:
				if stage==0:
					stage=1
					b.stage=1
					b.level=3
					b.partner=1
				elif stage==1:
					stage=2
					b.stage=2
					b.level=5
					b.partner=2
				else:
					return true
				frame=0
				count=0
				game.mode="play"
				b.begin()
				if stage==2:
					b.wave=2
					b.spawn()
					b.ready=false
			continue
		frame+=1
		game.clock+=1.0/60
		if frame<46:
			continue
		if stage==1 and frame>347:
			stage=2
			b.stage=2
			b.level=5
			b.partner=2
			b.begin()
			b.wave=2
			b.spawn()
			b.ready=false
			frame=1
		var target=b.nearest()
		var dx=target.x-b.hero.x if target!=null else 0
		var axis=signf(dx) if absf(dx)>96 else 0.0
		game.joystick.x=axis*44
		if frame%15==0:
			b.act("flare",axis)
		if (stage==0 and frame==209) or (stage>0 and frame==153):
			b.act("call",axis)
		if target and absf(dx)<170 and target.kind==1 and b.jumps==0:
			b.act("leap",axis)
		b.tick(1.0/60,axis,true)
	game.queue_redraw()
	return false
