extends RefCounted

# Additive schema. Missing fields in an original save keep their defaults.
const EXTRA={"schema":1,"gold":0,"blade":0,"coat":0,"flasks":2,"kite":0,"pip":0,"bond":0,"clears":0,"hour":8.0,"orders":0,"shared":false,"muted":false}
var blocked=false
var message=""

func fail(reason):
	blocked=true
	message=reason
	return false

func load_into(path,state):
	state.merge(EXTRA)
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
		if state[key] is bool:
			if not value is bool: return fail("Invalid flag in save.")
		else:
			if not (value is float or value is int) or not is_finite(value) or value<0 or value>100000000:
				return fail("Invalid number in save.")
			if key!="hour":
				if value!=floor(value): return fail("Invalid count in save.")
				obj[key]=int(value)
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
			if rank>4: return "Already at maximum rank."
			if d.ore<rank or d.cores<rank or d.gold<rank*4: return "Gather more ore, cores or gold."
			d.ore-=rank
			d.cores-=rank
			d.gold-=rank*4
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
			d.gold+=12
			return "Lantern order filled  •  +12 gold"
	return ""

static func recipe(rank):
	if rank>=4: return "MAX"
	return "%d ore + %d cores + %dg"%[rank+1,rank+1,(rank+1)*4]

static func journal(d,feedback):
	var rows=[["You",d.kills],["Kite",d.kite],["Pip_07",d.pip]]
	rows.sort_custom(func(a,b): return a[1]>b[1])
	var ranks=""
	for i in 3: ranks+="  %d.  %s    %d     "%[i+1,rows[i][0],rows[i][1]]
	return "\n".join([
		"B E L L F L O W E R      /      GUILD JOURNAL                                      J    Close",
		"",
		"PACK       %d gold     •     %d sky ore     •     %d cores     •     %d flasks"%[d.gold,d.ore,d.cores,d.flasks],
		"",
		"FIELD FORGE      /      Gear equips immediately after tempering",
		"1    Dawn edge  +%d     /    +5 damage per rank             %s"%[d.blade,recipe(d.blade)],
		"2    Starweave  +%d    /    −2 damage taken per rank    %s"%[d.coat,recipe(d.coat)],
		"3    Buy a flask    /    6 gold       •       H to restore 45 HP in the field",
		"4    Fill a lantern order    /    2 ore for 12 gold       •       %d delivered"%d.orders,
		"",
		"GUILD HUNT     /     Credited defeats",
		ranks,
		"Kite   •   %d shared kills   /   At 5, Kite gains +5 damage"%d.bond,
		"",
		"THE SUNKEN CHOIR     /     %d clears"%d.clears,
		"Enter at the red gate after the Crown falls. Defeat both waves and the Cantor.",
		"Leave the violet circle before the chime. Use R to retreat at any time.",
		"",
		feedback if feedback!="" else "M    Toggle sound      /      Time stops while the journal is open."
	])
