extends RefCounted

const BASE={"lantern_step":0,"lantern_choice":0,"lantern_path":0,"lantern_sales":0,"lantern_target":0,"lantern_runs":0}
const PATH=[Vector3(2,0,17),Vector3(2,0,30),Vector3(20,0,30),Vector3(43,0,28),Vector3(62,0,27)]
const TITLES=["A light on the pass","The last cart","One furnace, two fires","A fair price","The broken sluice","A shadow over Vesper","Lantern watch","Relief kitchen","The night shift"]
const LINES=[
	"Nell   “My sister is stuck at Copperlight. The last supply cart never made it.”",
	"Nell   “Stay close. If we lose sight of each other, I’ll wait on the road.”",
	"Mira   “Only one furnace is hot. Whose shipment do we forge first?”",
	"Pip   “Sunstead will pay for monster cores. Sell two there to fund the next convoy.”",
	"Kite   “Slimes have dammed the brook. Draw out their Regent and break the siege.”",
	"Jun   “The survivors all describe the same red lanterns. Follow them to the Count.”",
	"Kite   “The sluice is flooding again. We need another patrol.”",
	"Jun   “The night crew is cold and hungry. Can you spare two forest soups?”",
	"Mira   “We need three ingots for the next shift. I’ll pay in coin and supplies.”"]
const PAY=[0,18,26,32,45,70,38,30,36]
var g
var d
var courier
var label

static func valid(obj):
	var s=obj.get("lantern_step",0)
	var path=obj.get("lantern_path",0)
	var choice=obj.get("lantern_choice",0)
	return s<TITLES.size() and path<PATH.size() and (s<2 or path==4) and (choice==0 if s<3 else choice in [1,2]) and obj.get("lantern_sales",0)<=2

func build(game):
	g=game
	d=g.data
	d.merge(BASE)
	courier=g.Rig.new()
	g.add_child(courier)
	courier.build(g,"af774b","379488",2)
	courier.armed=false
	courier.position=PATH[d.lantern_path]
	label=g.tag(courier,"Nell   /   Courier",2.4)
	courier.visible=d.lantern_step==1

func tick(dt):
	if d.lantern_step!=1 or d.lantern_path==4: return
	var gap=g.hero.position.distance_to(courier.position)
	var move=gap<9 and not g.choir.wave
	label.text="Nell   /   "+("On the road" if move else "Waiting for you")
	if move:
		var goal=PATH[d.lantern_path+1]
		var v=goal-courier.position
		courier.rotation.y=atan2(-v.x,-v.z)
		courier.position=courier.position.move_toward(goal,dt*4.1)
		if courier.position==goal:
			d.lantern_path+=1
			if d.lantern_path==4:
				label.text="Nell   /   Safe at Copperlight"
				g.say("Nell   “You got me here. Tell the guild my sister is safe.”")
			g.save()
	courier.pose(dt,move,0.,0,-1.)

func trade(site,item,n):
	if d.lantern_step==3 and site==0 and item==0:
		d.lantern_sales=mini(2,d.lantern_sales+n)

func objective():
	match d.lantern_step:
		0: return "Begin at the Bellflower guild desk"
		1:
			if d.lantern_path==4: return "Report Nell’s arrival at any guild"
			return "Escort Nell to Copperlight   •   %d/4   •   %dm away"%[d.lantern_path,roundi(g.hero.position.distance_to(courier.position))]
		2: return "Deliver iron %d/2 and herbs %d/3 to any guild"%[d.iron,d.herb]
		3: return "Sell cores at Sunstead %d/2   •   Report there"%d.lantern_sales
		4,6: return "Defeat the Dew Regent in Glasswind" if d.dew_wins<d.lantern_target else "Report the Regent’s fall at any guild"
		5: return "Defeat Count Vesper in his castle" if d.vesper_wins<d.lantern_target else "Report the Count’s fall at any guild"
		7: return "Deliver forest soup %d/2 to any guild"%d.soup
	return "Deliver ingots %d/3 to any guild"%d.ingot

func ready():
	match d.lantern_step:
		0: return true
		1: return d.lantern_path==4
		2: return d.iron>=2 and d.herb>=3
		3: return d.lantern_sales==2
		4,6: return d.dew_wins>=d.lantern_target
		5: return d.vesper_wins>=d.lantern_target
		7: return d.soup>=2
	return d.ingot>=3

func reward():
	var s=d.lantern_step
	var bonus=["","","+2 ingots or +3 flasks","+1 teleport stone","+1 flask","+2 teleport stones","+1 ingot","+2 flasks","+1 teleport stone"][s]
	return "Escort Nell from the village square" if not s else "%d gold    %s    •    1 public contract"%[PAY[s],bonus]

func submit(choice=0):
	var c=g.card
	var s=d.lantern_step
	if not c.at_counter() or (s==0 and c.branch!=0) or (s==3 and c.branch!=1):
		c.message="Visit the "+("Bellflower" if s==0 else ("Sunstead" if s==3 else "nearest"))+" guild counter."
	elif not ready(): c.message=objective()
	elif s==2 and choice not in [1,2]: c.message="Choose a shipment."
	else:
		match s:
			1: courier.hide()
			2:
				d.iron-=2
				d.herb-=3
				d.lantern_choice=choice
				if choice==1: d.ingot+=2
				else: d.flasks+=3
			3,8: d.teleport_stones+=1
			4: d.flasks+=1
			5: d.teleport_stones+=2
			6: d.ingot+=1
			7:
				d.soup-=2
				d.flasks+=2
		if s==8: d.ingot-=3
		if s>=6: d.lantern_runs+=1
		if s:
			d.contracts+=1
			d.gold+=PAY[s]
		d.lantern_step=6 if s==8 else s+1
		if d.lantern_step in [4,6]: d.lantern_target=d.dew_wins+1
		if d.lantern_step==5: d.lantern_target=d.vesper_wins+1
		if not s: courier.show()
		c.message="Nell is waiting south of the hall." if not s else TITLES[s]+" completed   •   +%dg"%PAY[s]
		g.save()
	c.refresh()

func page(book):
	var s=d.lantern_step
	book.row(0,TITLES[s],"Chapter %d / 5"%s if s in [1,2,3,4,5] else ("Prologue" if not s else "Repeatable   •   %d done"%d.lantern_runs),true)
	book.ink(355,359,LINES[s],19,book.INK,830)
	book.ink(355,413,objective(),22,book.INK,830)
	book.ink(355,461,reward(),18,book.INK,830)
	book.ink(355,507,"Forge tools speed up Mira’s jobs. Clinic supplies add 6 HP to Jun’s field medicine." if s==2 else ["","Mira remembers your help. Her independent jobs now finish work steps faster.","Jun remembers your help. Her field medicine now restores 6 extra HP."][d.lantern_choice],17,book.INK,830)
