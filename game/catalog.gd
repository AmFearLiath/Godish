extends RefCounted

var council = preload("res://council.gd").new()
var actions := {}
var groups := {}
var plants := {}
var tuning := {}
var versions := {}
var founders := 0
var names := []
var words := {}
var language := "de"
var missing := {}
var assets := {}
var packages := []
var watch_rules := {}
var voyages := []
const LANGS = ["de","en"]

func start(meshes:Dictionary,files:=["core","vesper","watch"])->bool:
	assets = meshes
	words = JSON.parse_string(FileAccess.get_file_as_string("res://data/words.json"))
	if not council.load_data(self):
		return false
	for id in files:
		var pack = JSON.parse_string(FileAccess.get_file_as_string("res://data/"+id+".json"))
		if not pack is Dictionary or not register(pack):
			return false
	for key in words:
		if not translated(key):
			return false
	return true

func translated(key:String)->bool:
	if not words.has(key):
		return false
	for lang in LANGS:
		var line = words[key].get(lang)
		if not line is String or line.is_empty():
			return false
	return true

func t(key:String,params:Dictionary={})->String:
	var line = words.get(key,{})
	if not line.has(language):
		missing[key] = true
	return line.get(language,line.get("en","["+key+"]")).format(params)

func register(pack:Dictionary)->bool:
	if pack.get("schema")!=1 or pack.get("game")!=1 or not pack.get("id") is String or versions.has(pack.id):
		return false
	if not pack.get("requires") is Array or not pack.get("actions") is Dictionary or not pack.get("plants") is Dictionary or pack.get("version")!=1:
		return false
	for dep in pack.requires:
		if not versions.has(dep):
			return false
	# Register parents before children. Build a candidate tree first so a bad
	# dependency, cycle or untranslated branch cannot partly install a pack.
	var tree = groups.duplicate()
	if not pack.get("groups",{}) is Dictionary:
		return false
	for id in pack.get("groups",{}):
		var g = pack.groups[id]
		if not id is String or not id.begins_with(pack.id+":") or not translated(id) or not g is Dictionary:
			return false
		if not g.get("glyph") is String or (g.has("parent") and not tree.has(g.parent)):
			return false
		tree[id] = g.duplicate()
	for id in pack.actions:
		if not id is String or not id.begins_with(pack.id+":") or tree.has(id) or not valid(id,pack.actions[id],tree):
			return false
	for id in pack.plants:
		var plant = pack.plants[id]
		if not id.begins_with(pack.id+":") or not plant is Dictionary or not assets.has(plant.get("asset")) or not translated(plant.asset) or not number(plant.get("food"),1,100):
			return false
	if pack.id=="watch":
		if not pack.get("rules") is Dictionary or not pack.get("voyages") is Array or pack.voyages.size()!=3:
			return false
		for k in ["depth","reach","burn","speed","logs","spark","crew"]:
			if not number(pack.rules.get(k),.01,100):
				return false
		for i in 3:
			var c = pack.voyages[i]
			if not c is Dictionary or c.get("key")!=["fog","reef","night"][i] or c.get("rafts")!=i+1:
				return false
			if not number(c.get("wind"),0,1) or not translated("watch."+c.key) or not translated("story."+c.key) or not translated("reward."+c.key) or not translated("report."+c.key):
				return false
			for k in ["built","shards","post","wood"]:
				if not number(c.get(k),0,100):
					return false
		for id in ["watch:beacon","watch:guide","watch:haven"]:
			if not pack.actions.has(id):
				return false
		watch_rules = pack.rules.duplicate()
		voyages = pack.voyages.duplicate(true)
	if pack.id=="core":
		if not pack.get("names") is Array or pack.names.size()<5 or not pack.get("balance") is Dictionary:
			return false
		for k in "respect fear faith cooldown hunger energy walk prayer day timber essence max_objects regrow work cap ripen harvest balance_gap kitchen supper hearing".split(" "):
			if not number(pack.balance.get(k),.01,1000):
				return false
		names = pack.names.duplicate()
		founders = names.size()
		names.append_array(["Yrsa","Tove","Bjarne","Edda","Arved","Solveig","Finn","Signe","Sten","Ylva","Rune","Hedda"])
		tuning = pack.balance.duplicate()
	groups = tree
	actions.merge(pack.actions.duplicate(true))
	plants.merge(pack.plants.duplicate(true))
	versions[pack.id] = pack.version
	packages.append(pack)
	return true

func number(v,lo:float,hi:float)->bool:
	return (v is float or v is int) and is_finite(v) and v>=lo and v<=hi

func ancestors(id:String)->Array:
	var branch := []
	var key = actions[id].group if actions.has(id) else id
	while groups.has(key):
		branch.push_front(key)
		key = groups[key].get("parent","")
	return branch

func children(parent:String)->Array:
	var entries := []
	for id in groups:
		if groups[id].get("parent","")==parent:
			entries.append(id)
	for id in actions:
		if actions[id].group==parent:
			entries.append(id)
	return entries

func valid(id:String,d,tree:Dictionary=groups)->bool:
	if not d is Dictionary or not translated(id) or not translated(id+".tip") or not assets.has(d.get("asset")):
		return false
	if not tree.has(d.get("group")) or not d.get("glyph",id) is String or not d.get("preview",false) is bool or not d.get("quick",false) is bool:
		return false
	if d.get("context","") not in ["","ship","course","unique","resident","inspect","plot"]:
		return false
	if not d.get("icon") is String or not d.get("sfx") in ["pick","grow","quake","earth","build","bell"]:
		return false
	if not number(d.get("radius"),.4,6) or not number(d.get("power"),.1,8) or not number(d.get("cost"),0,50):
		return false
	if not d.get("need") is Dictionary or not d.get("effects") is Array:
		return false
	for key in d.need:
		if key not in ["r","f","b","built","voyages","patron","research","post","diners","coasts","holm","beacon"] or not number(d.need[key],0,1 if key in ["beacon","holm"] else 100):
			return false
	var allowed := {"wild":["forest","rocks","liftwild","harvest","erasewild"],"road":["trail","pave"],"grove":["appoint","sow","graft","invite"],"view":["inspect","follow","track"],"land":["lift","sink","level","grade","terrace","bank"],"build":["rest","produce","pray","signal","timber","clinic","class","harvest","forge","baths","trough","coop"],"spell":["grow","fruit","wood","plum","scare","shelter","chorus","ripen"],"sail":["pilot"],"hand":[]}
	if not allowed.has(d.get("type")):
		return false
	for effect in d.effects:
		if effect not in allowed[d.type]:
			return false
	if d.type=="road" and (d.radius>1.5 or d.power>1.65 or d.power<1):
		return false
	if d.type in ["grove","view"] and d.effects.size()!=1:
		return false
	return d.type=="hand" or not d.effects.is_empty()

func profile()->String:
	return JSON.stringify([13,names,versions,groups,actions,plants,tuning,watch_rules,voyages,council.data]).sha256_text()
