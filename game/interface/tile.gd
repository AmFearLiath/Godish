extends Button

# A single framed command. Used in the dock, catalogue, navigation and settings.
var glyph
var caption:Label
var style
var resting := "key"
var highlighted := false
var strip:BoxContainer

func setup(ui,symbol:String,word:String,vertical:bool,extent:int,px:int,roomy:bool):
	style = ui
	ui.bare(self)
	strip = ui.stack(self,not vertical,(-1 if vertical else (13 if roomy else 7)))
	strip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip.mouse_filter = MOUSE_FILTER_IGNORE
	if roomy:
		strip.offset_left = 14
		strip.offset_right = -14
	glyph = ui.icon(strip,symbol,extent)
	caption = ui.label(strip,word,px)
	caption.visible = word!=""
	if roomy:
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		caption.size_flags_horizontal = SIZE_EXPAND_FILL
		ui.icon(strip,"next",16)
	set_active(false)
	mouse_entered.connect(feedback.bind(true))
	mouse_exited.connect(feedback.bind(false))

func set_active(on:bool):
	highlighted = on
	add_theme_stylebox_override("normal",style.wood("selected" if on else resting))
	caption.add_theme_color_override("font_color",style.PALE if on else style.CREAM)

func set_locked(on:bool):
	if glyph.locked!=on:
		glyph.locked = on
		glyph.queue_redraw()
	caption.add_theme_color_override("font_color",style.MINT if on else (style.PALE if highlighted else style.CREAM))

var shine:Tween
func feedback(on:bool):
	if not style.prefs.motion:
		return
	if shine:
		shine.kill()
	shine = create_tween()
	shine.tween_property(glyph,"modulate",Color(1.23,1.18,1.1) if on else Color.WHITE,.12)
