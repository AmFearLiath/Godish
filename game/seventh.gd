extends RefCounted

# The seventh seat is an island decision. A voyage or dinner may be
# completed by either player. Only the host can commit common stores.
const ORDERS = ["seat.send","seat.toggle"]

static func initial()->Dictionary:
	return {phase="free",enabled=false,used=false}

func valid(s,book)->bool:
	var v = s.get("seat")
	if not v is Dictionary or v.get("phase") not in ["free","sent","guest","ready"] or not v.get("enabled") is bool or not v.get("used") is bool:
		return false
	if (v.phase=="free" and s.folk.size()>book.founders) or (v.phase=="sent" and s.folk.size()!=book.founders) or (v.phase in ["guest","ready"] and s.folk.size()<=book.founders):
		return false
	if v.phase!="ready" and (v.enabled or v.used):
		return false
	if v.phase=="free":
		return true
	if s.coast.settled<3 or s.post.index<1 or s.life.people.slice(0,book.founders).filter(func(p):return p.ate>0).size()<4:
		return false
	if v.phase=="sent":
		return true
	return s.watch.won>0 and (v.phase!="ready" or s.life.people[book.founders].ate>0)

func goal(sim)->String:
	var s = sim.s
	if s.coast.settled<3:
		return "locked"
	match s.seat.phase:
		"sent": return "seat.voyage"
		"guest": return "seat.supper" if "core:invite" in s.players.host.known else "seat.wait"
		"ready": return "seat.on" if s.seat.enabled else "seat.off"
	if s.folk.size()<sim.book.founders:
		return sim.settlers.goal(sim)
	if sim.village.guests(s)<4:
		return "seat.table"
	if s.post.index<1:
		return "seat.mail"
	if s.watch.mode=="active":
		return "coast.sailing"
	return "seat.ask"

func order(sim,actor:String,id:String)->String:
	if actor!="host":
		return "denied"
	var v = sim.s.seat
	if id=="seat.send" and goal(sim)=="seat.ask":
		v.phase = "sent"
	elif id=="seat.toggle" and v.phase=="ready":
		v.enabled = not v.enabled
	else:
		return "locked"
	sim.event(id,sim.coast.SITES[2],actor,v.enabled)
	return ""

func welcome(sim,port:Vector2):
	var s = sim.s
	if s.seat.phase!="sent":
		return
	s.seat.phase = "guest"
	var landing = sim.land.safe(port-port.normalized()*2.4)
	if sim.land.grid.get_id_path(sim.land.cell(landing),sim.land.cell(Vector2.ZERO)).is_empty():
		landing = sim.land.safe(Vector2.ZERO)
	var m = sim.resident(s.folk.size(),landing)
	m.hunger = 25.
	m.energy = 86.
	m.state = "wave"
	m.wait = 4.
	for actor in s.players:
		m.links[actor] = sim.belief.bond()
		m.links[actor].b = 9.
	s.folk.append(m)
	s.life.people.append(sim.village.person())
	for actor in s.players:
		sim.belief.review(actor)
	sim.event("seat.arrive",m.p)

func dinner(sim,guest:int,mode:String,p:Vector2):
	if sim.s.seat.phase!="guest" or guest!=sim.book.founders:
		return
	if mode=="levy":
		sim.event("seat.refuse",p)
		return
	sim.s.seat.phase = "ready"
	sim.event("seat.learn",p)

func tend(sim):
	var w = sim.s.watch
	var v = sim.s.seat
	if not v.enabled or v.used or w.fuel>sim.watch.rules.burn*.2 or w.course.is_empty():
		return
	if sim.watch.order(sim,"host","watch.logs",true)=="":
		v.used = true
		sim.event("seat.fire",sim.watch.tower(sim).p)
