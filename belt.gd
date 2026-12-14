extends RefCounted

const ITEMS=["sword","pick","sickle","bread","skewer","soup","stew","pie","flasks","teleport_stones"]
const LABELS=["Dawn edge","Pickaxe","Sickle","Berry bread","Skewer","Forest soup","Hunter stew","Harvest pie","Healing flask","Teleport stone"]
const DRAW=.65
var g
var slot=0
var timer=0.
var duration=0.
var tools=[]
var rig
var saved=0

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
		for i in 8: grip.get_child(i).visible=slot==0
	for i in 4: tools[i].visible=slot==i%2+1

func select(i,force=false):
	if not force and (g.cd>0 or i==slot): return
	if i==2 and not g.data.sickle:
		g.say("Craft a sickle at the smithy first.")
		return
	slot=i
	duration=DRAW if slot==0 else (.28 if slot<3 else 0.)
	timer=duration
	g.buffered=false
	g.combo=-1
	g.trail.clear()
	equip()

func cycle(step):
	var i=posmod(slot+step,10)
	if i==2 and not g.data.sickle: i+=step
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
	if slot==0:
		if not g.mine.inside: g.begin_cut(false)
		else: g.say("Select the pickaxe to mine.")
	elif slot==1:
		if g.mine.inside: g.begin_cut(false)
		else: g.say("Find a stone seam inside Copperlight Mine.")
	elif slot==2:
		if g.target in g.trades.objects and g.target.has("key") and not g.trades.mineral(g.target.key):
			g.trades.use(g.target)
		else: g.say("Approach a wild plant.")
	elif slot<=7:
		g.trades.eat(slot-3)
		g.say(g.trades.note)
	elif slot==8: g.menu_ui.key(KEY_H)
	elif g.mine.inside or g.choir.wave: g.say("Return outside to travel.")
	else: g.menu_ui.key(KEY_TAB)
