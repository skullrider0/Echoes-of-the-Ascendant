extends RefCounted

const Design=preload("res://appearance.gd")
const Rig=preload("res://adventurer.gd")
var g
var screen
var viewport
var camera
var preview
var draft
var choice=0
var angle=PI
var zoom=false
var typing=false
var intro=false
var equipped=[]



func build(world):
	g=world
	screen=g.panel(58,31,1164,658,"f6edcf")
	screen.get_parent().color=Color("091626ff")
	screen.add_theme_font_size_override("font_size",18)
	var container=SubViewportContainer.new()
	screen.get_parent().add_child(container)
	container.position=Vector2(611,20)
	viewport=SubViewport.new()
	viewport.own_world_3d=true
	viewport.size=Vector2i(532,616)
	container.add_child(viewport)
	camera=Camera3D.new()
	viewport.add_child(camera)
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.background_color=Color("263c58")
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("fff5ee")
	camera.environment.ambient_light_energy=.65
	var sun=DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.rotation_degrees=Vector3(-32,-28,0)
	g.part(viewport,Vector3.DOWN*.066,Vector3(1.77,.145,1.77),"7fa8bc",3)
	screen.get_parent().hide()
	equipped=signature()

func signature():
	return [g.data.coat,g.data.guard,g.data.boots,g.data.prism,g.data.blade]

func sync(force=false):
	if not force and equipped==signature(): return
	equipped=signature()
	var old=g.hero
	var n=Rig.new()
	g.add_child(n)
	n.position=old.position
	n.rotation=old.rotation
	n.visible=old.visible
	n.build(g,"ffffff","ffffff",0,g.data)
	g.hero=n
	old.hide()
	old.queue_free()
	g.trail.clear()
	var cuff=g.hand.get_child(9)
	cuff.mesh.material.albedo_color=Color("b1c7d6" if g.data.guard else (Design.COATS[g.data.look14] if not g.data.coat else ["","b08465","839aba","74b6b7","b6c3de"][g.data.coat]))

func opened():
	return screen.get_parent().visible

func open():
	draft=g.data.duplicate()
	angle=PI
	choice=0
	typing=false
	zoom=false
	screen.get_parent().show()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	rebuild()

func finish_intro():
	if intro:
		intro=false
		g.data.introduced=true
		g.save()
		g.menu_ui.tutorial()

func close():
	screen.get_parent().hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if g.menu_ui.guide>=0 else Input.MOUSE_MODE_CAPTURED
	if preview!=null:
		preview.queue_free()
		preview=null

func rebuild():
	if preview!=null:
		preview.hide()
		preview.queue_free()
	preview=Rig.new()
	viewport.add_child(preview)
	preview.build(g,"ffffff","ffffff",0,draft)
	preview.rotation.y=angle
	frame_view()
	refresh()

func raven():
	var options={1:0,2:0,3:4,4:0,5:0,6:1,7:1,8:0,9:8,14:2,15:1,16:1,17:1}
	for i in options: draft["look"+str(i)]=options[i]
	angle=PI-.33
	zoom=true
	rebuild()

func frame_view():
	var scale=preview.scale.y
	camera.position=Vector3(0,1.596 if zoom else .997,1.29 if zoom else 3.37)*scale
	camera.fov=34 if zoom else 39

func animate(dt):

	preview.pose(dt,false,0.,0,-1.)

func refresh():
	var lines=["A T E L I E R      /      "+draft.adventurer_name+("▏" if typing else "     •     N   Rename")]
	for i in Design.FIELDS.size():
		var idx=draft["look"+str(i)]
		lines.append(("◆   " if i==choice else "      ")+Design.FIELDS[i]+"    /    "+Design.OPTIONS[i][idx])
	lines.append("Type a name, then press Enter." if typing else "↑ ↓   Select    ← →   Change    Q / E   Turn    Tab   Zoom")
	lines.append("Esc   Return to options" if typing else "Enter   Save look          Esc   Discard")
	screen.text=""

func handle(event):
	var key=event.keycode
	if typing:
		if key in [KEY_ESCAPE,KEY_ENTER,KEY_KP_ENTER]:
			typing=false
			draft.adventurer_name=draft.adventurer_name.strip_edges()
			if draft.adventurer_name=="": draft.adventurer_name=g.data.adventurer_name
		elif key==KEY_BACKSPACE: draft.adventurer_name=draft.adventurer_name.left(-1)
		elif event.unicode>=32 and event.unicode!=127 and draft.adventurer_name.length()<16:
			draft.adventurer_name+=String.chr(event.unicode)
		refresh()
		return
	match key:
		KEY_N: typing=true
		KEY_ESCAPE:
			finish_intro()
			close()
		KEY_ENTER,KEY_KP_ENTER:
			for i in Design.FIELDS.size(): g.data["look"+str(i)]=draft["look"+str(i)]
			g.data.adventurer_name=draft.adventurer_name
			sync(true)
			finish_intro()
			g.save()
			close()
		KEY_UP,KEY_DOWN: choice=posmod(choice+(1 if key==KEY_DOWN else -1),Design.FIELDS.size())
		KEY_LEFT,KEY_RIGHT:
			var k="look"+str(choice)
			draft[k]=posmod(draft[k]+(1 if key==KEY_RIGHT else -1),Design.OPTIONS[choice].size())
			rebuild()
		KEY_TAB:
			zoom=not zoom
			frame_view()
		KEY_Q,KEY_E:
			angle+=PI/8*(1 if key==KEY_Q else -1)
			preview.rotation.y=angle
	refresh()
