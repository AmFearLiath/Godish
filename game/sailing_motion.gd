extends RefCounted

# Sample a single delayed pose for hull, wake and tracking camera.
var start := Vector2.ZERO
var end := Vector2.ZERO
var point := Vector2.ZERO
var heading := 0.
var age := 1.
var ready := false
var wake := 0.

func sample(w,dt:float,rate:float):
	if w.mode=="idle":
		ready = false
	if not ready or end.distance_to(w.ship)>2.:
		ready = true
		point = w.ship
		end = point
		start = point
		heading = w.angle
		age = 1.
	elif end!=w.ship:
		start = point
		end = w.ship
		age = 0.
	age = minf(1.,age+dt*rate*10.)
	point = start.lerp(end,age)
	heading = lerp_angle(heading,w.angle,1.-exp(-dt*rate*8.))
	wake = move_toward(wake,clampf(w.velocity/2.,0.,1.) if w.mode=="active" else 0.,dt*2.)
