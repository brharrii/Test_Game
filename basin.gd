extends Node3D


const SAVE = "user://first_echo.cfg"
const SPAWN = Vector3(0, 0.03, 14)
const BELL = Vector3(-1.9, 0.95, 1)
const FORK = Vector3(0, 1, -6)
const RELIC = Vector3(0, 1, -21)
var body := CharacterBody3D.new()
var eye := Camera3D.new()
var beast := Node3D.new()
var shard := Node3D.new()
var span := Node3D.new()
var floating: Array[Node3D] = []
var eyes: Array[MeshInstance3D] = []
var materials := {}
var known := false
var held := false
var raised := false
var danger := 0
var mode := "title"
var time := 0.0
var wait := 0.0
var notice := 0.0
var pulse_time := 0.0
var wave: MeshInstance3D
var hint: Label
var message: Label
var status: Label
var panel: ColorRect
var title: Label
var copy: Label
var reticle: Label
var fatigue := 1.0
var walking_test := false
var disturbed := false
var testing := OS.get_cmdline_args().has("--self-test")

func material(hex: String) -> StandardMaterial3D:
	if not materials.has(hex):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(hex.trim_prefix("+"))
		if hex.begins_with("+"):
			m.emission_enabled = true
			m.emission = m.albedo_color
			m.emission_energy_multiplier = 1.4
		materials[hex] = m
	return materials[hex]

func mesh(parent: Node, shape: Mesh, pos: Vector3, size: Vector3, col: String) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = shape
	obj.material_override = material(col)
	parent.add_child(obj)
	obj.position = pos
	obj.scale = size
	return obj

func barrier(parent: Node, pos: Vector3, size: Vector3):
	var wall := StaticBody3D.new()
	parent.add_child(wall)
	wall.position = pos
	var hit := CollisionShape3D.new()
	hit.shape = BoxShape3D.new()
	hit.shape.size = size
	wall.add_child(hit)

func box(pos: Vector3, size: Vector3, col: String, solid := false, parent: Node = self) -> MeshInstance3D:
	if solid:
		barrier(parent, pos, size)
	return mesh(parent, BoxMesh.new(), pos, size, col)

func spike(pos: Vector3, size: Vector3, col: String, parent: Node = self, taper := 0.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.radial_segments = 6
	c.top_radius = taper
	c.bottom_radius = 1
	c.height = 1
	return mesh(parent, c, pos, size, col)

func rock(pos: Vector3, size: Vector3, col: String, parent: Node = self) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radial_segments = 7
	s.rings = 3
	return mesh(parent, s, pos, size, col)

func light(pos: Vector3, col: String, radius: float, power: float, parent: Node = self):
	var l := OmniLight3D.new()
	parent.add_child(l)
	l.position = pos
	l.light_color = Color(col)
	l.omni_range = radius
	l.light_energy = power

func _ready():
	seed(1468)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f6caaa")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b4bbde")
	env.ambient_light_energy = 0.52
	env.fog_enabled = true
	env.fog_light_color = Color("927998")
	env.fog_density = 0.024
	var sky := WorldEnvironment.new()
	sky.environment = env
	add_child(sky)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-39, -145, 0)
	sun.light_color = Color("ffd6ac")
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	landscape()
	ship()
	puzzle()
	animal()
	add_child(body)
	var hit := CollisionShape3D.new()
	hit.shape = CapsuleShape3D.new()
	hit.shape.radius = 0.32
	hit.shape.height = 1.8
	body.add_child(hit)
	hit.position.y = 0.9
	body.add_child(eye)
	eye.position.y = 1.58
	eye.fov = 72
	var cfg := ConfigFile.new()
	if not testing and cfg.load(SAVE) == OK:
		known = cfg.get_value("memory","echo",false)
	interface()
	reset_life()
	menu("title","Stranded in the Arcane","THE FIRST ECHO     /     CRASH BASIN\n\nPress Enter to awaken")
	if testing:
		verify()
	elif OS.get_cmdline_args().has("--test-journal"):
		var sample := ConfigFile.new()
		sample.set_value("memory","echo",true)
		var path := "user://echo_%d.cfg" % Time.get_ticks_usec()
		assert(sample.save(path)==OK)
		sample.clear()
		assert(sample.load(path)==OK and sample.get_value("memory","echo"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		print("PASS: journal storage")
		get_tree().quit()

func landscape():
	box(Vector3(0,-3,5), Vector3(18,6,24), "31504b", true)
	box(Vector3(0,-3,-21), Vector3(18,6,12), "31504b", true)
	box(Vector3(0,-7,-11),Vector3(60,0.2,20),"+28566e")
	for side in [-1,1]:
		barrier(self,Vector3(side*9.5,4,-5), Vector3(1,16,48))
		for i in 22:
			var p := Vector3(side*randf_range(10,14),0,16-i*2.1)
			rock(p,Vector3(8,randf_range(6,17),7),"273047").rotation.z = randf_range(-0.4,0.4)
			tree(p + Vector3(-side*2.5,2,0),randf_range(6,14))
	barrier(self,Vector3(0,3,-27),Vector3(20,8,1))
	for i in 28:
		spike(Vector3(randf_range(-40,40),2,randf_range(-65,-34)),Vector3(6,randf_range(14,52),6),"403958").rotation.z = randf_range(-0.22,0.22)
	rock(Vector3(8,14,-49),Vector3(13,13,13),"+ffba83")
	for i in 320:
		var x := randf_range(-8.8,8.8)
		var z := randf_range(-26,7)
		if absf(x)<1.6 or (z < -7 and z > -15) or (z>5 and absf(x)<4):
			continue
		var p := Vector3(x,0,z)
		if i%7 == 0:
			rock(p, Vector3(1.3,0.6,1),"384350")
		for j in 3:
			spike(p+Vector3(j*0.09,0.16,0),Vector3(0.09,randf_range(0.32,0.95),0.06),["448671","276960","71945f"][j]).rotation.z = (j-1)*0.55
		if i%4 == 0:
			rock(p+Vector3(0,0.45,0),Vector3(0.32,0.18,0.32),"+f99661")
	for p in [Vector3(-5,0,3),Vector3(6,0,0),Vector3(-6,0,-5),Vector3(5,0,-17),Vector3(-5,0,-23)]:
		tree(p,8)
		barrier(self,p+Vector3.UP*3,Vector3(1,6,1))

func tree(p: Vector3, h: float):
	spike(p+Vector3.UP*h*0.5,Vector3(0.86,h,0.83),"292139",self,0.28)
	for i in 5:
		var a := i*TAU/5
		var v := Vector3(cos(a),0,sin(a))
		spike(p+v*0.7+Vector3.UP*0.5,Vector3(0.45,2,0.45),"292139").rotation = Vector3(0,-a,0.9)
		var q := p+v*1.5+Vector3.UP*(h*0.77+i*0.44)
		rock(q,Vector3(5,2.6,5),["673354","9b455e","452d50"][i%3])
		spike(q-Vector3.UP*1.6,Vector3(0.04,3,0.04),"+f48664")

func ship():
	box(Vector3(0,0.01,11),Vector3(6,0.05,11),"242839",true)
	box(Vector3(0,4,11),Vector3(6,0.3,11),"293045",true)
	box(Vector3(0,2,16),Vector3(6,4,0.4),"353748",true)
	for s in [-1,1]:
		box(Vector3(3*s,2,11),Vector3(0.3,4,11),"384054",true)
		box(Vector3(s*1.3,0.046,11),Vector3(0.08,0.01,10.8),"ce8b47")
		for i in 6:
			var z := 15.6-2*i
			box(Vector3(s*2.69,2,z),Vector3(0.42,4,0.28),"191f2e",true)
			box(Vector3(s*2.47,1.3,z),Vector3(0.03,0.2,0.29),"da803d")
			box(Vector3(s*2.2,3.53,z),Vector3(1.8,0.4,0.3),"141927").rotation.z = -s*0.74
			box(Vector3(0,3.82,z),Vector3(4,0.25,0.27),"181c29")
			box(Vector3(0,0.04,z),Vector3(5.6,0.01,0.045),"0a101a")
		for i in 6:
			box(Vector3(s*(1+i*0.31),1.85,12),Vector3(0.09,3.7,0.12),"101722",true)
		box(Vector3(s*2.3,0.51,14),Vector3(1.1,0.9,2.8),"50576a",true)
		for i in 4:
			box(Vector3(s*2.5,1,5.6-i*0.35),Vector3(0.45,randf_range(2,4),0.3),"41404c").rotation.z = s*randf_range(-0.6,0.6)
	box(Vector3(-2,1.15,9),Vector3(1.5,1,0.52),"202432",true)
	box(Vector3(-2,1.23,9.27),Vector3(1.24,0.63,0.03),"030609")
	var sign := Label3D.new()
	add_child(sign)
	sign.text = "PENAL TRANSIT    /    07\nRESTRAINT CONTROL"
	sign.position = Vector3(-2,1.9,9.3)
	sign.pixel_size = 0.0019
	sign.font_size = 50
	light(Vector3(0,2,13),"84bfff",6,1.1)
	light(Vector3(0,2,6),"ffd8ab",7,2.1)

func puzzle():
	add_child(shard)
	shard.position = BELL
	rock(BELL-Vector3.UP,Vector3(2,1.55,2),"33283f")
	for i in [-1,0,1]:
		spike(Vector3(i*0.29,0,0),Vector3(0.19,1.15,0.19),"+50edd9",shard).rotation.z = -i*0.32
	light(BELL+Vector3.UP,"3effed",5,2)
	for i in 4:
		floating.append(rock(BELL+Vector3(cos(i*1.57),0,sin(i*1.57)),Vector3(0.4,0.33,0.4),"575268"))
	for z in [-6,-16]:
		for s in [-1,1]:
			var p := Vector3(s*1.85,0,z)
			box(p+Vector3.UP*1.4,Vector3(0.75,2.8,0.85),"42384c",true)
			box(p+Vector3.UP*2.6,Vector3(1,0.24,1),"916856")
			spike(p+Vector3.UP*3.1,Vector3(0.4,1,0.4),"292539")
			for j in 3:
				box(p+Vector3.UP*(1.1+j*0.23),Vector3(0.78,0.055,0.88),"+43e1ce")
	add_child(span)
	for i in 8:
		box(Vector3(0,-0.35,-7.5-i),Vector3(3,0.7,0.97),"56495c",false,span)
		for s in [-1,1]:
			box(Vector3(s*1.32,0,-7.5-i),Vector3(0.05,0.02,0.96),"+50edd9",false,span)
	# The moving stones are decorative until level with the bank.
	barrier(span,Vector3(0,-0.4,-11),Vector3(3,0.8,8))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.94
	ring.outer_radius = 1
	wave = mesh(self,ring,BELL,Vector3.ONE,"+64efee")
	for i in 15:
		var a := i*TAU/16
		var p := RELIC+Vector3(3*sin(a),2+3*cos(a),0)
		box(p,Vector3(1.06,0.75,1.4),"846250").rotation.z = -a
		box(p+Vector3(0,0,0.72),Vector3(0.6,0.11,0.06),"+ffc983").rotation.z = -a
	spike(RELIC,Vector3(0.64,2.5,0.64),"302342",self,0.42)
	light(RELIC+Vector3.UP,"ff8645",6,2)

func animal():
	add_child(beast)
	rock(Vector3(0,0.84,0),Vector3(1.05,1.2,2),"211b32",beast)
	rock(Vector3(0,1.24,-0.8),Vector3(0.94,0.89,0.85),"bd9378",beast)
	for s in [-1,1]:
		spike(Vector3(s*0.48,1.87,-0.8),Vector3(0.14,1.25,0.14),"e1ad79",beast).rotation.z = -s*0.46
		eyes.append(rock(Vector3(s*0.22,1.33,-1.15),Vector3(0.21,0.14,0.16),"+ffba60",beast))
		for z in [-0.58,0.58]:
			spike(Vector3(0.37*s,0.44,z),Vector3(0.13,1.11,0.13),"201932",beast,0.64).rotation.z = s*0.18

func label(parent: Node, y: int, size: int, color: String) -> Label:
	var l := Label.new()
	parent.add_child(l)
	l.position = Vector2(0,y)
	l.size = Vector2(1280,50)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(color))
	l.add_theme_color_override("font_shadow_color",Color("121121"))
	l.add_theme_constant_override("shadow_offset_y",2)
	return l

func interface():
	var hud := CanvasLayer.new()
	add_child(hud)
	status = label(hud,26,16,"ffe2ba")
	message = label(hud,520,22,"ffeedb")
	hint = label(hud,643,19,"98ffea")
	reticle = label(hud,342,24,"ffffff")
	reticle.text = "·"
	panel = ColorRect.new()
	hud.add_child(panel)
	panel.size = Vector2(1280,720)
	panel.color = Color(0.025,0.032,0.069,0.76)
	title = label(panel,218,56,"ffe3b8")
	copy = label(panel,332,21,"d2f2ea")

func menu(state: String, heading: String, lines: String):
	mode = state
	panel.visible = state != "play"
	title.text = heading
	copy.text = lines
	for l in [hint,message,status,reticle]:
		l.visible = not panel.visible
	if not testing:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if panel.visible else Input.MOUSE_MODE_CAPTURED

func reset_life():
	body.position = SPAWN
	body.rotation = Vector3.ZERO
	body.velocity = Vector3.ZERO
	eye.rotation = Vector3(-0.13,0,0)
	shard.show()
	held = false
	raised = false
	span.position.y = -5
	beast.position = Vector3(4.6,0,-4)
	danger = 0
	fatigue = 1.0
	wait = 0
	pulse_time = 0
	disturbed = false
	wave.hide()
	for e in eyes:
		e.material_override = material("+ffba60")

func say(line: String):
	message.text = line
	notice = 4.0

func _unhandled_input(event):
	if mode == "play" and event is InputEventMouseMotion:
		body.rotate_y(-event.relative.x*0.0023)
		eye.rotation.x = clampf(eye.rotation.x-event.relative.y*0.0023,-1.48,1.48)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and mode == "play":
		cast()
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key = event.physical_keycode
	if mode != "play":
		if key == KEY_Q and mode in ["pause","end","title","death"]:
			get_tree().quit()
		elif key == KEY_ENTER or (key in [KEY_ESCAPE,KEY_J] and mode in ["pause","journal"]):
			if mode in ["death","title","end"]:
				reset_life()
				say("Prisoner 07     /     The lock hangs open. No voices. No engines.")
			menu("play","","")
		return
	match key:
		KEY_ESCAPE:
			menu("pause","Paused","WASD   Move     /     Shift   Run     /     Space   Jump\nE   Examine     /     Left click   Sound crystal     /     J   Journal\n\nEnter   Resume        Q   Quit and end this life")
		KEY_J:
			var note := "The transport is silent. I woke alone in cell 07."
			if known:
				note += "\n\nResonance     /     The crystal's note lifts nearby stone.\nThe horned animal heard it too. Each note makes it bolder."
			menu("journal","Field notes",note+"\n\nJ   Close")
		KEY_E:
			interact()
		KEY_SPACE:
			if body.is_on_floor():
				body.velocity.y = 6.0

func nearby(p: Vector3, radius := 2.8) -> bool:
	return eye.global_position.distance_to(p)<radius

func prompt() -> String:
	if nearby(Vector3(-2,1.3,9.3)):
		return "E    Inspect restraint control"
	if not held and nearby(BELL):
		return "E    Take the singing crystal"
	if nearby(RELIC):
		return "E    Read the marks on the ring"
	if nearby(FORK,3.4):
		return "The bands in the stone hum softly."
	return ""

func interact():
	if nearby(Vector3(-2,1.3,9.3)):
		say("The backup cell is intact. Even the emergency circuit is dead.")
	elif not held and nearby(BELL):
		held = true
		shard.hide()
		say("A faint vibration runs up your arm.     Left click to sound the crystal.")
	elif nearby(RELIC):
		menu("end","Another wreck","Under the lichen, a harness built for six limbs.\nSomeone reached this world long before my transport.\n\nEnd of the first playable scene     /     Enter   Replay      Q   Quit")

func cast():
	if not held or wait>0:
		return
	wait = 1.1
	danger += 1
	pulse_time = 0.8
	wave.position = body.position+Vector3.UP*0.55
	wave.show()
	disturbed = nearby(BELL,4.0)
	if not testing:
		chime(270)
	if not known:
		known = true
		var cfg := ConfigFile.new()
		cfg.set_value("memory","echo",true)
		if not testing and cfg.save(SAVE)!=OK:
			push_warning("Could not save the echo observation.")
	if nearby(FORK,3.4):
		raised = true
		say("The stones rise in answer.")
	else:
		say("The sound carries. Something turns toward you.")
	if danger>=2:
		for e in eyes:
			e.material_override = material("+ff2515")
		say("The animal lowers its horns.")

func chime(hz: float):
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(44100)
	for i in 22050:
		var t := i/22050.0
		var a := TAU*hz*t
		data.encode_s16(i*2,int(5500*(sin(a)+0.45*sin(2.012*a)+0.32*sin(3*a))*exp(-4*t)*minf(t*40,1)))
	sound.data = data
	var speaker := AudioStreamPlayer.new()
	add_child(speaker)
	speaker.stream = sound
	speaker.finished.connect(speaker.queue_free)
	speaker.play()

func _physics_process(dt: float):
	if mode != "play":
		return
	time += dt
	wait -= dt
	notice -= dt
	if notice<=0:
		message.text = ""
	var move := Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	if walking_test:
		move = Vector3.FORWARD
	var run := Input.is_key_pressed(KEY_SHIFT) and fatigue>0.04 and move.length()>0
	fatigue = clampf(fatigue+dt*(-0.25 if run else 0.16),0,1)
	var v := body.basis*move.normalized()*(6.4 if run else 3.8)
	body.velocity.x = v.x
	body.velocity.z = v.z
	body.velocity.y -= 19*dt
	body.move_and_slide()
	update_world(dt)

func update_world(dt: float):
	var p := body.position
	hint.text = prompt()
	var mood: String = ["Quiet","Alert","Hunting","Frenzied"][mini(danger,3)]
	status.text = "BASIN    /    %s       ·       %s       ·       Stamina  %d%%       ·       J   Notes       Esc   Pause" % [mood,"Crystal   /   LMB" if held else "Empty hands",int(100*fatigue)]
	if raised:
		span.position.y = move_toward(span.position.y,0,dt*3.8)
	var cycle := fmod(time,4.0)
	for i in floating.size():
		floating[i].position.y = 0.19+maxf(0,1-absf(cycle-1.4)/1.4)*1.3 if not held else 0.19
		if held and disturbed and pulse_time > 0:
			floating[i].position.y += 1.25*sin(PI*pulse_time/0.8)
	if pulse_time>0:
		pulse_time -= dt
		var radius := 0.1+4.5*(0.8-pulse_time)
		wave.scale = Vector3(radius,0.4,radius)
		wave.visible = pulse_time>0
	elif not held:
		wave.visible = cycle<1.4
		wave.position = BELL-Vector3.UP*0.28
		wave.scale = Vector3(0.1+cycle,0.3,0.1+cycle)
		if not testing and cycle<dt and nearby(BELL,6):
			chime(270)
	var target := Vector3(p.x,0,p.z)
	var dist := beast.position.distance_to(target)
	if dist>0.05:
		beast.look_at(target)
	if danger>0 and dist>(3.4 if danger==1 else 0.45):
		var speed := 1.3 if danger==1 else minf(3.2+0.5*(danger-2),7)
		var next := beast.position.move_toward(target,dt*speed)
		next.z = clampf(next.z,-6.55,4.2)
		beast.position = next
	if p.y < -3 or (danger>=2 and dist<1.2 and absf(p.y)<1.1):
		menu("death","The cell returns","Your hands are empty. The forest is quiet again.\nWhat you learned remains.\n\nEnter   Awaken      Q   Quit")

func verify():
	# Exercise gameplay without changing the player's journal.
	menu("play","","")
	body.position = BELL+Vector3(1,-0.9,0)
	interact()
	assert(held)
	cast()
	assert(known and not raised and danger==1)
	body.position = FORK-Vector3.UP
	wait = 0
	cast()
	assert(raised and danger==2)
	beast.position = body.position+Vector3.RIGHT
	update_world(0.016)
	assert(mode=="death")
	reset_life()
	assert(known and not held and danger==0 and not raised)
	menu("play","","")
	body.position = RELIC-Vector3.UP
	interact()
	assert(mode=="end")
	print("PASS: crystal, range, aggression, death, memory, relic")
	reset_life()
	menu("play","","")
	body.position = Vector3(0,0,-10)
	for tick in 60:
		await get_tree().physics_frame
	assert(mode=="death")
	print("PASS: unraised crossing is fatal")
	reset_life()
	menu("play","","")
	walking_test = true
	for tick in 750:
		await get_tree().physics_frame
		if tick == 3:
			print("Starting at ", body.position)
		if not held and body.position.z < 1.6:
			interact()
			assert(held)
		if not raised and body.position.z < -3.2:
			cast()
			assert(raised)
		if raised and span.position.y < 0:
			walking_test = false
		else:
			walking_test = true
		if body.position.z < -20:
			interact()
			break
	print("Walk ended at ",body.position," / ",mode)
	assert(mode=="end")
	print("PASS: walked from cell to ring")
	get_tree().quit()
