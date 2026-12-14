extends RefCounted

var origin
var center
var members=[]
var phase=0.
var alarm=0.
var retreat=Vector3.ZERO
var route=0
const PATH=[Vector3(9,0,-3),Vector3(6,0,8),Vector3(-7,0,6),Vector3(-8,0,-6)]

func _init(p):
	origin=p
	center=p

func update(hero,dt):
	if hero.distance_squared_to(origin)>3600: return
	phase+=dt
	alarm=maxf(0.,alarm-dt)
	for f in members:
		if not f.a.visible: continue
		if f.fear>0 or hero.distance_to(f.a.position)<5.:
			alarm=3.6
			retreat=(center-hero).normalized()
			if retreat==Vector3.ZERO: retreat=Vector3.FORWARD
	if alarm>0:
		var away=center+retreat*4.8*dt
		if away.distance_to(origin)>15: retreat=retreat.rotated(Vector3.UP,1.7)
		center=origin+(away-origin).limit_length(15.)
	elif fmod(phase,18.)>4.:
		var next=origin+PATH[route]
		center=center.move_toward(next,1.32*dt)
		if center.distance_to(next)<.2: route=(route+1)%PATH.size()
	for i in members.size():
		var f=members[i]
		if not f.a.visible: continue
		var offset=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/members.size())*(2.8+i%2*1.4)
		var goal=center+offset+Vector3(sin(phase*.52+i),0,cos(phase*.36+i))*.53
		for other in members:
			if other==f or not other.a.visible: continue
			var diff=f.a.position-other.a.position
			if diff.length()<1.9: goal+=diff.normalized()*(1.9-diff.length())
		f.goal=goal
