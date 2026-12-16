extends RefCounted

# Decisions run on island time. A kitchen reserves one loose fruit and two
# available people. Nothing is teleported to the table.
const MODES = ["share","offer","levy","peace"]
const DUTY = ["life.fetch","life.bring","life.visit"]
const STORIES = ["meet","argue","share","offer","levy","peace","envy","witness","gloat","admire","lesson","friends","truce","feud"]
const LIMIT = 18

static func person()->Dictionary:
	return {ties={},next=0.,seen=0.,cooked=0,ate=0}

static func initial(n:int)->Dictionary:
	var people := []
	for i in n:
		people.append(person())
	return {invite={},announced=false,people=people,news=[],next=0.,meals=0,renown=0}

func homes(s)->Array:
	return s.houses.filter(func(b):return b.plan=="core:hut" and b.progress>=1.)

func known(s)->int:
	var count := 0
	for m in s.folk:
		if m.links.values().any(func(l):return l.b>0):
			count += 1
	return count

func guests(s)->int:
	return s.life.people.filter(func(p):return p.ate>0).size()

func learned(s,mode:String)->bool:
	match mode:
		"share": return true
		"offer","levy": return guests(s)>=3
		"peace": return s.life.meals>=5 and guests(s)>=4
	return false

func invite(sim,actor:String,chef,guest:int)->String:
	var s = sim.s
	if not chef is int or chef==guest or chef<0 or guest<0 or maxi(chef,guest)>=s.folk.size():
		return "life.pair"
	if not s.houses.any(func(b):return b.has("kitchen")):
		return "life.nohome"
	if actor!="host" and not s.life.invite.is_empty() and s.life.invite.actor!=actor:
		return "denied"
	s.life.invite = {chef=chef,guest=guest,until=s.time+90.,actor=actor}
	sim.event("life.invited",s.folk[guest].p,actor,{a=chef,b=guest})
	return ""

func order(sim,actor:String,cmd:String,id:int)->String:
	if actor!="host":
		return "denied"
	var s = sim.s
	for b in homes(s):
		if b.id!=id:
			continue
		if cmd=="life.open":
			if b.has("kitchen") or known(s)<2:
				return "locked"
			if s.wood<sim.cfg.kitchen:
				return "poor"
			s.wood -= sim.cfg.kitchen
			b.kitchen = {mode="share",due=s.time,job={},status="ready",meals=0}
			sim.adapt(actor,false)
			sim.event("life.open",b.p,actor)
			return ""
		var mode := cmd.trim_prefix("life.")
		if not b.has("kitchen") or mode not in MODES or not learned(s,mode):
			return "locked"
		b.kitchen.mode = mode
		sim.event("life.rule",b.p,actor,mode)
		return ""
	return "invalid"

func tie(s,a:int,b:int)->int:
	return s.life.people[a].ties.get(b,0)

func shift(s,a:int,b:int,value:int):
	s.life.people[a].ties[b] = clampi(tie(s,a,b)+value,-9,9)

func record(s,kind:String,a:int,b:int):
	s.life.news.push_front({kind=kind,a=a,b=b,time=s.time})
	if s.life.news.size()>LIMIT:
		s.life.news.pop_back()

func tell(book,entry)->String:
	var key:String = "life.news."+entry.kind
	var personal := key+"."+str(entry.b)
	return book.t(personal if book.words.has(personal) else key,{a=book.names[entry.a],b=book.names[entry.b]})

func witness(sim,m,actor:String,reason:String):
	if reason not in ["gift","poke","panic","lost","watch.shock","watch.calm","town.splash"]:
		return
	var s = sim.s
	var kind := reason in ["gift","watch.calm"]
	var changed := false
	for other in s.folk:
		var i:int = other.id
		var person = s.life.people[i]
		var distance:float = other.p.distance_to(m.p)
		if i==m.id or distance>sim.cfg.hearing or other.state=="sleep" or person.seen>s.time:
			continue
		var relation := tie(s,i,m.id)
		if relation==0:
			continue
		var reaction := ""
		var link = other.links[actor]
		if relation>0:
			reaction = "admire" if kind else "witness"
			var axis := "r" if kind else "f"
			link[axis] = minf(100.,link[axis]+(4. if i==2 else 2.))
		elif kind:
			reaction = "envy"
			link.f = minf(100.,link.f+1.)
			shift(s,i,m.id,-1)
		else:
			reaction = "gloat"
			link.r = minf(100.,link.r+2.)
		person.seen = s.time+24.
		link.memory = "life."+reaction
		changed = true
		record(s,reaction,i,m.id)
	if changed:
		sim.belief.review(actor)

func available(m)->bool:
	return m.state in ["idle","walk"] and not m.carry and m.energy>18 and m.wait<=0.

func encounter(sim):
	var s = sim.s
	for m in s.folk:
		var a:int = m.id
		var person = s.life.people[a]
		if not available(m) or person.next>s.time:
			continue
		for other in s.folk:
			var b:int = other.id
			if a>=b or not available(other) or m.p.distance_to(other.p)>1.65 or s.life.people[b].next>s.time:
				continue
			# Hungry Orin is touchy. Signy will not tolerate a second snub.
			var quarrel:bool = maxf(m.hunger,other.hunger)>43. or (a==1 and m.hunger>29.) or (b==5 and tie(s,b,a)<0)
			var before := tie(s,a,b)
			shift(s,a,b,-2 if quarrel else (2 if a==0 else 1))
			shift(s,b,a,-1 if quarrel else (2 if b==3 else 1))
			person.next = s.time+51.
			s.life.people[b].next = s.time+51.
			var after := tie(s,a,b)
			if before==0:
				record(s,"argue" if quarrel else "meet",a,b)
			elif after>=4 and before<4:
				record(s,"friends",a,b)
			elif after<=-3 and before> -3:
				record(s,"feud",a,b)
			elif before<0 and after>=0:
				record(s,"truce",a,b)
			return

func reserved(s,id:int)->bool:
	for b in s.houses:
		if b.has("kitchen") and b.kitchen.job.get("fruit")==id:
			return true
	return false

func tick(sim):
	var s = sim.s
	if s.time<s.life.next:
		return
	s.life.next = s.time+1.
	if s.life.invite and s.time>=s.life.invite.until:
		sim.event("life.expire",Vector2.ZERO,s.life.invite.actor)
		s.life.invite = {}
	encounter(sim)
	if not s.life.announced and known(s)>=2 and not homes(s).is_empty():
		s.life.announced = true
		sim.event("life.unlock",Vector2.ZERO)
	for b in s.houses:
		if not b.has("kitchen"):
			continue
		var k = b.kitchen
		if not k.job.is_empty():
			advance(sim,b)
		elif s.time>=k.due:
			k.due = s.time+3.
			plan(sim,b)

func door(sim,b)->Vector2:
	return sim.land.safe(sim.craft.outside(b,Vector2(-.5,2.0)))

func counter(sim,b)->Vector2:
	return sim.land.safe(sim.craft.outside(b,Vector2(1.,2.5)))

func plan(sim,b):
	var s = sim.s
	var k = b.kitchen
	var kitchen := door(sim,b)
	k.status = "path"
	var bench := counter(sim,b)
	if kitchen.distance_to(b.p)>2.6 or bench.distance_to(b.p)>3.1 or bench.distance_to(kitchen)<.95:
		return
	var people = s.folk.filter(func(m):return m.id!=sim.settlers.held and available(m) and m.hunger<54 and m.p.distance_to(kitchen)<19.)
	if people.size()<2:
		k.status = "busy"
		return
	var pantry = s.items.filter(func(x):return x.kind in ["fruit","plum"] and x.gift=="" and not sim.locks.has(x.id) and not reserved(s,x.id) and x.p.distance_to(kitchen)<14.)
	if pantry.is_empty():
		k.status = "food"
		return
	pantry.sort_custom(func(a,c):return a.p.distance_squared_to(kitchen)<c.p.distance_squared_to(kitchen))
	var grid = sim.land.grid
	var end = sim.land.cell(kitchen)
	if grid.get_id_path(sim.land.cell(bench),end).is_empty():
		return
	var fruit := {}
	for x in pantry:
		if not grid.get_id_path(sim.land.cell(x.p),end).is_empty():
			fruit = x
			break
	if not fruit:
		return
	var reachable = people.filter(func(m):return not grid.get_id_path(sim.land.cell(m.p),end).is_empty())
	if reachable.size()<2:
		return
	var best := -INF
	var chef
	var guest
	for a in reachable:
		for c in reachable:
			var pair:bool = s.life.invite.get("chef")==a.id and s.life.invite.get("guest")==c.id
			if a.id==c.id or a.hunger>=40:
				continue
			var regard := tie(s,a.id,c.id)
			var rivals := regard<0 or tie(s,c.id,a.id)<0
			# Regular cooks rarely reach the normal hunger threshold. Give
			# everyone a first turn as guest, even with a small appetite.
			var first:bool = s.life.people[c.id].ate==0
			if c.hunger<(6 if first else 18) and not pair and not (k.mode=="peace" and rivals):
				continue
			var score:float = c.hunger-a.p.distance_to(fruit.p)-c.p.distance_to(kitchen)*.35
			if pair:
				score += 500.
			score += 55. if first else 0.
			score += (-6.*(regard+tie(s,c.id,a.id)) if k.mode=="peace" else 2.*regard)
			score += 5. if a.id==0 else (4. if a.id==4 and k.mode=="levy" else 0.)
			score += minf(3.,s.life.people[a.id].cooked)
			if score>best:
				best = score
				chef = a
				guest = c
	if chef==null:
		k.status = "full"
		return
	if not sim.mind.route(chef,fruit.p,"life.fetch"):
		return
	if not sim.mind.route(guest,kitchen,"life.visit"):
		sim.react(chef,"idle",0.)
		return
	k.job = {chef=chef.id,guest=guest.id,fruit=fruit.id,kind=fruit.kind,packed=false,mode=k.mode,until=s.time+42.}
	k.status = "working"

func cancel(sim,b):
	if not b.has("kitchen") or b.kitchen.job.is_empty():
		return
	var k = b.kitchen
	var job = k.job
	var chef = sim.s.folk[job.chef]
	k.job = {}
	if job.packed:
		sim.spawn(job.kind,chef.p)
	for m in [chef,sim.s.folk[job.guest]]:
		if m.state in DUTY:
			sim.react(m,"idle",0.)
	k.status = "path"
	k.due = sim.s.time+5.

func advance(sim,b):
	var s = sim.s
	var k = b.kitchen
	var job = k.job
	var chef = s.folk[job.chef]
	var guest = s.folk[job.guest]
	var end := door(sim,b)
	var bench := counter(sim,b)
	if bench.distance_to(end)<.95 or bench.distance_to(b.p)>3.1 or s.time>job.until or chef.state not in DUTY or guest.state!="life.visit" or end.distance_to(b.p)>2.6:
		cancel(sim,b)
		return
	if not job.packed:
		var x = sim.item(job.fruit)
		if not x or x.gift!="" or sim.locks.has(x.id):
			cancel(sim,b)
			return
		if chef.p.distance_to(x.p)<.8:
			s.items.erase(x)
			job.packed = true
			chef.ingredient = job.kind
			if not sim.mind.route(chef,bench,"life.bring"):
				cancel(sim,b)
			return
		if chef.path.is_empty() and not sim.mind.route(chef,x.p,"life.fetch"):
			cancel(sim,b)
			return
	for m in [guest,chef]:
		var seat := bench if m.id==chef.id else end
		if m.state!="life.fetch" and m.path.is_empty() and m.p.distance_to(seat)>.4 and not sim.mind.route(m,seat,m.state):
			cancel(sim,b)
			return
	if job.packed and chef.p.distance_to(bench)<.4 and guest.p.distance_to(end)<.4:
		serve(sim,b,chef,guest)

func serve(sim,b,chef,guest):
	var s = sim.s
	var k = b.kitchen
	var job = k.job
	var mode:String = job.mode
	var a:int = chef.id
	var c:int = guest.id
	var fed:float = 1.3 if job.kind=="plum" else 1.
	var actor:String = b.actor
	var mana := 0.
	var old_skill:int = s.life.people[a].cooked
	var bonus := minf(8.,old_skill*2.+(2. if s.life.people[a].get("trained",false) else 0.))
	chef.hunger = maxf(0.,chef.hunger-(6. if mode=="levy" else 18.+bonus)*fed)
	guest.hunger = maxf(0.,guest.hunger-(14. if mode=="levy" else (22. if mode=="offer" else 34.+bonus))*fed)
	if mode=="levy":
		mana = 11.
		shift(s,c,a,-3 if c==5 else -2)
		guest.links[actor].f = minf(100.,guest.links[actor].f+5.)
	elif mode=="peace":
		shift(s,a,c,4)
		shift(s,c,a,4)
	else:
		shift(s,a,c,1)
		shift(s,c,a,2)
		if mode=="offer":
			mana = 6.
			guest.links[actor].r = minf(100.,guest.links[actor].r+3.)
	var guest_info = s.life.people[c]
	if a==3 and guest_info.cooked==0 and not guest_info.get("trained",false):
		guest_info.trained = true
		record(s,"lesson",a,c)
	var first:bool = guest_info.ate==0
	guest_info.ate += 1
	s.life.people[a].cooked += 1
	s.life.meals += 1
	if s.life.invite.get("chef")==a and s.life.invite.get("guest")==c:
		s.life.invite = {}
	k.meals += 1
	k.job = {}
	k.status = "rest"
	k.due = s.time+sim.cfg.supper*(.8 if a==4 else 1.)
	s.players[actor].e = minf(sim.cfg.cap,s.players[actor].e+mana)
	for who in s.players:
		sim.belief.review(who)
	sim.react(chef,"joy",2.5)
	sim.react(guest,"pray" if mode=="offer" else "eat",3.)
	chef.angle = atan2(guest.p.x-chef.p.x,guest.p.y-chef.p.y)
	guest.angle = wrapf(chef.angle+PI,-PI,PI)
	record(s,mode,a,c)
	sim.event("life.served",b.p,actor,{chef=a,guest=c,mode=mode})
	sim.hearth.dinner(sim,c,mode,b.p)
	if first and guests(s)==3:
		sim.event("life.tribute",b.p,actor)
	if learned(s,"peace") and s.life.renown==0:
		s.life.renown = 1
		sim.event("life.truce",b.p,actor)

func valid(s,book)->bool:
	var v = s.get("life")
	var n:int = s.folk.size()
	if not v is Dictionary or not v.get("announced") is bool or not v.get("people") is Array or v.people.size()!=n or not v.get("news") is Array or v.news.size()>LIMIT:
		return false
	if not v.get("meals") is int or v.meals<0 or v.get("renown") not in [0,1] or not book.number(v.get("next"),0,s.time+5):
		return false
	if not v.get("invite") is Dictionary:
		return false
	if v.invite:
		for key in ["chef","guest"]:
			if not v.invite.get(key) is int or v.invite[key]<0 or v.invite[key]>=n:
				return false
		if v.invite.chef==v.invite.guest or not s.players.has(v.invite.get("actor")) or not book.number(v.invite.get("until"),0,s.time+91):
			return false
	var meals := 0
	for i in n:
		var info = v.people[i]
		if not info is Dictionary or not info.get("trained",false) is bool or not info.get("ties") is Dictionary or not book.number(info.get("next"),0,s.time+60) or not book.number(info.get("seen"),0,s.time+60):
			return false
		for field in ["cooked","ate"]:
			if not info.get(field) is int or not book.number(info[field],0,1e9):
				return false
		meals += info.ate
		for other in info.ties:
			if not other is int or other<0 or other>=n or other==i or not info.ties[other] is int or absi(info.ties[other])>9:
				return false
	if meals!=v.meals:
		return false
	for e in v.news:
		if not e is Dictionary or e.get("kind") not in STORIES or not book.number(e.get("time"),0,s.time):
			return false
		for key in ["a","b"]:
			if not e.get(key) is int or e[key]<0 or e[key]>=n:
				return false
	var busy := {}
	var used := {}
	for b in s.houses:
		if not b.has("kitchen"):
			continue
		var k = b.kitchen
		if b.plan!="core:hut" or b.progress<1. or not k is Dictionary or not k.get("mode") in MODES or not learned(s,k.mode) or not k.get("job") is Dictionary:
			return false
		if not book.number(k.get("due"),0,s.time+1000) or not k.get("meals") is int or k.meals<0 or k.meals>meals or k.get("status") not in ["busy","ready","food","full","working","rest","path"]:
			return false
		var job = k.job
		if job.is_empty():
			continue
		for key in ["chef","guest"]:
			if not job.get(key) is int or job[key]<0 or job[key]>=n or busy.has(job[key]):
				return false
			busy[job[key]] = true
		if not job.get("fruit") is int or used.has(job.fruit) or job.fruit<1 or job.fruit>s.serial or not job.get("packed") is bool or job.get("kind") not in ["fruit","plum"]:
			return false
		used[job.fruit] = true
		if job.get("mode") not in MODES or not learned(s,job.mode) or not book.number(job.get("until"),0,s.time+45):
			return false
	for m in s.folk:
		if m.state in DUTY and not busy.has(m.id):
			return false
	return true
