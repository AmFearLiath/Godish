extends RefCounted

var council = preload("res://council.gd").new()
var actions := {}
var plants := {}
var tuning := {}
var versions := {}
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
	for id in pack.actions:
		if not id.begins_with(pack.id+":") or not valid(id,pack.actions[id]):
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
		for k in "respect fear faith cooldown hunger energy walk prayer day timber essence max_objects regrow work cap".split(" "):
			if not number(pack.balance.get(k),.01,1000):
				return false
		names = pack.names
		tuning = pack.balance.duplicate()
	actions.merge(pack.actions.duplicate(true))
	plants.merge(pack.plants.duplicate(true))
	versions[pack.id] = pack.version
	packages.append(pack)
	return true

func number(v,lo:float,hi:float)->bool:
	return (v is float or v is int) and is_finite(v) and v>=lo and v<=hi

func valid(id:String,d)->bool:
	if not d is Dictionary or not translated(id) or not translated(id+".tip") or not assets.has(d.get("asset")):
		return false
	if not d.get("icon") is String or not d.get("sfx") in ["pick","grow","quake","earth","build","bell"]:
		return false
	if not number(d.get("radius"),.4,6) or not number(d.get("power"),.1,8) or not number(d.get("cost"),0,50):
		return false
	if not d.get("need") is Dictionary or not d.get("effects") is Array:
		return false
	for key in d.need:
		if key not in ["r","f","b","built","voyages"] or not number(d.need[key],0,100):
			return false
	var allowed := {"land":["lift","sink","level"],"build":["rest","produce","pray","signal"],"spell":["grow","fruit","wood","plum","scare","shelter"],"sail":["pilot"],"hand":[]}
	if not allowed.has(d.get("type")):
		return false
	for effect in d.effects:
		if effect not in allowed[d.type]:
			return false
	return d.type=="hand" or not d.effects.is_empty()

func profile()->String:
	return JSON.stringify([versions,actions,plants,tuning,watch_rules,voyages,council.data]).sha256_text()
