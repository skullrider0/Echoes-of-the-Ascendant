extends RefCounted

# Additive schema. Missing fields in an original save keep their defaults.
const EXTRA={"dew_marks":0,"dew_wins":0,"vesper_wins":0,"teleport_stones":0,"town_links":0,"introduced":false,"schema":1,"gold":0,"blade":0,"coat":0,"flasks":2,"kite":0,"pip":0,"bond":0,"clears":0,"hour":8.0,"orders":0,"shared":false,"muted":false}
var blocked=false
var message=""

func fail(reason):
	blocked=true
	message=reason
	return false

func load_into(path,state):
	state.merge(EXTRA)
	state.merge(preload("res://lanterns.gd").BASE)
	for i in 10: state["quick_%d"%i]=0
	preload("res://talents.gd").defaults(state)
	state.merge(preload("res://commission.gd").BASE)
	preload("res://appearance.gd").defaults(state)
	preload("res://settlements.gd").defaults(state)
	preload("res://estates.gd").defaults(state)
	preload("res://trades.gd").defaults(state)
	preload("res://social.gd").defaults(state)
	if not FileAccess.file_exists(path): return true
	var raw=FileAccess.get_file_as_string(path)
	var parsed=JSON.new()
	if parsed.parse(raw)!=OK or not (parsed.data is Dictionary):
		return fail("Unreadable save. Original preserved.")
	var obj=parsed.data
	for key in ["quest","ore","cores","kills","party","won"]:
		if not obj.has(key): return fail("Incomplete save. Original preserved.")
	for key in obj:
		if not state.has(key): continue
		var value=obj[key]
		if key=="adventurer_name":
			if not (value is String) or value.length()>16 or value.strip_edges().is_empty() or value.contains("\n"): return fail("Invalid adventurer name.")
			continue
		if state[key] is bool:
			if not value is bool: return fail("Invalid flag in save.")
		else:
			if not (value is float or value is int) or not is_finite(value) or value<0 or value>(10000000000 if key=="away_since" else 100000000):
				return fail("Invalid number in save.")
			if key!="hour":
				if value!=floor(value): return fail("Invalid count in save.")
				obj[key]=int(value)
				if key.begins_with("quick_") and value>preload("res://belt.gd").ITEMS.size(): return fail("Invalid hotbar item.")
	if not preload("res://lanterns.gd").valid(obj): return fail("Invalid lantern story.")
	if not preload("res://talents.gd").valid(obj): return fail("Invalid talent save.")
	if obj.has("card_version") and not obj.has("talent_version"):
		if not FileAccess.file_exists(path+".v09.bak") and DirAccess.copy_absolute(path,path+".v09.bak")!=OK:
			return fail("Talent backup failed.")
	if not preload("res://appearance.gd").valid(obj) or not preload("res://commission.gd").valid(obj): return fail("Invalid card or appearance.")
	if obj.has("district_version") and not obj.has("card_version"):
		if not FileAccess.file_exists(path+".v08.bak") and DirAccess.copy_absolute(path,path+".v08.bak")!=OK:
			return fail("Card backup failed.")
	if obj.get("town_links",0)>15: return fail("Invalid waystone links.")
	if obj.get("district_version",1)!=1 or obj.get("markets",0)>15: return fail("Unsupported settlement save.")
	if obj.get("estate_version",0)==2 and not obj.has("district_version"):
		if not FileAccess.file_exists(path+".v07.bak") and DirAccess.copy_absolute(path,path+".v07.bak")!=OK:
			return fail("Settlement backup failed.")
	if not preload("res://estates.gd").valid(obj): return fail("Unsupported property save.")
	if obj.has("trade_version") and not obj.has("estate_version"):
		if not FileAccess.file_exists(path+".v05.bak") and DirAccess.copy_absolute(path,path+".v05.bak")!=OK:
			return fail("Property backup failed.")
	if obj.get("estate_version",0)==1:
		if not FileAccess.file_exists(path+".v06.bak") and DirAccess.copy_absolute(path,path+".v06.bak")!=OK:
			return fail("Contract migration backup failed.")
		obj.estate_version=2
	if not preload("res://trades.gd").valid(obj): return fail("Unsupported trades save.")
	if obj.has("social_version") and not obj.has("trade_version"):
		if not FileAccess.file_exists(path+".v04.bak") and DirAccess.copy_absolute(path,path+".v04.bak")!=OK:
			return fail("Trades backup failed.")
	if not preload("res://social.gd").valid(obj): return fail("Unsupported social save.")
	if not obj.has("social_version"):
		obj.party=false
		obj.active=0
		if obj.has("schema") and not FileAccess.file_exists(path+".v03.bak") and DirAccess.copy_absolute(path,path+".v03.bak")!=OK:
			return fail("Guild migration backup failed.")
	if obj.quest>2 or obj.get("schema",1)!=1 or obj.get("hour",0)>=24 or obj.get("blade",0)>4 or obj.get("coat",0)>4:
		return fail("Unsupported save version or value.")
	if not obj.has("schema"):
		var backup=path+".v02.bak"
		if not FileAccess.file_exists(backup) and DirAccess.copy_absolute(path,backup)!=OK:
			return fail("Save backup failed.")
	state.merge(obj,true)
	return true

func write(path,state):
	if blocked: return false
	var tmp=path+".tmp"
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if file==null: return fail("Cannot open temporary save.")
	var payload=JSON.stringify(state)
	file.store_string(payload)
	file.close()
	if FileAccess.get_file_as_string(tmp)!=payload or DirAccess.rename_absolute(tmp,path)!=OK:
		return fail("Save failed. Check disk space.")
	return true

static func craft(d,key):
	match key:
		KEY_1,KEY_2:
			if d.quest<2: return "Earn Mira’s seal before tempering gear."
			var slot="blade" if key==KEY_1 else "coat"
			var rank=d[slot]+1
			var cost=rank*4-(d.npc0_a if d.npc0_friend==4 else 0)
			if rank>4: return "Already at maximum rank."
			if d.ore<rank or d.cores<rank or d.gold<cost: return "Gather more ore, cores or gold."
			d.ore-=rank
			d.cores-=rank
			d.gold-=cost
			d[slot]=rank
			return "Equipped  •  %s +%d"%[slot.capitalize(),rank]
		KEY_3:
			if d.gold<6: return "Jun needs 6 gold for herbs."
			d.gold-=6
			d.flasks+=1
			return "Jun sent a healing flask."
		KEY_4:
			if d.ore<2: return "Bring 2 sky ore for the lantern makers."
			d.ore-=2
			d.orders+=1
			var payout=12+(2*d.npc3_b if d.npc3_friend==4 else 0)
			d.gold+=payout
			return "Lantern order filled  •  +%d gold"%payout
	return ""

static func recipe(rank,d):
	if rank>=4: return "MAX"
	return "%d ore + %d cores + %dg"%[rank+1,rank+1,(rank+1)*4-(d.npc0_a if d.npc0_friend==4 else 0)]

static func journal(d,feedback):
	var rows=[["You",d.kills],["Kite",d.kite],["Pip_07",d.pip]]
	rows.sort_custom(func(a,b): return a[1]>b[1])
	var ranks=""
	for i in 3: ranks+="  %d.  %s    %d     "%[i+1,rows[i][0],rows[i][1]]
	return "\n".join([
		"B E L L F L O W E R      /      FIELD JOURNAL                                      J    Close",
		"",
		"PACK       %d gold     •     %d sky ore     •     %d cores     •     %d flasks"%[d.gold,d.ore,d.cores,d.flasks],
		"",
		"FIELD FORGE      /      Gear equips immediately after tempering",
		"1    Dawn edge  +%d     /    +5 damage per rank             %s"%[d.blade,recipe(d.blade,d)],
		"2    Starweave  +%d    /    −2 damage taken per rank    %s"%[d.coat,recipe(d.coat,d)],
		"3    Buy a flask    /    6 gold       •       H to restore 45 HP in the field",
		"4    Fill a lantern order    /    2 ore for 12+ gold       •       %d delivered"%d.orders,
		"",
		"WORLD HUNT     /     Credited defeats",
		ranks,
		"Kite   •   %d shared kills   /   At 5, Kite gains +5 damage"%d.bond,
		"",
		"THE SUNKEN CHOIR     /     %d clears"%d.clears,
		"Enter at the red gate after the Crown falls. Defeat both waves and the Cantor.",
		"Leave the violet circle before the chime. Use R to retreat at any time.",
		"",
		feedback if feedback!="" else "M    Toggle sound      /      Time stops while the journal is open."
	])
