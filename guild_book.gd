extends "res://icons.gd"
const TABS=["Guild Card","Quests","Trophies","Services","Party","Records"]
const INK="442d20"
var card
var page=0
var font=SystemFont.new()

func _ready():
	font.font_names=PackedStringArray(["Liberation Serif","DejaVu Serif","Georgia","Times New Roman","Noto Serif"])

func ink(x,y,s,px=21,c=INK,w=865,center=false):
	while px>11 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w: px-=1
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,w,px,Color(c))

func row(i,title,value="",active=false):
	var y=275+i*53
	plate(339,y,870,46,"77512438" if active else "fff0bc31",3)
	ink(358,y+30,title,20,INK,540)
	ink(916,y+30,value,18,INK,275,true)

func seal(center,r,rank):
	for j in 5:
		draw_circle(center,r-j*5,Color(["715332","ecce8e","342d23","ba975a","465046"][j]),true,-1,true)
	for i in 66:
		var dir=Vector2.RIGHT.rotated(i*TAU/66)
		draw_line(center+dir*(r-11),center+dir.rotated(.038)*(r-3),Color("ebcf86"),3,true)
	draw_arc(center,r*.67,0,TAU,72,Color("cfb47a"),2,true)
	ink(center.x-r,center.y+r*.29,rank,int(r*.87),"ffe4a3",r*2,true)

func _draw():
	var d=card.d
	var g=card.g
	var rank=card.rank_name()
	var office=card.desks[card.branch].place+" Branch" if card.branch>=0 else "Personal register"
	draw_rect(Rect2(0,0,1280,720),Color("211f1dfa"))
	draw_rect(Rect2(10,10,1260,700),Color("8f784f"),false,1)
	for x in [11,1269]:
		for y in [11,709]: poly([[x-9,y],[x,y-9],[x+9,y],[x,y+9]],GOLD)
	seal(Vector2(73,64),40,"✦")
	ink(136,60,"A D V E N T U R E R S ’   G U I L D",29,"efd396")
	ink(137,94,"Bellflower Vale   ·   "+office,19,"c6b89d")
	ink(837,51,"Contracts             Gold",18,"c6b89d")
	ink(837,86,"%d                     %d"%[d.contracts,d.gold],24,"f0dfbb")
	for i in 6:
		ink(34+i*202,153,TABS[i],23,"ffe6aa" if i==page else "bbb09f",202,true)
		if page==i: line([63+i*202,169],[209+i*202,169],GOLD,2)
	line([30,172],[1250,172],"7c6845",1)
	seal(Vector2(158,323),111,rank)
	ink(24,487,"Rank "+rank,30,"ffeac1",268,true)
	ink(24,524,"Bellsmith" if d.quest==2 else "Wanderer",21,"d7c398",268,true)
	ink(24,563,"Level "+str(card.level()),20,"d7c398",268,true)
	plate(308,200,930,481,"100e0b")
	plate(305,195,930,481,"be9d68")
	plate(311,201,918,469,"e0c593")
	var rng=RandomNumberGenerator.new()
	rng.seed=108
	for i in 3200:
		var v=Vector2(rng.randf_range(311,1226),rng.randf_range(202,670))
		draw_line(v,v+Vector2(rng.randf_range(1,5),.3),Color("60361217"),1.3)
	ink(341,247,d.adventurer_name if page==0 else ("Lantern Road" if page==6 else TABS[page]),31)
	line([339,263],[1209,263],"917244",1)
	match page:
		6: g.story.page(self)
		0:
			ink(345,304,"Registered adventurer     ·     "+office)
			ink(345,345,"%d public contracts     ·     %d guild members     ·     %d skill points"%[d.contracts,g.towns.members(),card.points()])
			var next=mini(6,card.RANKS.find(rank)+1)
			ink(345,405,"Toward rank "+card.RANKS[next] if rank!="S" else "Highest rank reached",23)
			plate(345,429,636,14,"937345",2)
			plate(345,429,maxf(1,636*(1. if rank=="S" else (d.contracts%6)/6.)),14,"523522",2)
			ink(1006,446,"%d / %d jobs"%[d.contracts,next*6] if rank!="S" else "Complete",18)
			row(4,"Swordcraft  %d     ·     Warding  %d     ·     Prospecting  %d"%[d.swordcraft,d.warding,d.prospecting],"Services   ›",true)
			row(5,"%d foes slain     ·     %d clears     ·     %d deliveries"%[d.kills,d.clears,d.deliveries],"Records   ›",true)
		1:
			for i in 6:
				row(i,card.JOBS[i]+"   × "+str(card.goal(i)),str(card.pay(i))+" gold    ·    "+("Active" if d.assignment==i+1 else ("Accept" if card.at_counter() and not d.assignment else "Preview")),d.assignment==i+1 or (card.at_counter() and not d.assignment))
		2:
			for i in 4: row(i,g.towns.ITEMS[i],"%d in pack"%d[g.towns.LOOT[i]])
			row(4,"Hollow Crown","Defeated" if d.won else "Unclaimed")
			row(5,"Sunken Choir","%d clears"%d.clears)
		3:
			for i in 3: row(i,card.SKILLS[i]+"     "+["+2 attack","−1 damage taken","+1 ore"][i],"%d / 5    ·    Learn"%d[card.SKILLS[i].to_lower()],true)
			row(3,"Teleport stone    ·    %d in pack"%d.teleport_stones,"Buy    ·    %dg"%g.roads.PRICE,true)
			row(4,"Available points",str(card.points()))
			row(5,"Earn one point every two contracts","Maximum 15")
		4:
			for i in 4: row(i,g.social.NAMES[i],g.social.objective(i))
			row(5,"Party management","Open roster   ›",true)
		5:
			for i in 6: row(i,["Foes slain","Gathering","Hunting","Smithing","Cooking","Farm harvests"][i],str(d[["kills","gather","hunt","smith","cook","farming"][i]]))
	var note=card.message if card.message else (card.summary() if d.assignment else ("Choose a quest at the counter." if card.at_counter() else "Enter a public hall to accept quests."))
	if page==6: note=card.message if card.message else "This story runs alongside your regular contract."
	if card.dropping: note="Return this quest without payment?"
	ink(343,636,note,18,INK,552 if d.assignment else 860)
