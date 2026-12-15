extends CanvasLayer

const INK = Color("101b1df5")
const CREAM = Color("f6efdb")
const HONEY = Color("e4bf80")
const MINT = Color("d9cdb5")
const EDGE = Color("ad935e80")
const PALE = Color("e9daa9")
const DANGER = Color("ffac8c")
const Emblem = preload("res://interface/emblem.gd")
var serif := SystemFont.new()
var body := SystemFont.new()
var timber = preload("res://interface/timber.gd").new()
var theme := Theme.new()
var app
var book
var prefs := {"sound":true,"quality":true,"speed":1.0,"swap":false,"layout":0,"language":"de",
	"size":1,"motion":true,"contrast":false,"goals":true,"tips":true,"compact":false,
	"music":80,"fx":85,"menu_fx":65,"wind":80,"shake":true,"slots":[]}

func t(key:String,params:Dictionary={})->String:
	return book.t(key,params)

func setup_theme():
	serif.font_names = PackedStringArray(["Georgia","Cambria","DejaVu Serif"])
	body.font_names = PackedStringArray(["Segoe UI","Noto Sans","DejaVu Sans"])
	theme.default_font = body
	theme.default_font_size = 18
	for kind in ["Button","OptionButton","LineEdit"]:
		theme.set_stylebox("normal",kind,wood("key",8))
		theme.set_stylebox("focus",kind,focus_style())
		theme.set_color("font_color",kind,CREAM)
	theme.set_stylebox("panel","PopupMenu",wood("oak",10))
	theme.set_stylebox("hover","PopupMenu",wood("lit",5))
	theme.set_color("font_color","PopupMenu",CREAM)
	theme.set_color("font_hover_color","PopupMenu",HONEY)
	theme.set_stylebox("slider","HSlider",box(Color("241508"),EDGE,3))
	theme.set_stylebox("panel","TooltipPanel",wood("oak",13))
	theme.set_color("font_color","TooltipLabel",CREAM)
	for state in ["grabber_area","grabber_area_highlight"]:
		theme.set_stylebox(state,"HSlider",box(HONEY,Color.TRANSPARENT,2))

func box(color:Color,edge:=Color.TRANSPARENT,margin:=0)->StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(2)
	s.set_border_width_all(1 if edge.a>0 else 0)
	s.border_color = edge
	s.set_content_margin_all(margin)
	return s

func focus_style():
	var s := box(Color.TRANSPARENT,PALE)
	s.set_border_width_all(2)
	return s

func veil(parent,mode:=0):
	var shade := ColorRect.new()
	parent.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://interface/veil.gdshader")
	m.set_shader_parameter("mode",mode)
	m.set_shader_parameter("solid",1. if prefs.contrast else 0.)
	shade.material = m
	return shade

func wood(kind:String,margin:=0)->StyleBoxTexture:
	return timber.style(kind,margin,prefs.contrast)

func panel(parent,margin:=12,kind:="oak"):
	var node := PanelContainer.new()
	parent.add_child(node)
	node.add_theme_stylebox_override("panel",wood(kind,margin))
	return node

func stack(parent,row:=false,gap:=8):
	var node = HBoxContainer.new() if row else VBoxContainer.new()
	parent.add_child(node)
	node.add_theme_constant_override("separation",gap)
	node.alignment = BoxContainer.ALIGNMENT_CENTER
	return node

func spacer(parent,width:=0,height:=0):
	var gap := Control.new()
	parent.add_child(gap)
	gap.custom_minimum_size = Vector2(width,height)
	if width==0 and height==0:
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap

func label(parent,line:String,px:=19,color:=CREAM)->Label:
	var node := Label.new()
	parent.add_child(node)
	node.text = line
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",px)
	node.add_theme_color_override("font_color",color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func heading(parent,line:String,px:=32,color:=CREAM):
	var node = label(parent,line,px,color)
	node.add_theme_font_override("font",serif)
	return node

func left(l:Label)->Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l

func paragraph(parent,line:String,width:int,px:=17,color:=MINT):
	var node = left(label(parent,line,px,color))
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.custom_minimum_size.x = width
	return node

func caps(parent,line:String,px:=13,color:=HONEY,tracking:=2):
	var node = label(parent,line.to_upper(),px,color)
	var font := FontVariation.new()
	font.base_font = body
	font.spacing_glyph = tracking
	node.add_theme_font_override("font",font)
	return node

func icon(parent,key:String,extent:=28,color:=HONEY):
	var node := Emblem.new()
	key = book.groups.get(key,book.actions.get(key,{})).get("glyph",key)
	node.setup(key,extent,color)
	parent.add_child(node)
	return node

func rule(parent,width:=0):
	var line = icon(parent,"rule",15,EDGE)
	line.size_flags_horizontal = Control.SIZE_FILL
	line.custom_minimum_size.x = width
	return line

func button(parent,line:String,call:Callable,active:=false,width:=0,px:=18):
	var node = Button.new()
	return prepare(parent,node,line,call,active,width,px)

func prepare(parent,node:Button,line:String,call:Callable,active:bool,width:int,px:int):
	parent.add_child(node)
	node.text = line
	node.add_theme_font_size_override("font_size",px)
	node.custom_minimum_size = Vector2(width,42)
	node.focus_mode = Control.FOCUS_ALL
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_color_override("font_disabled_color",Color("95a5a1"))
	node.add_theme_color_override("font_hover_color",CREAM)
	node.add_theme_color_override("font_focus_color",CREAM)
	node.add_theme_color_override("font_pressed_color",HONEY)
	highlight(node,active)
	node.pressed.connect(func():
		if not node.has_meta("preview"):
			app.sound("menu")
		call.call())
	return node

func highlight(b:Button,on:bool):
	timber.mount(b,"selected" if on else "carved",prefs.contrast,6)
	b.add_theme_color_override("font_color",PALE if on else CREAM)
	b.add_theme_color_override("font_focus_color",CREAM)

func bare(b:Button):
	timber.mount(b,"key",prefs.contrast)

func tile(parent,key:String,line:String,call:Callable,width:int,height:int,extent:=26,px:=16,vertical:=false,roomy:=false):
	var node = preload("res://interface/tile.gd").new()
	prepare(parent,node,"",call,false,width,px)
	node.custom_minimum_size.y = height
	node.setup(self,key,line,vertical,extent,px,roomy)
	return node

func row_button(parent,key:String,line:String,call:Callable,selected:=false,width:=260):
	var node = tile(parent,key,line,call,width,49,26,18,false,true)
	node.set_active(selected)
	return node

# A floating caption sizes itself around text, expanding towards the safe area.
func plaque(parent,x:float,y:float,alignment:=.5,px:=16):
	var node = label(parent,"",px,CREAM)
	node.add_theme_font_override("font",body)
	node.add_theme_stylebox_override("normal",wood("key",7))
	node.anchor_left = alignment
	node.anchor_right = alignment
	node.offset_left = x
	node.offset_right = x
	node.offset_top = y
	node.offset_bottom = y
	node.grow_horizontal = Control.GROW_DIRECTION_BOTH if alignment==.5 else Control.GROW_DIRECTION_BEGIN
	node.resized.connect(func():node.position.x = (parent.size.x-node.size.x)*alignment+x)
	return node

func meter(parent,key:String,amount:float,color:Color):
	var group = stack(parent,false,4)
	var line = stack(group,true,4)
	label(line,t(key),15,MINT)
	spacer(line)
	var value = label(line,str(int(amount)),16)
	var gauge := ProgressBar.new()
	group.add_child(gauge)
	gauge.custom_minimum_size = Vector2(158,7)
	gauge.show_percentage = false
	gauge.add_theme_stylebox_override("background",box(Color("130b08"),EDGE))
	gauge.add_theme_stylebox_override("fill",box(color))
	gauge.value = amount
	return [value,gauge]

func appear(control:Control,offset:=10):
	if not prefs.motion:
		return
	control.modulate.a = 0.
	var final_pos := control.position
	control.position.y += offset
	var tween := control.create_tween().set_parallel()
	tween.tween_property(control,"modulate:a",1.,.18)
	if offset!=0:
		tween.tween_property(control,"position",final_pos,.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
