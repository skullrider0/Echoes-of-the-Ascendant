extends RefCounted

const ITEMS=["sword","pick","sickle","bread","skewer","soup","stew","pie","flasks","teleport_stones","ore","iron","ingot","coal","cores","wood","herb","berry","wheat","cap","salt","meat","hide","seed_wheat","seed_berry","seed_herb","seed_cap","boots","guard","prism","gold","sigils","shards","crests"]
const LABELS=["Dawn edge","Pickaxe","Sickle","Berry bread","Skewer","Forest soup","Hunter stew","Harvest pie","Healing flask","Teleport stone"]
const DRAW=.65
var g
var slot=0
var timer=0.
var duration=0.
var tools=[]
var rig
var saved=0
var drops=[]

func item(i):
	var id=g.data["quick_%d"%i]
	return ITEMS[id-1] if id else ""

func active():
	return item(slot)

func title(k):
	if not k: return "Empty   ·   I to assign"
	if k=="pick" and not g.data.pick: return "Loaner pick"
	if k in ["iron","ingot"]: return "Iron ore" if k=="iron" else "Iron ingot"
	if k in ITEMS.slice(0,LABELS.size()): return LABELS[ITEMS.find(k)]
	return g.trades.LABELS.get(k,k).capitalize()

func count(k):
	return 1 if k in ["sword","pick"] else g.data.get(k,0)

func portable(k):
	return k!="" and k!="sword" and k not in g.trades.TOOLS

func assign(i,k):
	if (k!="" and (k not in ITEMS or count(k)<=0)): return
	g.data["quick_%d"%i]=ITEMS.find(k)+1
	if slot==i: select(i,true)
	g.save()

func find_slot(k):
	for i in 10:
		if item(i)==k: return i
	return -1

func snapshot():
	var state=g.data.duplicate()
	for d in drops: state[d.key]+=d.qty
	return state

func toss(stack=false):
	var k=active()
	if not portable(k) or count(k)<=0 or g.cd>0: return
	var qty=count(k) if stack else 1
	var start=g.hero.position
	var end=start+Vector3.FORWARD.rotated(Vector3.UP,g.yaw)*1.65
	if g.mine.inside: end=g.mine.clamp_p(end)
	var bag=g.group(g,start+Vector3.UP*1.1)
	g.part(bag,Vector3.ZERO,Vector3(.38,.32,.31),"965934",3)
	g.part(bag,Vector3.UP*.15,Vector3(.29,.07,.26),"efbb60",3)
	g.tag(bag,"E   "+title(k)+"  ×"+str(qty),.48)
	var tween=g.create_tween()
	tween.tween_property(bag,"position",start.lerp(end,.45)+Vector3.UP*1.46,.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(bag,"position",end+Vector3.UP*.17,.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	g.data[k]-=qty
	drops.append({"node":bag,"key":k,"qty":qty,"end":end})
	g.save()

func pickup():
	var nearest=null
	var distance=2.4
	for d in drops:
		var gap=d.end.distance_to(g.hero.position)
		if gap<distance:
			distance=gap
			nearest=d
	if nearest==null: return false
	g.data[nearest.key]+=nearest.qty
	g.say("Recovered %d × %s"%[nearest.qty,title(nearest.key)])
	nearest.node.queue_free()
	drops.erase(nearest)
	g.save()
	return true

func build(game):
	g=game
	equip()

func make_sickle(grip):
	var p=g.group(grip,Vector3.ZERO)
	g.part(p,Vector3.UP*.13,Vector3(.057,.56,.057),"936141",3)
	for i in 9:
		var angle=i*.32
		var pt=Vector3(.218-.218*cos(angle),.405+.218*sin(angle),0)
		g.part(p,pt,Vector3(.075-i*.005,.092,.036),"c6e3f5").rotation.z=-angle
	return p

func equip():
	if rig!=g.hero:
		rig=g.hero
		if tools.is_empty(): tools=[g.mine.hand_pick,make_sickle(g.hand)]
		tools.resize(2)
		tools.append(g.mine.tool(rig.sword))
		tools.append(make_sickle(rig.sword))
	for grip in [rig.sword,g.hand]:
		for i in 8: grip.get_child(i).visible=active()=="sword"
	for i in 4: tools[i].visible=active()==ITEMS[i%2+1]

func select(i,force=false):
	if not force and (g.cd>0 or i==slot): return
	if item(i)=="sickle" and not g.data.sickle:
		g.say("Craft a sickle at the smithy first.")
		return
	slot=i
	duration=DRAW if active()=="sword" else (.28 if active() in ["pick","sickle"] else 0.)
	timer=duration
	g.buffered=false
	g.combo=-1
	g.trail.clear()
	equip()

func cycle(step):
	var i=posmod(slot+step,10)
	for n in 10:
		if count(item(i))>0: break
		i=posmod(i+step,10)
	select(i)

func animate(dt):
	if rig!=g.hero: equip()
	if timer<=0: return
	timer=maxf(0,timer-dt)
	var amt=smoothstep(0.,1.,timer/duration)
	g.hand.position.y-=.76*amt
	g.hand.rotate_x(-1.4*amt)
	rig.sword.rotate_x(-1.54*amt)
	rig.arms[1][0].rotation.x-=.54*amt

func use():
	if timer>0 or g.cd>0: return
	var k=active()
	if not k: g.menu_ui.key(KEY_I)
	elif k=="sword":
		if not g.mine.inside: g.begin_cut(false)
		else: g.say("Select the pickaxe to mine.")
	elif k=="pick":
		if g.mine.inside: g.begin_cut(false)
		else: g.say("Find a stone seam inside Copperlight Mine.")
	elif k=="sickle":
		if g.target in g.trades.objects and g.target.has("key") and not g.trades.mineral(g.target.key):
			g.trades.use(g.target)
		else: g.say("Approach a wild plant.")
	elif k in g.trades.MEALS:
		g.trades.eat(g.trades.MEALS.find(k))
		g.say(g.trades.note)
	elif k=="flasks": g.menu_ui.key(KEY_H)
	elif k!="teleport_stones":
		if portable(k): toss(Input.is_key_pressed(KEY_SHIFT))
		else: g.say("Passive gear is already equipped.")
	elif g.mine.inside or g.choir.wave: g.say("Return outside to travel.")
	else: g.menu_ui.key(KEY_TAB)
