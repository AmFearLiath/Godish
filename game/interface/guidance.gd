extends RefCounted

# Read the same prerequisites as construction, kitchens and the atlas. These
# hints never reserve resources or advance a quest on behalf of the player.
static func wood(sim,label:String,cost:int)->String:
	var harvest:bool = "core:harvest" in sim.s.players.host.known and sim.bundle().is_empty()
	return sim.book.t("guide.harvest" if harvest else "guide.wood",{name=label,n=cost-int(sim.s.wood)})

static func build(sim,id:String,hint:String)->String:
	var label = sim.book.t(id)
	if sim.s.houses.any(func(b):return b.plan==id and b.progress<1.):
		return sim.book.t("guide.work",{name=label})
	var cost := int(sim.effective(sim.book.actions[id]).cost)
	if sim.s.wood<cost:
		return wood(sim,label,cost)
	return sim.book.t(hint,{n=cost})

static func meal(sim)->String:
	var homes = sim.village.homes(sim.s)
	if homes.is_empty():
		return build(sim,"core:hut","goal1")
	var status := ""
	for b in homes:
		if not b.has("kitchen"):
			continue
		var k = b.kitchen
		if not k.job.is_empty():
			return sim.book.t("guide.cooking",{a=sim.book.names[k.job.chef],b=sim.book.names[k.job.guest]})
		status = k.status
	if status in ["food","busy","path","full"]:
		return sim.book.t("life."+status)
	if status!="":
		return sim.book.t("guide.ready")
	if sim.village.known(sim.s)<2:
		return sim.book.t("town.familiar")
	if sim.s.wood<sim.cfg.kitchen:
		return wood(sim,sim.book.t("guide.kitchen"),sim.cfg.kitchen)
	return sim.book.t("guide.meal",{n=int(sim.cfg.kitchen)})

static func sailing(sim,ready:String)->String:
	var s = sim.s
	if not sim.craft.has(s,sim.watch.TOWER):
		return build(sim,sim.watch.TOWER,"guide.beacon")
	var chapter = sim.watch.chapter(s.watch)
	if s.built<chapter.built:
		return build(sim,"core:hut","goal1")
	if s.shards<chapter.shards:
		return sim.book.t("guide.shards",{n=s.shards,total=int(chapter.shards)})
	if s.post.index<chapter.post:
		return sim.book.t("seat.mail")
	return sim.book.t(ready)

static func island(sim)->String:
	var s = sim.s
	var book = sim.book
	if s.coast.settled<s.coast.opened:
		return book.t("coast.goal"+str(s.coast.settled))
	if s.seat.phase=="sent":
		return sailing(sim,"seat.voyage")
	if s.seat.phase=="guest":
		return book.t(sim.hearth.goal(sim))
	if not s.watch.won and sim.watch.tower(sim):
		return sailing(sim,"watch.ready")
	if not s.life.meals:
		return meal(sim)
	if not s.watch.won:
		if sim.settlers.goal(sim)=="town.room":
			return build(sim,"core:hut","town.room")
		if not sim.craft.has(s,"core:mill"):
			return build(sim,"core:mill","goal2")
		return sailing(sim,"watch.ready")
	if not s.town.eggs:
		var step = sim.settlers.farm_goal(sim)
		match step:
			"town.trough": return build(sim,"core:trough",step)
			"town.coop": return build(sim,"core:coop",step)
			"town.chart": return sailing(sim,step)
		return book.t(step)
	var reason = sim.settlers.goal(sim)
	if reason=="town.room":
		return build(sim,"core:hut","town.room")
	if s.coast.settled<3:
		var i = s.coast.opened
		var gate = sim.coast.gate(sim,i)
		if gate=="poor":
			return wood(sim,book.t("guide.coast"),sim.coast.COST[i])
		return book.t(gate if gate!="" else "guide.expand")
	if s.seat.phase=="free":
		return book.t(sim.hearth.goal(sim))
	if reason=="town.sea":
		if not sim.watch.available(sim) or not sim.craft.has(s,sim.watch.TOWER):
			return sailing(sim,"town.sea")
	return sim.settlers.report(sim)
