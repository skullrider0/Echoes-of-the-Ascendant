extends "res://icons.gd"
var trades

func _draw():
	var t=trades
	if t.page not in [1,2]:
		supplies()
		return
	var smith=t.page==1
	var list=t.FORGE if smith else t.COOK
	var here=t.near_station(t.page-1)
	text_at(30,44,"BELLFLOWER   /   "+("SMITHY" if smith else "KITCHEN"),23,GOLD)
	text_at(631,41,"←  →    Browse       •       B    Close",16)
	text_at(30,78,"Level %d     •     %d gold     •     "%[t.rank("smith" if smith else "cook"),t.d.gold]+("Choose a recipe by number" if here else "Preview only    /    Visit the "+t.stations[t.page-1].title),17,SEA)
	for i in list.size():
		var r=list[i]
		var x=29+int(i%2)*462
		var y=98+int(i/2.)*105
		var affordable=true
		var costs=[]
		for k in r[1]:
			if t.d[k]<r[1][k]: affordable=false
			costs.append("%s %d/%d"%[t.title(k),t.d[k],r[1][k]])
		var own=r[0] in t.TOOLS and t.d[r[0]]
		var ready=affordable and here and not own and (r[0]!="prism" or t.rank("smith")>=3)
		plate(x,y,447,95,"183b44" if ready else "182b44")
		plate(x+12,y+12,70,70,"102034")
		icon(r[0],x+47,y+47,60)
		text_at(x+97,y+27,"%d    %s"%[i+1,t.title(r[0])],19,GOLD,230)
		text_at(x+338,y+26,"%.1f s"%t.seconds(t.page,i),15,"adc5d7")
		text_at(x+97,y+54,"    •    ".join(costs),16,SEA if affordable else "f3b797",339)
		text_at(x+97,y+78,"Equipped" if own else r[2],15,WHITE,338)
	if smith: text_at(506,451,"8    Precision smelt",18,GOLD)
	else: text_at(506,350,"Cook Lv 4 doubles portions.",17)
	if t.busy>0:
		plate(30,538,910,13,"263957")
		plate(30,538,maxf(1,910*(1.-t.busy/t.total)),13,SEA)
		text_at(30,588,"Crafting  •  "+t.title(list[t.job][0])+"     %.1f s     /     Esc cancels"%t.busy,18,GOLD)
	else:
		text_at(30,590,t.note if t.note else "Ingredients show held / required. Choose a number to begin.",17,WHITE,909)

func supplies():
	var t=trades
	var d=t.d
	text_at(30,46,["Gathering","","","Meal pack","Hunting and orders"][t.page],26,GOLD)
	text_at(30,82,"Gather Lv %d     ·     Hunt Lv %d     ·     Smith Lv %d     ·     Cook Lv %d     ·     %dg"%[t.rank("gather"),t.rank("hunt"),t.rank("smith"),t.rank("cook"),d.gold],17,SEA)
	text_at(30,122,t.inventory(t.SUPPLIES.slice(0,5)),16,WHITE,900)
	text_at(30,151,t.inventory(["wheat","cap","salt","meat","hide","ingot","ore","cores"]),16,WHITE,900)
	if t.page==0:
		for i in 8:
			var k=t.SUPPLIES[i]
			var x=30+i%2*462
			var y=180+int(i/2.)*90
			var sources=[]
			if t.mineral(k): sources.append("Copperlight Mine   ·   East of Bellflower")
			if k in ["cap","herb"]: sources.append("Fernwood")
			if k in ["wheat","wood","berry"]: sources.append("Bellflower")
			for j in 8:
				if k in t.PATCHES[j]: sources.append(t.MAP.NAMES[j])
			plate(x,y,447,80,"194941" if t.track==k else "182b44")
			text_at(x+17,y+32,str(i+1)+"     "+t.title(k),19,GOLD)
			text_at(x+17,y+60,", ".join(sources),15,WHITE,411)
			text_at(x+339,y+32,"Tracking" if t.track==k else "Track",16,SEA)
	elif t.page==3:
		for i in 5:
			var k=t.MEALS[i]
			var y=174+i*74
			plate(30,y,910,67,"182b44")
			icon(k,74,y+33)
			text_at(118,y+41,t.title(k)+"  × "+str(d[k]),19,GOLD)
			text_at(366,y+41,t.BENEFITS[i],16)
			text_at(833,y+41,"Eat" if d[k] else "Empty",16,SEA)
		text_at(30,566,"Duration %ds   ·   Cooldown %ds   ·   Eating replaces your current effect."%[90+10*(t.rank("cook")-1),ceili(t.meal_cd)],16)
	else:
		for i in 3:
			var y=180+i*80
			var k=["hare","stag","boar"][i]
			plate(30,y,910,70,"194941" if t.track==k else "182b44")
			text_at(55,y+42,t.title(k),19,GOLD)
			text_at(220,y+42,["Bellflower, Amber Bazaar, Windmill Downs","Hartfield, Frostwatch, Firefly Grove, Starfall Ruins","Sunspire Quarry, Reedwater, Ashen Keep"][i],17)
			text_at(833,y+42,"Track",16,SEA)
		plate(30,445,910,87,"3c3540")
		text_at(52,481,"Bellflower order %d   ·   Deliver for 25 gold"%(d.deliveries+1),19,GOLD)
		text_at(52,512,["Mira   ·   2 ingots","Jun   ·   2 berry breads","Pip   ·   2 hides and 2 meat","Kite   ·   1 forest soup and 1 roast skewer"][d.deliveries%4])
	text_at(30,599,t.note if t.note else "Click a row to select it. Close the book to resume.",16,SEA,905)
