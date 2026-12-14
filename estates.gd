extends RefCounted

const LOTS=["Honeyfield","Orchard Hill","Moonrise Vale","Deltabank"]
const POS=[Vector3(184,0,72),Vector3(-184,0,72),Vector3(72,0,-184),Vector3(-76,0,184)]
const PRICE=[35,75,120,150]
const CREWS=["Ren","Tala","Orrin"]
const RATES=[16,28,48]
const HOUR=20.0
const AWAY_LIMIT=480
const SPEED=[1.,1.6,2.5]
const PROJECT=["","Cottage","Extra beds","Spring well","Farm shop","Glasshouse","Guild hall"]
const KEYS=["","house","beds","well","shop","glass","hall"]
const OFFSET=[Vector3.ZERO,Vector3(-4,0,-3),Vector3(3,0,3),Vector3(7,0,5),Vector3(-5,0,5),Vector3(3,0,-2),Vector3(0,0,-13)]
const CROPS=["wheat","berry","herb","cap"]
const TITLES=["Wheat","Berry","Herb","Mushroom"]
const TIME=[45,65,75,90]
const PAY=[3,4,5,6]
const FIELDS={"owned":1,"house":3,"beds":1,"well":1,"shop":1,"glass":1,"tile":3,"worker":3,"job":6,"hall":2,"stores":40,"seconds":300,"rent":300,"period":59,"duration":300,"labor":1000,"favor":3}
var g
var d
var art=preload("res://estate_art.gd").new()
var objects=[]
var plots=[]
var workers=[]
var menu
var current=0
var selected=0
var chosen=0
var farm=false
var pending=-1
var message=""
var elapsed=0.

static func key(i,name):
	return "lot%d_%s"%[i,name]

static func defaults(state):
	if not state.has("estate_version"): state.estate_version=2
	state.merge({"away_enabled":false,"away_since":0})
	if not state.has("farming"): state.farming=0
	for k in CROPS:
		if not state.has("seed_"+k): state["seed_"+k]=0
	for i in 4:
		for k in FIELDS:
			if not state.has(key(i,k)): state[key(i,k)]=0
		for n in 6:
			for k in ["crop","wet","age"]:
				var field=key(i,k+str(n))
				if not state.has(field): state[field]=0

static func valid(state):
	if state.get("estate_version",1) not in [1,2]: return false
	var busy=[]
	for i in 4:
		for k in FIELDS:
			if state.get(key(i,k),0)>FIELDS[k]: return false
		var worker=state.get(key(i,"worker"),0)
		var job=state.get(key(i,"job"),0)
		var left=state.get(key(i,"seconds"),0)
		if (worker>0)!=(job>0) or (worker>0)!=(left>0): return false
		if worker:
			if worker in busy or (job!=6 and not state.get(key(i,"owned"),0)): return false
			if state.get(key(i,KEYS[job]),0)>=FIELDS[KEYS[job]]: return false
			busy.append(worker)
		for n in 6:
			if state.get(key(i,"crop"+str(n)),0)>4 or state.get(key(i,"wet"+str(n)),0)>1 or state.get(key(i,"age"+str(n)),0)>90: return false
	return true

static func reserved(pos):
	for v in POS:
		if abs(pos.x-v.x)<16 and pos.z-v.z> -23 and pos.z-v.z<15: return true
	return false

func val(i,k):
	return d[key(i,k)]

func put(i,k,v):
	d[key(i,k)]=v

func count(i):
	return 6 if val(i,"beds") else 2

func level():
	return mini(10,1+int(d.farming/4.))

func build(world):
	g=world
	d=g.data
	art.g=g
	defaults(d)
	menu=g.panel(145,44,990,632,"ffefcf")
	menu.get_parent().color=Color("10192bfc")
	menu.add_theme_font_size_override("font_size",18)
	menu.get_parent().hide()
	for i in 4:
		var board=art.board(POS[i]+Vector3(0,0,7),LOTS[i])
		objects.append({"a":board,"lot":i,"bed":-1,"title":LOTS[i]+"   /   Manage land"})
		g.part(g,POS[i]+Vector3.UP*.016,Vector3(18,.026,17),"9db965")
		for s in [-1,1]:
			for j in 6:
				var x=s*(1.85+j*1.36)
				art.timber(g,POS[i]+Vector3(x,0,8.1),.93)
				if j<5:
					g.part(g,POS[i]+Vector3(x+s*.68,.58,8.1),Vector3(1.41,.13,.12),"a15e3b")
		if i<3: workers.append(art.builder(i))
		plots.append({"house":null,"beds":[],"site":null,"sign":null,"facilities":[]})
		for n in 6:
			var bed=art.bed(POS[i]+Vector3(1.5+(n%2)*3,0,-2+int(n/2.)*2.75))
			var entry={"a":bed,"lot":i,"bed":n,"title":"","phase":-1,"plant":null,"label":g.tag(bed,"",1.58)}
			entry.label.visibility_range_end=8
			plots[i].beds.append(entry)
			objects.append(entry)
		refresh_land(i)
		if val(i,"job"): show_work(i)

func refresh_land(i):
	var p=plots[i]
	if p.house!=null:
		g.walls.erase(p.house)
		p.house.queue_free()
		p.house=null
	if val(i,"house"):
		p.house=art.cottage(POS[i]+OFFSET[1],val(i,"house"),val(i,"tile"))
		g.towns.style(p.house,i)
		g.walls.append(p.house)
		var v=g.hero.position-p.house.position
		if abs(v.x)<3 and abs(v.z)<3.5: g.hero.position=POS[i]+Vector3.BACK*5
	for facility in p.facilities: facility.queue_free()
	p.facilities.clear()
	for j in [3,4,5]:
		if val(i,KEYS[j]): p.facilities.append(art.facility(POS[i]+OFFSET[j],j))
	for n in 6:
		p.beds[n].a.visible=val(i,"owned")==1 and n<count(i)
		refresh_bed(i,n)

func refresh_bed(i,n):
	var b=plots[i].beds[n]
	var k=val(i,"crop"+str(n))-1
	var phase=-1
	if k<0:
		b.title="Plant "+TITLES[chosen]
		b.label.text="Bed %d   /   Empty"%(n+1)
	else:
		var left=TIME[k]-val(i,"age"+str(n))
		var wet=val(i,"wet"+str(n))
		phase=3 if left<=0 else int(3.*(TIME[k]-left)/TIME[k])
		var status="Ripe" if left<=0 else ("%ds"%ceili(left/(2. if val(i,"glass") else 1.)) if wet else "Needs water")
		b.title=("Harvest " if left<=0 else ("Check " if wet else "Water "))+TITLES[k]
		b.label.text=TITLES[k]+"   /   "+status
	b.a.get_child(0).mesh.material.albedo_color=Color("513529" if val(i,"wet"+str(n)) else "956949")
	if phase!=b.phase:
		if b.plant!=null: b.plant.queue_free()
		b.phase=phase
		b.plant=art.plants(b.a,k,phase) if phase>=0 else null

func use(obj):
	var i=obj.lot
	var n=obj.bed
	if n<0:
		current=i
		open()
		return
	if not val(i,"owned") or n>=count(i): return
	var suffix=str(n)
	var crop=val(i,"crop"+suffix)-1
	if crop<0:
		var seed="seed_"+CROPS[chosen]
		if d[seed]<1:
			g.say("Out of seed. P → Tab opens farm supplies.")
			return
		d[seed]-=1
		put(i,"crop"+suffix,chosen+1)
		put(i,"wet"+suffix,val(i,"well"))
		g.say(TITLES[chosen]+" planted. "+("Well connected." if val(i,"well") else "Press E again to water."))
	elif val(i,"age"+suffix)>=TIME[crop]:
		var amount=3+int(level()>=3)+int(level()>=6)+int(g.trades.bonus(5))
		d[CROPS[crop]]+=amount
		d.farming+=1
		g.talents.fire("farm")
		g.talents.fire("crop_"+CROPS[crop])
		g.card.record("farming")
		for k in ["crop","wet","age"]: put(i,k+suffix,0)
		g.say("Farming Lv %d   /   +%d %s"%( [level(),amount,TITLES[crop]] ))
		g.tone(660)
	elif not val(i,"wet"+suffix):
		put(i,"wet"+suffix,1)
		g.say("Watered. This crop will grow until harvest.")
	else:
		g.say(plots[i].beds[n].label.text)
		return
	refresh_bed(i,n)
	g.save()

func busy(w):
	for i in 4:
		if val(i,"worker")==w+1: return i
	return -1

func price(i,j,_w):
	if j==6:
		var tier=val(i,"hall")+1
		return [(65+10*i)*tier,5*tier,2*tier,95*tier]
	var rank=val(i,"house")+1 if j==1 else 1
	return [[PRICE[i],0,0,0],[32*rank,3*rank,rank-1,50*rank],[20,3,0,35],[35,2,1,55],[45,4,1,65],[65,5,2,90]][j].duplicate()

# One bill per job. Actual duration uses the same whole-second clock as construction.
func invoice(i,j,w):
	var cost=price(i,j,w)
	var duration=ceili(cost[3]/SPEED[w])
	var labor=ceili(duration*RATES[w]/HOUR)
	return {"base":cost[0],"wood":cost[1],"bars":cost[2],"duration":duration,"labor":labor,"total":cost[0]+labor}

func quote(i,j,w):
	if j==0: return "Buy deed for %dg   /   Includes 2 beds and 2 seeds of each kind"%PRICE[i]
	var bill=invoice(i,j,w)
	return "%.2fh  •  %dg labor + %dg base = %dg    /    %d wood   %d bars"%[bill.duration/HOUR,bill.labor,bill.base,bill.total,bill.wood,bill.bars]

func rent_rate(i):
	return 3*val(i,"house")*(i+1)+val(i,"favor")

func resume_away(now):
	if not d.away_enabled or d.away_since<=0 or g.ledger.blocked: return
	var duration=clampi(now-d.away_since,0,AWAY_LIMIT)
	d.away_since=0
	if duration>0:
		tick(float(duration))
		g.say("Property report   /   %.2f game hours elapsed while away."%(duration/HOUR))
	g.save()

func purchase(i,j,w):
	if j==0 and val(i,"owned"): return "Already owned."
	if j>0:
		if j==6:
			if g.towns.members()<=val(i,"hall"): return "Recruit %d guild members first."%(val(i,"hall")+1)
		elif not val(i,"owned"): return "Purchase the deed first."
		if val(i,"job"): return "This plot already has a project in progress."
		if val(i,KEYS[j])>=FIELDS[KEYS[j]]: return "Already completed."
		if j==5 and not val(i,"beds"): return "Expand the beds before adding glass."
		if busy(w)>=0: return CREWS[w]+" is working at "+LOTS[busy(w)]+"."
	var cost=invoice(i,j,w)
	var total=cost.total
	if d.gold<total or d.wood<cost.wood or d.ingot<cost.bars: return "Insufficient gold, wood or ingots."
	d.gold-=total
	d.wood-=cost.wood
	d.ingot-=cost.bars
	if j==0:
		put(i,"owned",1)
		for k in CROPS: d["seed_"+k]+=2
		refresh_land(i)
	else:
		put(i,"job",j)
		put(i,"worker",w+1)
		put(i,"seconds",cost.duration)
		put(i,"duration",cost.duration)
		put(i,"labor",cost.labor)
		show_work(i)
	g.save()
	g.tone(590)
	return "Deed registered. Press 0 to visit." if not j else CREWS[w]+" started work. Close the menu to advance time."

func show_work(i):
	var p=plots[i]
	var w=val(i,"worker")-1
	p.site=art.scaffold(POS[i]+OFFSET[val(i,"job")]+Vector3.BACK*1.3)
	var a=workers[w]
	a.show()
	a.position=p.site.position+Vector3.BACK*.85
	p.sign=g.tag(a,CREWS[w],2.47)

func finish(i):
	var p=plots[i]
	var j=val(i,"job")
	workers[val(i,"worker")-1].hide()
	p.sign.queue_free()
	p.site.queue_free()
	put(i,KEYS[j],val(i,KEYS[j])+1)
	for k in ["worker","job","seconds","duration","labor"]: put(i,k,0)
	if j==3:
		for n in count(i):
			if val(i,"crop"+str(n)): put(i,"wet"+str(n),1)
	refresh_land(i)
	if j==6: g.towns.rebuild(i)
	g.say(LOTS[i]+"   /   "+PROJECT[j]+" completed!")
	g.tone(790)
	g.save()

func tick(dt):
	elapsed+=dt
	for i in 4:
		var worker=val(i,"worker")
		if worker:
			var a=workers[worker-1]
			a.position.x=plots[i].site.position.x+sin(g.t*1.5)*1.04
			a.pose(dt,true,0.,0,fmod(g.t*1.27,1.))
			plots[i].sign.text="%s   /   %s   %ds"%[CREWS[worker-1],PROJECT[val(i,"job")],val(i,"seconds")]
	while elapsed>=1.:
		elapsed-=1.
		for i in 4:
			if not val(i,"owned") and not val(i,"job"): continue
			if val(i,"house") and val(i,"rent")<300:
				put(i,"period",(val(i,"period")+1)%60)
				if not val(i,"period"): put(i,"rent",mini(300,val(i,"rent")+rent_rate(i)))
			if val(i,"job"):
				put(i,"seconds",val(i,"seconds")-1)
				if val(i,"seconds")==0: finish(i)
			for n in count(i):
				var k=val(i,"crop"+str(n))-1
				var field="age"+str(n)
				if k>=0 and val(i,"wet"+str(n)) and val(i,field)<TIME[k]:
					put(i,field,mini(TIME[k],val(i,field)+1+val(i,"glass")))
					refresh_bed(i,n)

func opened():
	return menu.get_parent().visible

func open():
	message=""
	pending=-1
	farm=false
	menu.get_parent().show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()

func close():
	pending=-1
	menu.get_parent().hide()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func handle(button):
	var i=current
	message=""
	if pending>=0:
		if button in [KEY_ENTER,KEY_KP_ENTER]:
			message=purchase(i,pending,selected)
		else: message="Quote canceled. Nothing charged."
		pending=-1
	elif button in [KEY_P,KEY_ESCAPE,KEY_E]:
		close()
		return
	elif button in [KEY_LEFT,KEY_RIGHT]:
		current=posmod(i+(1 if button==KEY_RIGHT else -1),4)
	elif button==KEY_G and not farm:
		if val(i,"hall")>=2: message="Maximum guild hall tier."
		elif g.towns.members()<=val(i,"hall"): message="Recruit %d member(s) through friendship first."%(val(i,"hall")+1)
		elif val(i,"job") or busy(selected)>=0: message="Plot or builder busy. Check 2 for other builders."
		else: pending=6
	elif button==KEY_O:
		d.away_enabled=not d.away_enabled
		d.away_since=0
		message="Away progress enabled for up to one game day." if d.away_enabled else "Away progress disabled."
		g.save()
	elif button==KEY_TAB:
		farm=not farm
	elif button==KEY_0:
		if not val(i,"owned") and not val(i,"hall"): message="Buy a deed or complete a guild hall first."
		elif g.choir.wave or g.cabin.inside(): message="Step outside before traveling."
		else:
			close()
			g.choir.warp(POS[i]+Vector3.BACK*6 if val(i,"owned") else POS[i]+OFFSET[6]+Vector3.BACK*5)
			g.target=null
			return
	elif farm:
		if button>=KEY_1 and button<=KEY_4:
			chosen=button-KEY_1
			for lot in 4:
				for n in count(lot): refresh_bed(lot,n)
			message=TITLES[chosen]+" selected for all empty beds."
		elif button==KEY_5:
			if d.gold<4: message="You need 4 gold."
			else:
				d.gold-=4
				d["seed_"+CROPS[chosen]]+=4
				message="Purchased four "+TITLES[chosen]+" seeds."
				g.save()
		elif button==KEY_6:
			if not val(i,"shop"): message="Build a farm shop on this plot first."
			elif d[CROPS[chosen]]<1: message="No "+TITLES[chosen]+" in your pack."
			else:
				d[CROPS[chosen]]-=1
				d.gold+=PAY[chosen]
				g.talents.fire("produce_sale")
				message="Sold one "+TITLES[chosen]+" for %dg."%PAY[chosen]
				g.save()
	elif button==KEY_1:
		if not val(i,"owned"): pending=0
		else: message="You own this property."
	elif button==KEY_2: selected=(selected+1)%3
	elif KEY_3<=button and button<=KEY_7:
		var j=button-KEY_2
		if not val(i,"owned"): message="Purchase this property first."
		elif val(i,"job"): message="Wait for the current project to finish."
		elif val(i,KEYS[j])>=FIELDS[KEYS[j]]: message="Already built."
		elif busy(selected)>=0: message="Crew unavailable. Press 2 to select another."
		elif j==5 and not val(i,"beds"): message="Build extra beds first."
		else: pending=j
	elif button==KEY_8:
		if val(i,"house"):
			put(i,"tile",(val(i,"tile")+1)%4)
			refresh_land(i)
			g.save()
		else: message="Build a cottage first."
	elif button==KEY_9:
		message="Collected %dg in rent."%val(i,"rent")
		d.gold+=val(i,"rent")
		if val(i,"rent")>0: g.talents.fire("rent")
		put(i,"rent",0)
		g.save()
	refresh()

func refresh():
	var i=current
	var own=val(i,"owned")
	var job=val(i,"job")
	var rows=["BELLFLOWER    /    "+("FARMING" if farm else "LAND OFFICE")+"          ←  →   Plot      Tab   Switch page      0   Visit      P   Close",
		"","%d / 4     %s     •     %s            %dg     /     %d wood     /     %d ingots"%[i+1,LOTS[i],"Owned" if own else "For sale",d.gold,d.wood,d.ingot],
		"Project   /   "+("%s with %s   •   %ds remaining"%[PROJECT[job],CREWS[val(i,"worker")-1],val(i,"seconds")] if job else "None")+"    •    O   Away progress "+("ON" if d.away_enabled else "OFF"),""]
	if job:
		var duration=val(i,"duration")
		rows[4]="Prepaid   /   %.2f of %.2f hours worked    •    %dg labor"%[(duration-val(i,"seconds"))/HOUR,duration/HOUR,val(i,"labor")] if duration else "Original contract prepaid. No new charges."
	if farm:
		rows.append("Farming Lv %d   /   %d harvests     •     Select with 1–4. Crops go into your cooking pack."%[level(),d.farming])
		for k in 4:
			rows.append("%s %d    %-14s    %d seeds     /     %d in pack     /     %ds base     /     Sells for %dg"%[">" if k==chosen else " ",k+1,TITLES[k],d["seed_"+CROPS[k]],d[CROPS[k]],TIME[k],PAY[k]])
		rows.append("5    Buy 4 selected seeds for 4g       6    Sell one selected item through this plot’s shop")
		rows.append("")
		rows.append("At a bed, E plants the selected seed. E again waters it. E harvests when ripe.")
		if own:
			for n in range(0,count(i),2):
				rows.append(plots[i].beds[n].label.text+"          /          "+plots[i].beds[n+1].label.text)
		else: rows.append("Buy the deed on the land page for two beds and starter seeds.")
	else:
		rows.append("1    "+("Deed held" if own else quote(i,0,selected))+"     •     Rent %dg per cottage tier per minute"%((i+1)*3))
		rows.append("2    Choose builder    /    20 seconds = 1 game hour. Labor rounds up once.")
		var crew=[]
		for w in 3:
			var location=busy(w)
			crew.append("%s%s  %dg/h  %.1f×  %s"%["> " if w==selected else "",CREWS[w],RATES[w],SPEED[w],"Free" if location<0 else "Busy"])
		rows.append("       ".join(crew))
		rows.append("")
		for j in range(1,6):
			var built=val(i,KEYS[j])>=FIELDS[KEYS[j]]
			var desc=["","Tier "+str(val(i,"house")+1),"6 beds","Auto water","Sell crops","2× growth"][j]
			rows.append("%d   %s    /    %s"%[j+2,PROJECT[j],"Completed" if built else desc+"    •    "+quote(i,j,selected)])
		rows.append("G    %s    •    Tier %d/2    •    %d %s stored    /    %s"%[g.towns.HALLS[i],val(i,"hall"),val(i,"stores"),g.towns.REWARDS[i],g.towns.NAMES[i]])
		rows.append("8    Change roof color free       9    Collect rent   %dg / 300g"%val(i,"rent"))
	rows.append("")
	if pending>=0:
		rows.append(("Deed" if pending==0 else PROJECT[pending])+"   /   "+quote(i,pending,selected))
		rows.append(("Enter   Confirm deed" if pending==0 else "Enter   Prepay %s at %dg/hour   •   %ds build"%[CREWS[selected],RATES[selected],invoice(i,pending,selected).duration])+"     •     Any other key cancels")
	else: rows.append(message if message!="" else "E at the cottage door to visit your tenant.   /   Rent now %dg per minute."%rent_rate(i))
	menu.text="\n".join(rows)
