extends RefCounted

const Journey = preload("res://src/journey.gd")
const COUNT = 6
var directory := "user://"

func path(number:int) -> String:
	assert(number>=1 and number<=COUNT)
	# Slot one keeps the original file, including its pre-0.3 backup.
	return directory.path_join("journey.cfg" if number==1 else "journey_%d.cfg"%number)

const Battle=preload("res://src/battle.gd")

func valid_perks(item):
	if item.has("perk"):
		return not item.has("perks") and item.perk is int and item.perk in range(Journey.PERKS.size())
	var perks=item.get("perks",[])
	return perks is Array and perks.size()<=Journey.PERK_CAP and perks.all(func(id): return id is int and id in range(Journey.PERKS.size()))

func valid_run(run):
	if not run is Dictionary or not run.has_all(Battle.VOID_KEYS) or not run.has_all(["width","foes","shots","traps"]):
		return false
	if not run.wave is int or run.wave<0 or not run.hero is Vector2 or not run.cooldown is Dictionary:
		return false
	if not (run.width is float or run.width is int) or run.width<=0 or not run.hp is int or run.hp<1:
		return false
	if run.has("style"):
		var style=run.style
		if not style is Dictionary or not style.get("rammed") is Array or not style.get("charges") is Dictionary:
			return false
		if not style.get("dive") is bool or not (style.get("tempo") is float or style.get("tempo") is int):
			return false
	var r=run.rift
	if not r is Dictionary or not r.has_all(["choices","cards","lost","items","dust","new_team"]):
		return false
	if not r.get("plans",0) is int or r.get("plans",0)<0:
		return false
	if not r.cards is Array or r.cards.size() not in [7,16,Battle.CARDS.size()] or not r.choices is Array:
		return false
	for n in r.cards:
		if not n is int or n<0:
			return false
	for key in ["foes","shots","traps"]:
		if not run[key] is Array or run[key].any(func(v): return not v is Dictionary):
			return false
	for foe in run.foes:
		var traits=foe.get("traits",[])
		if not traits is Array or traits.size()>3 or traits.any(func(t): return t not in Battle.VOID_TRAITS or traits.count(t)>1):
			return false
	match run.phase:
		Battle.Phase.CHOICE:
			if not r.has("drop") or r.get("plan",0) not in range(5):
				return false
			if r.has("prize") and (not r.prize is Dictionary or not r.prize.has_all(["id","affixes","value","void","owner"]) or not valid_perks(r.prize)):
				return false
			return r.choices.size()==2 and r.choices.all(func(i): return i in range(r.cards.size()))
		Battle.Phase.GATE:
			return run.wave>0 and run.wave%5==0
		Battle.Phase.FIGHT:
			return not run.foes.is_empty()
	return false

func readable(data:Dictionary) -> bool:
	for key in ["leader","assist","stage","unlocked","level","coins","pills","partner","collected"]:
		if not data.get(key,0) is int:
			return false
	if data.get("stage",0) not in range(Journey.CHAPTERS.size()):
		return false
	var times=data.get("ascent_times",{})
	if not times is Dictionary:
		return false
	for t in times.values():
		if not (t is int or t is float) or not is_finite(t) or t<0:
			return false
	var elapsed=data.get("play_seconds",0.0)
	if not (elapsed is int or elapsed is float) or not is_finite(elapsed) or elapsed<0:
		return false
	if not data.has("team"):
		return data.get("level") is int
	if data.has("run") and not valid_run(data.run):
		return false
	for key in ["stardust","void_best","ore","fusion_stones"]:
		if not data.get(key,0) is int or data.get(key,0)<0:
			return false
	if data.has("plans") and (not data.plans is Array or data.plans.size()!=5 or data.plans.any(func(n): return not n is int or n<0)):
		return false
	if data.has("star_ranks"):
		if not data.star_ranks is Array or data.star_ranks.size()!=5:
			return false
		for rank in data.star_ranks:
			if not rank is int or rank<0 or rank>Journey.STAR_CAP:
				return false
	if not data.team is Array or data.team.is_empty():
		return false
	for key in ["marks","gear","tokens","stones","seen","catalog"]:
		if not data.get(key,[]) is Array:
			return false
	if data.get("leader",0)<0 or data.get("leader",0)>=data.team.size():
		return false
	if data.get("assist",-1)<-1 or data.get("assist",-1)>=data.team.size():
		return false
	if data.has("tokens") and data.tokens.size()<5:
		return false
	if data.has("stones") and (data.stones.size()!=8 or data.stones.any(func(n): return not n is int or n<0)):
		return false
	for item in data.get("gear",[]):
		if not item is Dictionary or not item.get("id") is int or not item.get("value") is int:
			return false
		if item.id<0 or item.id>=Journey.SETS.size()*4 or not item.get("owner") is int:
			return false
		if item.get("grade",0) not in range(5) or not item.get("locked",false) is bool:
			return false
		if not valid_perks(item) or not item.get("inscribed",false) is bool:
			return false
		if item.has("void") and (item.id not in [20,21,22] or not item.has("affixes")):
			return false
		if item.has("rare") and (not item.has("void") or item.rare not in range(5)):
			return false
		if item.has("aspects") or item.has("affixes"):
			if item.id%4==3:
				if not item.get("aspects") is Array or not item.get("growth") is int or item.growth<10 or item.growth>20:
					return false
				if item.aspects.size() not in [1,2]:
					return false
				for i in item.aspects:
					if i not in range(5) or item.aspects.count(i)>1:
						return false
			else:
				if not item.get("affixes") is Dictionary or item.affixes.size() not in [1,2,3]:
					return false
				for i in item.affixes:
					if i not in range(5) or not item.affixes[i] is int or i==Journey.GEAR_STAT[item.id%4]:
						return false
	for u in data.team+data.get("marks",[]):
		if not u is Dictionary or not u.has_all(["kind","lv","iv","hidden","boost","bless","worn","move"]):
			return false
		if u.kind not in range(Journey.KINDS.size()) or not u.lv is int or not u.get("xp",0) is int:
			return false
		if not u.get("locked",false) is bool:
			return false
		if not u.get("nickname","") is String or u.get("nickname","").length()>Journey.NICK_LIMIT:
			return false
		var levels=u.get("move_levels",{})
		if not levels is Dictionary:
			return false
		for m in levels:
			if not m is int or m<0 or m>=Journey.MOVES.size() or not levels[m] is int or levels[m]<1 or levels[m]>Journey.MOVE_CAP:
				return false
		if u.has("luck") and (not u.luck is int or u.luck<0 or u.luck>Journey.MAX_LUCK):
			return false
		if not u.iv is Array or u.iv.size()!=5 or not u.worn is Array or u.worn.size()!=4:
			return false
		for idx in u.worn:
			if not idx is int or idx < -1 or idx>=data.get("gear",[]).size():
				return false
	return true

func read_slot(number:int) -> Dictionary:
	var file=path(number)
	if not FileAccess.file_exists(file):
		return {}
	var cfg=ConfigFile.new()
	if cfg.load(file)!=OK or not cfg.has_section("game"):
		return {"invalid":true}
	var legacy=not cfg.has_section_key("game","journey")
	var data=cfg.get_value("game","journey",{})
	if legacy:
		for key in cfg.get_section_keys("game"):
			data[key]=cfg.get_value("game",key)
	if not data is Dictionary or not readable(data) or not cfg.get_value("game","quiet",false) is bool:
		return {"invalid":true}
	return {"data":data,"quiet":cfg.get_value("game","quiet",false),"legacy":legacy,
		"date":Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(file)+Time.get_time_zone_from_system().bias*60,true).left(16)}

func delete_slot(number:int) -> bool:
	if number<1 or number>COUNT:
		return false
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path(number)))==OK

func backup_legacy(number:int) -> bool:
	var file=ProjectSettings.globalize_path(path(number))
	return FileAccess.file_exists(file+".v02") or DirAccess.copy_absolute(file,file+".v02")==OK

func write_slot(number:int,battle,quiet:bool) -> bool:
	var file=ProjectSettings.globalize_path(path(number))
	var cfg=ConfigFile.new()
	cfg.set_value("game","journey",battle.export_data())
	cfg.set_value("game","quiet",quiet)
	if cfg.save(file+".tmp")!=OK:
		return false
	return DirAccess.rename_absolute(file+".tmp",file)==OK
