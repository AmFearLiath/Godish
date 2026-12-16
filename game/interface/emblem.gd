extends Control

# Original line work in a 32 unit square. Shared by the dock, book and front end.
const STROKES = {
	"r":[[15,28,8,23,4,14,6,7,10,13,9,21],[17,28,24,23,28,14,26,7,22,13,23,21],[16,5,20,12,16,20,12,12,16,5]],
	"f":[[6,11,2,4,4,16,12,27,20,27,28,16,30,4,26,11,16,6,6,11],[9,14,13,17],[23,14,19,17],[16,22,16,26]],
	"lock":[[7,14,25,14,25,28,7,28,7,14],[10,14,10,9,12,5,16,4,20,5,22,9,22,14],[16,20,16,23]],
	"pin":[[16,3,27,16,16,29,5,16,16,3],[16,10,20,16,16,22,12,16,16,10]],
	"next":[[11,6,21,16,11,26]],
	"check":[[4,16,13,25,28,6]],
	"close":[[7,7,25,25],[25,7,7,25]],
	"back":[[14,6,4,16,14,26],[5,16,28,16]]
}
const ART = {
	"forest":preload("res://interface/art/forest.svg"),
	"rocks":preload("res://interface/art/rocks.svg"),
	"liftwild":preload("res://interface/art/liftwild.svg"),
	"harvest":preload("res://interface/art/harvest.svg"),
	"erasewild":preload("res://interface/art/erasewild.svg"),
	"flight":preload("res://interface/art/flight.svg"),
	"yard":preload("res://interface/art/yard.svg"),
	"herbs":preload("res://interface/art/herbs.svg"),
	"school":preload("res://interface/art/school.svg"),
	"garden":preload("res://interface/art/garden.svg"),
	"forge":preload("res://interface/art/forge.svg"),
	"baths":preload("res://interface/art/baths.svg"),
	"atlas":preload("res://interface/art/atlas.svg"),
	"bank":preload("res://interface/art/bank.svg"),
	"chorus":preload("res://interface/art/chorus.svg"),
	"ripen":preload("res://interface/art/ripen.svg"),
	"kitchen":preload("res://interface/art/kitchen.svg"),
	"trailway":preload("res://interface/art/trailway.svg"),
	"survey":preload("res://interface/art/survey.svg"),
	"steps":preload("res://interface/art/steps.svg"),
	"cobbles":preload("res://interface/art/cobbles.svg"),
	"graft":preload("res://interface/art/graft.svg"),
	"pip":preload("res://interface/art/pip.svg"),
	"seed":preload("res://interface/art/seed.svg"),
	"mask":preload("res://interface/art/mask.svg"),
	"trail":preload("res://interface/art/trail.svg"),
	"core:hand":preload("res://interface/art/hand.svg"),
	"core:hut":preload("res://interface/art/hut.svg"),
	"core:mill":preload("res://interface/art/mill.svg"),
	"core:shrine":preload("res://interface/art/shrine.svg"),
	"core:flat":preload("res://interface/art/flat.svg"),
	"core:feast":preload("res://interface/art/feast.svg"),
	"core:boo":preload("res://interface/art/boo.svg"),
	"vesper:vespers":preload("res://interface/art/vespers.svg"),
	"e":preload("res://interface/art/e.svg"),
	"wood":preload("res://interface/art/wood.svg"),
	"book":preload("res://interface/art/book.svg"),
	"watch:beacon":preload("res://interface/art/beacon.svg"),
	"watch:guide":preload("res://interface/art/guide.svg"),
	"watch:haven":preload("res://interface/art/haven.svg"),
	"pause":preload("res://interface/art/pause.svg"),
	"core:up":preload("res://interface/art/up.svg"),
	"core:down":preload("res://interface/art/down.svg")
}
var kind:String
var ink:Color
var weight:float
var locked := false

func setup(key:String,extent:float,color:Color):
	kind = key
	ink = color
	weight = 2.8 if key=="pause" else (2.1 if extent<24 else 1.65)
	custom_minimum_size = Vector2.ONE*extent
	size_flags_horizontal = SIZE_SHRINK_CENTER
	size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE

func stroke(list:Array,color:Color,width:float):
	var points := PackedVector2Array()
	for i in range(0,list.size(),2):
		points.append(Vector2(list[i],list[i+1]))
	draw_polyline(points,color,width,true)

func _draw():
	var factor := minf(size.x,size.y)/32.
	draw_set_transform(size*.5-Vector2.ONE*16*factor,0,Vector2.ONE*factor)
	if ART.has(kind):
		draw_texture_rect(ART[kind],Rect2(0,1,32,32),false,Color(0,0,0,.7))
		draw_texture_rect(ART[kind],Rect2(0,0,32,32),false,Color(.6,.56,.52) if locked else Color.WHITE)
	elif kind=="rule":
		var span := size.x*.5/factor
		draw_line(Vector2(16-span,16),Vector2(7,16),ink,1.3,true)
		draw_line(Vector2(25,16),Vector2(16+span,16),ink,1.3,true)
		stroke([10,16,16,10,22,16,16,22,10,16],ink,2.)
	elif kind in ["seal","b"]:
		if kind=="seal":
			for i in 32:
				var d := Vector2.RIGHT.rotated(TAU*i/32)
				draw_line(Vector2(16,16)+d*12.7,Vector2(16,16)+d*(15.9 if i%4==0 else 13.5),ink,.34,true)
			for r in [11.4,12.4]:
				draw_arc(Vector2(16,16),r,0,TAU,96,ink,.31,true)
			stroke([16,1,26,16,16,31,6,16,16,1],ink,.52)
		var w := .68 if kind=="seal" else 2.
		stroke([2,16,10,11,16,10,22,11,30,16,22,21,16,22,10,21,2,16],ink,w)
		draw_arc(Vector2(16,16),5.9,0,TAU,40,ink,w,true)
		stroke([16,11,18,16,16,21,14,16,16,11],ink,w)
	else:
		for path in STROKES.get(kind,STROKES.pin):
			stroke(path,ink,weight)
	if locked:
		draw_circle(Vector2(26,25),9,Color("112125"),true,-1,true)
		draw_set_transform(size*.5+Vector2(2,1)*factor,0,Vector2.ONE*factor*.49)
		for path in STROKES.lock:
			stroke(path,Color("dfc698"),3.2)
