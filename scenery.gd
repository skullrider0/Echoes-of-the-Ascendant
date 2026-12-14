extends RefCounted

# Keep decoration independent of the gameplay RNG and outside the combat lane.
static func dress(world,env,sun):
	var sky=env.sky.sky_material
	sky.sky_top_color=Color("4385d9")
	sky.sky_horizon_color=Color("ffeacc")
	sky.sky_curve=.21
	env.fog_light_color=Color("ffebdc")
	env.fog_density=.006
	sun.light_color=Color("fff3db")
	sun.light_energy=1.07
	var rng=RandomNumberGenerator.new()
	rng.seed=842
	for house in world.walls:
		for s in [-1,1]:
			for y in [0.25,1.45,2.03,2.57,3.72]:
				var width=1.23 if y>1. and y<3. else 3.
				var x=2. if width<2. else 1.5
				world.part(house,Vector3(s*x,y,2.69),Vector3(width,.093,.14),"593443")
			world.part(house,Vector3(s*2,2,2.7),Vector3(.08,1.14,.09),"593443")
			world.part(house,Vector3(s*.83,1.22,2.72),Vector3(.16,2.44,.18),"593443")
			world.part(house,Vector3(s*1.04,2.02,2.89),Vector3(.29,.5,.29),"ff855e",3)
			world.part(house,Vector3(s*1.04,2.32,2.89),Vector3(.33,.13,.33),"37253b",2)
		world.part(house,Vector3(0,2.64,2.86),Vector3(2.68,.15,1.16),"32405f").rotation.x=.22
		world.part(house,Vector3(.39,1.12,2.7),Vector3.ONE*.125,"ffc458",1)
		world.part(house,Vector3(-1.91,5,-1.2),Vector3(.72,2.35,.68),"78404a")
	for i in 58:
		for s in [-1,1]:
			var x=s*rng.randf_range(1.65,2.13)
			var v=Vector3(x,.014,i-28.6)
			var p=world.part(world,v,Vector3(rng.randf_range(.31,.65),.047,.79),"d9b687" if i%2 else "ebd2aa",3)
			p.rotation.y=rng.randf_range(-.3,.3)
	for s in [-1,1]:
		for z in [-16,-7,1,10,20]:
			var tree=world.group(world,Vector3(s*rng.randf_range(14.,21.),0,z))
			world.part(tree,Vector3.UP*2,Vector3(.51,4.4,.5),"634154",3).rotation.z=s*.13
			for i in 7:
				var v=Vector3(1.68*sin(i*2.4),4.2+.29*i,1.42*cos(i*2.4))
				world.part(tree,v,Vector3(4.2,2.65,3.6),["ec82a8","ffacc9","ffd2da"][int(i/3.)],1)
			for i in 20:
				var v=Vector3(rng.randf_range(-4,4),.029,rng.randf_range(-4,4))
				world.part(tree,v,Vector3(.23,.027,.12),"ffd0da",3).rotation.y=i
		for i in 3:
			world.part(world,Vector3(s*(1.42+i*.38),4.15,-23),Vector3(.25,1.25-i*.17,.09),"f7db98",3)
