extends Control

const C=preload("res://talent_catalog.gd")
const NEED=[0,1,1,2,12]
const EFFECT={"gold":"+1 gold","gold5":"+5 gold","heal":"Restore 6 HP","focus":"Reduce pulse cooldown by 1s","haste":"+1 run speed for 5s","power":"+5 attack for 5s","ward":"Reduce damage by 3 for 5s","barrier":"Shield next hit for 10","impact":"+2 damage this hit","heavy":"+6 damage this hit"}
# Name, requirements (event=count), trigger, effect, interval
const SECRET="""Hundred Bells|kill=100|kill|gold5|4
Red Ledger|contract=35|contract|flasks|2
Rock Whisperer|mine=100|mine|ore|5
Endless Grove|plant=100|plant|wood|4
Last Course|meal=60|meal|barrier|1
First Light|first=250|first|heavy|5
Echo Chamber|second=150|second|power|6
Final Word|third=100|third|focus|2
Colossus|boss_hit=75|boss_hit|heal|5
Crowd Favorite|multi=40|multi|barrier|3
Untouchable|dodge=50|dodge|power|2
Scar Tissue|hurt=150|hurt|ward|6
Thread of Life|low=25|low|barrier|3
Glass Collector|flask=50|flask|ward|1
Nocturne|night=60|night|cores|3
Hermit|solo=120|solo|heal|4
Deep Chorus|clear=10|clear|crests|2
Ringing Anvil|smith=80|smith|iron|2
White Heat|perfect=30|perfect|ingot|3
Open Kitchen|cook=80|cook|salt|2
Wild Crown|hunt=100|hunt|meat|2
Long Summer|farm=120|farm|seed_wheat|2
Night Shift|night_hunt=40|night_hunt|gold5|2
Courier Royal|order=30|order|gold5|1
Caravan Star|journey=20|journey|gold5|1
Four Seasons|crop_wheat=1 crop_berry=1 crop_herb=1 crop_cap=1|farm|herb|3
Tasting Menu|soup=1 skewer=1 pie=1 stew=1 bread=1|meal|heal|1
Field Guide|hare=1 stag=1 boar=1|hunt|hide|4
Gem Compass|ore=2 iron=2 coal=2 salt=2|mine|gold5|6
Royal Exchange|core_sale=1 sigil_sale=1 shard_sale=1 crest_sale=1|crest_sale|gold5|1
Guild Patron|rent=1 member_job=1 lantern=1|member_job|gold5|3
From Scratch|charcoal=3 perfect=3|smelt|coal|3
Winter Pantry|crop_cap=3 soup=3|soup|cap|2
Orchard Oven|crop_berry=3 bread=3|bread|wheat|2
Festival Table|crop_wheat=3 pie=3|pie|berry|2
Garden Remedy|crop_herb=3 stew=3|stew|herb|2
Midnight Supper|night_hunt=5 skewer=5|skewer|meat|3
Moon Market|night=10 core_sale=5|core_sale|gold5|5
Fellowship|party=10 member_job=3|party|focus|3
Two Roads|solo=20 party=20|region|heal|5
Overtone|pulse=20 choir=5|pulse|heavy|4
Counterpoint|dodge=10 third=10|dodge|focus|1
Storm Front|multi=5 boss_hit=10|multi|power|1
Phoenix Song|low=5 clear=1|low|heal|2
Travelling Chef|journey=3 cook=12|journey|pie|1
Estate Agent|rent=5 produce_sale=10|rent|gold5|1
Busy Hands|smith=10 cook=10 farm=10 hunt=10|gather|gold5|8
Trade Winds|order=3 contract=3 lantern=3|contract|ingot|3
Sunken Treasure|clear=3 shard_sale=3|clear|shards|1
Star Gardener|ore=10 farm=10 perfect=5|perfect|seed_cap|1"""
var g
var d
var rows=[]
var by_event={}
var secrets=[]
var page=0
var cursor=0
var buffs={}
var shield=0
var clues={}
var note=""

static func defaults(state):
	var base={"talent_version":1,"secrets0":0,"secrets1":0}
	for i in 65: base["tree"+str(i)]=0
	for line in C.DATA.split("\n"): base["ev_"+line.get_slice("|",0)]=0
	for i in 5: base["slot"+str(i)]=0
	state.merge(base)

static func valid(obj):
	if obj.get("talent_version",1)!=1: return false
	for i in 65:
		var mask=obj.get("tree"+str(i),0)
		if mask>31: return false
		for j in 5:
			if mask&(1<<j) and (mask&NEED[j])!=NEED[j]: return false
	var seen=[]
	for i in 2:
		if obj.get("secrets"+str(i),0)>=1<<25: return false
	for i in 5:
		var slot=obj.get("slot"+str(i),0)
		if slot==0: continue
		if slot>50 or slot in seen or not (obj.get("secrets"+str(int((slot-1)/25.0)),0)&(1<<((slot-1)%25))): return false
		seen.append(slot)
	return true

func build(game):
	g=game
	d=g.data
	defaults(d)
	hide()
	z_index=500
	for line in C.DATA.split("\n"):
		var row=line.split("|")
		if not by_event.has(row[0]): by_event[row[0]]=[]
		by_event[row[0]].append(rows.size())
		rows.append(row)
	for line in SECRET.split("\n"):
		var entry=line.split("|")
		for pair in entry[1].split(" "):
			var event=pair.get_slice("=",0)
			if not clues.has(event): clues[event]=[]
			clues[event].append(secrets.size())
		secrets.append(entry)

func known(i):
	return d["secrets"+str(int(i/25.0))]&(1<<(i%25))

func discover(event):
	for i in clues.get(event,[]):
		if known(i): continue
		var requirements=secrets[i][1].split(" ")
		var ready=true
		for pair in requirements:
			var key=pair.get_slice("=",0)
			if d["ev_"+key]<int(pair.get_slice("=",1)): ready=false
		if ready:
			d["secrets"+str(int(i/25.0))]|=1<<(i%25)
			g.say("Discovered "+secrets[i][0]+"   /   T to equip")

func tick(dt):
	for key in buffs: buffs[key]=maxf(0,buffs[key]-dt)

func up(key):
	return buffs.get(key,0)>0

func reduce():
	var n=shield+3*int(up("ward"))
	shield=0
	return n

func payout(key,interval,count,amount):
	var times=floori(float(count)/interval)-floori(float(count-amount)/interval)
	if times<=0: return 0
	match key:
		"impact": return 2*times
		"heavy": return 6*times
		"power","ward","haste": buffs[key]=5.
		"barrier": shield=10
		"focus": g.burst=maxf(0,g.burst-times)
		"heal": g.hp=minf(100,g.hp+6*times)
		"gold5": d.gold+=5*times
		_: d[key]+=times
	return 0

func fire(event,amount=1):
	if amount<=0 or g==null: return 0
	var counter="ev_"+event
	d[counter]+=amount
	var extra=0
	for r in by_event[event]:
		if r>=20 and r<25 and d.quest!=2: continue
		var key="tree"+str(r)
		if r>=25 and not d[key]:
			d[key]=1
			g.say("Learned "+rows[r][2].get_slice(":",0)+"   /   T")
		for j in 5:
			if d[key]&(1<<j):
				var node=rows[r][j+2].split(":")
				extra+=payout(node[1],int(node[2]),d[counter],amount)
	for j in 5:
		var id=d["slot"+str(j)]
		if id:
			var h=secrets[id-1]
			if h[2]==event: extra+=payout(h[3],int(h[4]),d[counter],amount)
	discover(event)
	return extra

func points(book):
	var practice=book>=5
	var total=0
	var spent=0
	for r in range(book*5 if practice else 0,book*5+5 if practice else 25):
		if practice: total+=d["ev_"+rows[r][0]]
		for j in range(1 if practice else 0,5):
			if d["tree"+str(r)]&(1<<j): spent+=1
	if practice: return int(total/3.0)-spent
	for event in ["kill","gather","hunt","cook","smith","farm","order","member_job","produce_sale"]:
		total+=d["ev_"+event]
	return 5+2*d.contracts+int(total/10.0)-spent

func equipped(id):
	for i in 5:
		if d["slot"+str(i)]==id+1: return i
	return -1

func change(refund):
	if page>=13:
		var id=(page-13)*25+cursor
		if not known(id): return "Complete the clue first."
		var slot=equipped(id)
		if slot>=0: d["slot"+str(slot)]=0
		else:
			for j in 5:
				if not d["slot"+str(j)]:
					d["slot"+str(j)]=id+1
					return "Equipped."
			return "Remove a discovery first."
		return "Unequipped."
	var key="tree"+str(page*5+int(cursor/5.0))
	var j=cursor%5
	var bit=1<<j
	if page==4 and d.quest!=2: return "Earn Mira’s seal first."
	if page>=5 and j==0: return "Learned through practice. Permanent."
	if refund:
		if not (d[key]&bit): return "Unlearned."
		for k in 5:
			if NEED[k]&bit and d[key]&(1<<k): return "Refund dependent skills first."
		d[key]^=bit
		return "Refunded."
	if d[key]&bit: return "Already learned."
	if (d[key]&NEED[j])!=NEED[j]: return "Learn the prerequisites first."
	if points(page)<1: return "Earn another point."
	d[key]|=bit
	return "Learned."

func handle(k):
	note=""
	match k:
		KEY_T,KEY_ESCAPE:
			hide()
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		KEY_Q: page=(page+14)%15
		KEY_E: page=(page+1)%15
		KEY_LEFT: cursor=(cursor+24)%25
		KEY_RIGHT: cursor=(cursor+1)%25
		KEY_UP: cursor=(cursor+20)%25
		KEY_DOWN: cursor=(cursor+5)%25
		KEY_ENTER,KEY_KP_ENTER,KEY_X:
			note=change(k==KEY_X)
			g.save()
	queue_redraw()

func label(x,y,s,font_size=18,color="e2eef4",width=1180):
	var f=ThemeDB.fallback_font
	while font_size>11 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>width: font_size-=1
	draw_string(f,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,width,font_size,Color(color))

func _draw():
	var secret=page>=13
	var start=(page-13)*25
	var gold="ffd582"
	var mint="7fe3c0"
	draw_rect(Rect2(0,0,1280,720),Color("091522fa"))
	label(50,53,"SKILLS    /    %02d   %s"%[page+1,"Discoveries" if secret else C.BOOKS[page]],31,gold)
	label(706,50,"Q / E    Change tree     •     Arrows    Select     •     T / Esc    Close",18)
	var desc=""
	if secret:
		for i in 5:
			var id=d["slot"+str(i)]
			desc+=("—" if not id else secrets[id-1][0])+"      "
		desc="Equipped    /    "+desc
	else:
		desc=C.TYPES[page]+"     •     %d points     •     "%points(page)+("First use teaches each root. Every 3 qualifying actions earn a point." if page>=5 else "Shared points    +2 per contract    +1 per 10 field or trade actions")
	label(50,91,desc,19,mint)
	for i in 25:
		var r=page*5+int(i/5.0)
		var j=i%5
		var x=50+j*240
		var y=120+int(i/5.0)*72
		var learned=known(start+i) if secret else d["tree"+str(r)]&(1<<j)
		var title=(secrets[start+i][0] if learned else "Unknown %02d"%(start+i+1)) if secret else rows[r][j+2].get_slice(":",0)
		var status=("Equipped" if equipped(start+i)>=0 else "Found") if secret else "Learned"
		if not learned: status="Clue" if secret else ["Practice" if page>=5 else "Root","Needs 1","Needs 1","Needs 2","Needs 3 + 4"][j]
		var box=Rect2(x,y,220,60)
		draw_rect(box,Color("21534f" if learned else "172e46"))
		if i==cursor: draw_rect(box,Color(gold),false,3)
		label(x+12,y+25,("%d   "%(j+1) if not secret else "")+title,17,"ffffff",197)
		label(x+12,y+47,status,14,mint if learned else "aac3dc")
	var h=secrets[start+cursor] if secret else rows[page*5+int(cursor/5.0)]
	var item=h.slice(2) if secret else h[cursor%5+2].split(":")
	var trigger=h[2] if secret else h[0]
	var effect=EFFECT.get(item[1],"+1 "+item[1].replace("_"," "))
	label(50,514,rows[by_event[trigger][0]][1]+"    /    Every %s    •    %s"%[item[2],effect],23,gold)
	var progress=""
	if secret:
		for pair in h[1].split(" "):
			var key=pair.get_slice("=",0)
			progress+=rows[by_event[key][0]][1]+"  %d/%s     "%[d["ev_"+key],pair.get_slice("=",1)]
	else:
		progress="%d recorded    •    Next effect in %d qualifying actions once learned"%[d["ev_"+trigger],int(item[2])-d["ev_"+trigger]%int(item[2])]
	label(50,557,progress,18)
	label(50,601,note,18,mint)
	label(50,662,"Enter    Equip / remove discovery     •     Five slots shared between both pages" if secret else "Enter    Learn for 1 point      /      X    Refund      •      Numbers refer to skills in the same row",19)
