extends RefCounted

# The island's bell. The chart resolves one order per turn, independently of
# frame rate. A cell pays out exactly once, including across saves and visits.
const WIDTH = 6
const COUNT = 24
const ENTRY = 12
const ENDINGS = ["share","levy"]
const TRAITS = ["curious","steady","kind","alert"]
const START = [[42,57,90,35],[74,68,38,52],[36,82,43,91]]
const ACTIONS = ["toll.dig","toll.offer","toll.retreat","toll.share","toll.levy","toll.ring"]

static func initial()->Dictionary:
	return {witness=-1,deed="",stocked=false,opened=[ENTRY],alarm=-1,crew=-1,ending="",next=0.,last=""}

# Each resident inherits two blocks from the island's two regional lines.
# Use a private stream so adding a newcomer never changes terrain or weather.
static func profile(seed_value:int,index:int)->Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var west := [rng.randi_range(62,90),rng.randi_range(35,65),rng.randi_range(68,88),rng.randi_range(35,62)]
	var east := [rng.randi_range(30,60),rng.randi_range(64,92),rng.randi_range(31,59),rng.randi_range(66,90)]
	rng.seed = hash([seed_value,index,"heritage"])
	var genes := []
	var side := rng.randi_range(0,1)
	for i in 4:
		var parent = west if (i<2)==(side==0) else east
		genes.append(clampi(parent[i]+rng.randi_range(-6,6),0,100))
	if index<START.size():
		genes = START[index].duplicate()
	return {genes=genes,practice=0,impression=0,appetite=1.3 if index==1 else 1.,plum=3. if index==1 else 0.,fear=1.3 if index==2 else 1.}

func disposition(m)->String:
	var genes = m.nature.genes
	return TRAITS[genes.find(genes.max())]

func effort(m)->int:
	var n = m.nature
	return clampi(14-int(n.genes[1]/20.)-n.practice-int(n.impression/3.),5,16)

func remember(sim,m,reason:String):
	var t = sim.s.toll
	if t.witness<0 and reason in ["poke","gift","lost","panic","craft.gift"]:
		t.witness = m.id
		t.deed = "fear" if reason in ["poke","lost","panic"] else "gift"
		sim.event("toll.witness",m.p,"host",m.id)

func unlocked(s)->bool:
	return s.coast.settled>=2 and s.toll.stocked

func find_kind(s,i:int)->String:
	if i==ENTRY:
		return "gate"
	var x := i%WIDTH
	var y := i/WIDTH
	var row := posmod(int(s.seed),4)
	if x==5 and y==row:
		return "bell"
	if x==3 and y in [row,(row+2)%4]:
		return "nest"
	if x==2 and y==(row+1)%4:
		return "cache"
	return "rock"

func adjacent(i:int,j:int)->bool:
	return absi(i%WIDTH-j%WIDTH)+absi(i/WIDTH-j/WIDTH)==1

func frontier(s,i:int)->bool:
	return i>=0 and i<COUNT and i not in s.toll.opened and s.toll.opened.any(func(j):return adjacent(i,j))

func bell(s)->bool:
	return s.post.index>=3 or (5+WIDTH*posmod(int(s.seed),4)) in s.toll.opened

func chapter(s)->int:
	if s.toll.ending!="":
		return 7
	if s.toll.witness<0:
		return 0
	if not s.built:
		return 1
	if not s.life.meals:
		return 2
	if not s.watch.won:
		return 3
	if not bell(s):
		return 4
	if s.seat.phase!="ready":
		return 5
	return 6

func available(sim,m)->bool:
	return sim.settlers.available(sim,m) and m.id!=sim.settlers.held and m.state not in ["sleep","flee"] and m.energy>=effort(m)+10 and m.hunger<85

func suggest(sim)->int:
	var best := -1
	var score := -INF
	for m in sim.s.folk:
		if not available(sim,m):
			continue
		var n = m.nature
		var value:float = n.genes[0]*.35+n.genes[1]*.2+m.energy*.5-m.hunger*.25+n.impression*4+n.practice*2
		if value>score:
			score = value
			best = m.id
	return best

func stocked(sim,p:Vector2):
	if not sim.s.toll.stocked:
		sim.s.toll.stocked = true
		sim.event("toll.store",p)

func order(sim,actor:String,id:String,index:int,options:Dictionary)->String:
	if actor!="host":
		return "denied"
	var s = sim.s
	var t = s.toll
	if id not in ACTIONS:
		return "invalid"
	if id in ["toll.share","toll.levy","toll.ring"]:
		if t.alarm>=0 or s.watch.mode=="active":
			return "toll.wait"
		if id=="toll.ring":
			if not t.ending or s.time<t.next:
				return "locked"
		elif chapter(s)!=6:
			return "locked"
		else:
			t.ending = id.get_slice(".",1)
			sim.event("toll.end",Vector2.ZERO,actor,t.ending)
		t.next = s.time+sim.cfg.day
		for m in s.folk:
			if t.ending=="share":
				m.energy = minf(100.,m.energy+20.)
				m.links.host.r = minf(100.,m.links.host.r+1.)
			else:
				m.links.host.f = minf(100.,m.links.host.f+1.)
		if t.ending=="levy":
			s.wood += 6
		sim.belief.review(actor)
		sim.event("toll.rung",Vector2.ZERO,actor,t.ending)
		return ""
	if not unlocked(s):
		return "locked"
	if id in ["toll.offer","toll.retreat"]:
		if t.alarm<0:
			return "locked"
		var miner = s.folk[t.crew]
		if id=="toll.offer":
			if s.players.host.e<4:
				return "tired"
			s.players.host.e -= 4
			s.wild.stone += 2
			miner.nature.impression = mini(6,miner.nature.impression+3)
		else:
			miner.nature.impression = maxi(-6,miner.nature.impression-(1 if miner.nature.genes[3]>=75 else 3))
		t.alarm = -1
		t.last = id
		sim.event(id,miner.p,actor,miner.id)
		return ""
	if t.alarm>=0 or not frontier(s,index):
		return "locked"
	var who = options.get("crew",-1)
	if not who is int or who<0 or who>=s.folk.size():
		return "invalid"
	var m = s.folk[who]
	if not available(sim,m):
		return "town.busy"
	m.energy = maxf(0,m.energy-effort(m))
	m.nature.practice = mini(4,m.nature.practice+1)
	t.crew = who
	t.opened.append(index)
	var kind := find_kind(s,index)
	t.last = "toll."+kind
	match kind:
		"nest": t.alarm = index
		"cache": s.wood += 5
		"rock": s.wild.stone += 1
	sim.event(t.last,m.p,actor,who)
	return ""

static func valid(s,book)->bool:
	var t = s.get("toll")
	if not t is Dictionary or not t.get("stocked") is bool or not t.get("opened") is Array or t.opened.size()>COUNT or t.opened.is_empty() or t.opened[0]!=ENTRY:
		return false
	for key in ["crew","witness"]:
		if not t.get(key) is int or t[key]<-1 or t[key]>=s.folk.size():
			return false
	if t.get("deed") not in ["","gift","fear","legacy"] or (t.witness<0)!=(t.deed==""):
		return false
	if t.get("ending") not in ["","share","levy"] or not book.number(t.get("next"),0,1e10):
		return false
	if not t.get("alarm") is int or t.get("last") not in ["","toll.offer","toll.retreat","toll.rock","toll.cache","toll.nest","toll.bell","brack.shelter","brack.drive"]:
		return false
	var rules = new()
	var seen := []
	for i in t.opened:
		if not i is int or i<0 or i>=COUNT or i in seen:
			return false
		if i!=ENTRY and not seen.any(func(j):return rules.adjacent(i,j)):
			return false
		seen.append(i)
	if (t.last=="")!=(t.crew==-1) or (t.opened.size()==1)!=(t.crew==-1):
		return false
	if t.opened.size()>1 and not rules.unlocked(s):
		return false
	if (t.alarm!=-1)!=(t.last=="toll.nest"):
		return false
	if t.alarm!=-1 and (t.alarm!=t.opened.back() or rules.find_kind(s,t.alarm)!="nest" or t.crew<0):
		return false
	if t.ending!="" and (not rules.bell(s) or s.seat.phase!="ready" or t.witness<0):
		return false
	for m in s.folk:
		var n = m.get("nature")
		if not n is Dictionary or not n.get("genes") is Array or n.genes.size()!=4:
			return false
		for g in n.genes:
			if not g is int or g<0 or g>100:
				return false
		if not n.get("practice") is int or not n.get("impression") is int or not book.number(n.practice,0,4) or not book.number(n.impression,-6,6):
			return false
		if not book.number(n.get("fear"),1,1.3) or not book.number(n.get("appetite"),1,1.3) or not book.number(n.get("plum"),0,3):
			return false
	return true
