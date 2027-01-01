extends RefCounted
## Map coordinates are independent of screen size and the fixed menu bars.
const PLACES={
	"valley": Vector2(160,498),
	"gate": Vector2(320,258),
	"moon": Vector2(480,498),
	"spring": Vector2(640,258),
	"snow": Vector2(800,498),
	"summit": Vector2(960,258),
	"tide": Vector2(160,498),
	"kiln": Vector2(320,258),
	"peach": Vector2(480,498),
	"dunes": Vector2(640,258),
	"aurora": Vector2(800,498),
	"astral": Vector2(960,258),
	"void": Vector2(1280,258),
	"tower": Vector2(1120,498),
}
const ISLAND_SCALE=.84
const HOME=Vector2(720,375)
const MIN_ZOOM=.70
const MAX_ZOOM=2.2
const TAP_SLOP=12.0
var center=HOME
var zoom=1.0
var viewport=Rect2(0,100,1440,550)
var bounds=Rect2(HOME,Vector2.ZERO)
var fingers={}
var start:Vector2
var moved=false

func _init():
	for place in PLACES.values():
		bounds=bounds.expand(place)
	bounds=bounds.grow_individual(200,155,200,155)

func screen_point(place):
	return viewport.get_center()+(place-center)*zoom

func constrain():
	# Leave space to pull edge locations out from under the fixed controls.
	var room=((bounds.size-viewport.size/zoom)*.5).max(Vector2.ZERO)+Vector2(150,105)
	center=center.clamp(bounds.get_center()-room,bounds.get_center()+room)

func reset():
	zoom=1.0
	center=HOME

func zoom_at(point,factor):
	var offset=point-viewport.get_center()
	var next=clampf(zoom*factor,MIN_ZOOM,MAX_ZOOM)
	center+=offset/zoom-offset/next
	zoom=next
	constrain()
	moved=true

func reveal(scene):
	var place=PLACES[scene]
	if not viewport.grow(-120).has_point(screen_point(place)):
		center=place
		constrain()

func press(id,point):
	if fingers.is_empty():
		start=point
		moved=false
	else:
		moved=true
	if fingers.size()<2:
		fingers[id]=point

func drag(id,point):
	if not fingers.has(id):
		return
	var previous=fingers[id]
	if fingers.size()==2:
		var ids=fingers.keys()
		var other=fingers[ids[1] if ids[0]==id else ids[0]]
		center-=(point-previous)*.5/zoom
		zoom_at((point+other)*.5,maxf(8,point.distance_to(other))/maxf(8,previous.distance_to(other)))
	elif moved or point.distance_to(start)>TAP_SLOP:
		center-=(point-previous)/zoom
		moved=true
		constrain()
	else:
		return
	fingers[id]=point

func release(id,point):
	return fingers.erase(id) and not moved and point.distance_to(start)<=TAP_SLOP

func label_scale():
	return clampf(zoom,.86,1.2)

func contains(place,point):
	var delta=point-screen_point(place)
	var z=zoom*ISLAND_SCALE
	var label=(delta-Vector2(0,98*z))/label_scale()
	if absf(label.x)<=95 and absf(label.y)<=38:
		return true
	var local=delta/z
	return (local/Vector2(170,104)).length_squared()<=1 or (absf(local.x)<114 and local.y>=-140 and local.y<=0)
