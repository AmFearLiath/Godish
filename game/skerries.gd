extends MeshInstance3D
# Curved, layered ridges beyond the sailing area. Share a single draw call.
func build():
	var noise := FastNoiseLite.new()
	noise.seed = 713
	noise.frequency = .054
	noise.fractal_octaves = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in 2:
		var radius := 104.+band*69.
		var count := 1104
		for i in count:
			for z in 13:
				for offset:Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
					var u := TAU*(i+offset.x)/count
					var t := (z+offset.y)/13.
					var p := Vector2.RIGHT.rotated(u)*(radius+(t-.5)*53.)
					var spine := Vector2.RIGHT.rotated(u)*radius
					var peak := noise.get_noise_2dv(spine*.34)+.42*noise.get_noise_2dv(spine)
					var detail := noise.get_noise_2dv(p*1.52)
					var grit := noise.get_noise_2dv(p*3.2)
					var profile := pow(maxf(0.,sin(PI*t)),.77)
					var h := (2.9+band*3.7+peak*17.+detail*7.+grit*3.)*profile-3.
					h += (snappedf(h,1.8)-h)*.31
					p += Vector2(detail*.96,grit*.58)+Vector2(-.24,.14)*h
					var stone := Color("21383c").lerp(Color("8a939b"),clampf(band*.31+detail*.48+.22*grit+h*.022,0.,1.))
					if h>12.+detail*5.:
						stone = stone.lerp(Color("c5d5db"),.5)
					tool.set_color(stone)
					tool.add_vertex(Vector3(p.x,h,p.y))
	tool.index()
	tool.generate_normals(true)
	mesh = tool.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
