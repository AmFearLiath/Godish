extends SceneTree
# Manufacture the nine-slice stock. All measurements are in logical UI pixels.
const OUT = "res://interface/wood/"
const SCALE = 2
var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()

func _initialize():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	rng.seed = 1326
	noise.seed = 5098
	noise.frequency = 1.
	for style in ["hall","oak","plaque","inset","key","carved","lit","pressed","selected","disabled"]:
		craft(style)
	quit()

func craft(kind:String):
	var large := kind=="hall"
	var medium := kind in ["oak","plaque","inset"]
	var slot := kind=="key"
	var w := 342 if large else (282 if medium else (52 if slot else 172))
	var h := 226 if large else (95 if medium else (58 if slot else 46))
	var im := Image.create_empty(w*SCALE,h*SCALE,false,Image.FORMAT_RGBA8)
	var rim := 14 if large else (8 if medium else 4)
	var colours := {"hall":"311f17","oak":"38251b","plaque":"40291b","inset":"211914",
		"key":"33251c","carved":"523421","lit":"774e29","pressed":"2e2119","selected":"783425","disabled":"27231e"}
	var base := Color(colours[kind])
	var shift := rng.randf()*52.
	for j in h*SCALE:
		for i in w*SCALE:
			var x := (i+.5)/SCALE
			var y := (j+.5)/SCALE
			var a := minf(x,w-x)
			var b := minf(y,h-y)
			var cut := rim*.81
			var d := minf(minf(a,b),(a+b-cut)*.7071)
			if d<0.:
				continue
			var u := x if a>rim or a>b else y
			var v := y if a>rim or a>b else x
			var warp := noise.get_noise_2d(u*.009+shift,v*.039)*2.65
			var grain := v+warp+sin(.037*u+.16*v)*.66
			var pore := noise.get_noise_2d(u*.057+shift,grain*.92)
			var fibre := noise.get_noise_2d(u*.014,grain*.32+shift)
			var knot := Vector2(fposmod(u+shift,135.)-66.,(fposmod(v+shift,66.)-29.)*3.1)
			var k := maxf(0.,1.-knot.length()*.041)
			var streak := sin(grain*3.4+fibre*2.7+6.*k)
			var tone := .94+.23*fibre+.32*pore+.069*streak+k*.24*sin(knot.length()*1.28)+rng.randf_range(-.076,.076)
			if d>rim:
				tone *= .69+.31*smoothstep(rim,rim+8,d)
				if kind in ["hall","inset"]:
					tone *= .79
			var c := base
			if large and d>rim:
				var join := fposmod(y+8.,58.)
				if join<1.6:
					tone *= .42
				elif join<2.6:
					tone *= 1.53
			if d<rim:
				var light := (y<h*.5 if b<a else x<w*.5)
				c = Color("825535") if medium or large else base*1.35
				if d<1.:
					c = Color("100c09")
				elif d<1.8:
					c = Color("dba568") if light else Color("624026")
				elif d>rim-1.:
					c = Color("1b110d")
				elif d>rim-2. and rim>5:
					c = Color("d59654") if not light else Color("5b3820")
				elif d>rim*.43 and d<rim*.55 and rim>6:
					c = Color("4a2d18")
				elif not light:
					c *= .73
				if kind in ["lit","selected"] and d>=1. and d<2.5:
					c = Color("ffcd74")
			c *= tone
			c.a = 1.
			im.set_pixel(i,j,c)
	var svg := "<svg xmlns='http://www.w3.org/2000/svg' width='%d' height='%d'>"%[w,h]
	svg += """<defs>
	<linearGradient id='g' x1='0' y1='0' x2='1' y2='.65'>
	<stop stop-color='#57331c'/><stop offset='.22' stop-color='#ecbb74'/><stop offset='.44' stop-color='#8c5c32'/><stop offset='.72' stop-color='#e4b571'/><stop offset='1' stop-color='#593921'/></linearGradient>
	<radialGradient id='r' cx='.31' cy='.26' r='.78'><stop stop-color='#ffdf95'/><stop offset='.6' stop-color='#ab7131'/><stop offset='1' stop-color='#462515'/></radialGradient></defs>"""
	for xx in [0,w]:
		for yy in [0,h]:
			svg += "<g transform='translate(%d,%d) scale(%d,%d)'>" % [xx,yy,1 if xx==0 else -1,1 if yy==0 else -1]
			if large or medium:
				var scale := .96 if large else .54
				svg += "<g transform='scale(%s)'>"%scale
				svg += """<path d='M1 14 L14 1 H51 L43 6 48 10 38 14 31 11 22 17 17 22 11 31 14 38 10 48 6 43 1 51Z' fill='url(#g)' stroke='#190e08' stroke-width='1.5'/>
				<path d='M4 35V16L16 4H35L42 9 32 10 20 7 7 20 10 32 9 42Z' fill='#382419'/>
				<path d='M7 39V19L19 7H39M11 27L27 11 34 8M9 33L16 23 23 16 33 9' fill='none' stroke='#dbac67' stroke-width='1.35'/>
				<path d='M8 16L16 8 20 14 14 20Z' fill='#503018' stroke='#f8c578' stroke-width='.85'/>
				<circle cx='14' cy='14' r='3.9' fill='url(#r)' stroke='#291709'/>
				<circle cx='37' cy='7' r='2.3' fill='url(#r)' stroke='#33190f'/>
				<circle cx='7' cy='37' r='2.3' fill='url(#r)' stroke='#33190f'/></g>"""
			else:
				svg += """<path d='M1 5L5 1H14L9 4 5 5 4 9 1 13Z' fill='url(#g)' stroke='#29170d' stroke-width='.7'/>
				<circle cx='4' cy='4' r='1.75' fill='url(#r)' stroke='#29170d' stroke-width='.6'/>"""
			svg += "</g>"
	svg += "</svg>"
	var trim := Image.new()
	assert(trim.load_svg_from_string(svg,SCALE)==OK)
	im.blend_rect(trim,Rect2i(Vector2i.ZERO,trim.get_size()),Vector2i.ZERO)
	im.resize(w,h,Image.INTERPOLATE_LANCZOS)
	print(kind," ",im.save_png(OUT+kind+".png"))
