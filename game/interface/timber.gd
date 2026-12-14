extends RefCounted

# A skin is shared by every matching control. Treat cached resources as immutable.
const CUTS = {"hall":52,"oak":28,"plaque":28,"inset":28,"key":13,"carved":13,
	"lit":13,"pressed":13,"selected":13,"disabled":13}
var library := {}

func style(kind:String,margin:=0,contrast:=false)->StyleBoxTexture:
	var id := "%s/%d/%d"%[kind,margin,int(contrast)]
	if library.has(id):
		return library[id]
	var frame := StyleBoxTexture.new()
	frame.texture = load("res://interface/wood/"+kind+".png")
	frame.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	frame.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	frame.set_texture_margin_all(CUTS[kind])
	frame.set_content_margin_all(margin)
	if contrast and not kind in ["lit","selected"]:
		frame.modulate_color = Color(.62,.62,.62)
	library[id] = frame
	return frame

func mount(b:Button,kind:String,contrast:=false,margin:=0):
	for pair in [["normal",kind],["hover","lit"],["pressed","pressed"],["disabled","disabled"]]:
		b.add_theme_stylebox_override(pair[0],style(pair[1],margin,contrast))
