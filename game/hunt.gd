extends Node3D
const Dino=preload("res://dinosaur.gd")
const Ground=preload("res://range.gd")
const ValleySky=preload("res://valley.gd")
const Overlay=preload("res://hud.gd")
const NEED=[0,24,76,165]
const MASS=[.56,.86,1.08,1.32,.42,.9,1.12]
const UP=["Jaws","Armor","Stride"]
var scene=Ground.new()
var sky=ValleySky.new()
var hud=Overlay.new()
var cam=Camera3D.new()
var hero
var herd=[]
var mode="home"
var clock=0.
var total=0
var food=0
var level=[0,0,0]
var form=0
var life=100.
var energy=100.
var cooldown=0.
var protection=0.
var face=1
var move=Vector2.ZERO
var stick=-1
var sprint=-1
var attack=-1
var anchor=Vector2(152,582)
var message=""
var notice=0.
var next_spawn=0.
var voice=AudioStreamPlayer.new()
var clips=[]
var saved=ConfigFile.new()
func _ready():
	if saved.load("user://evolution.cfg")==OK:
		total=saved.get_value("game","total",0)
		level=saved.get_value("game","level",level)
		food=saved.get_value("game","food",0)
	form=stage()
	var env=Environment.new()
	env.background_mode=Environment.BG_CANVAS
	env.background_canvas_max_layer=0
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f1e6d9")
	env.ambient_light_energy=.56
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.far=80
	add_child(cam)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-39,-38,0)
	sun.light_energy=.78
	sun.light_color=Color("ffedcb")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=36
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	for i in [-2,2]:
		var layer=CanvasLayer.new()
		layer.layer=i
		
		add_child(layer)
		layer.add_child(sky if i<0 else hud)
	hud.g=self
	add_child(scene)
	scene.follow(0)
	add_child(voice)
	for freq in [79,128,410,52]:
		var bytes=PackedByteArray()
		for i in 10600:
			var t=i/22050.
			var f=TAU*freq*t*(1.+(.68 if freq==410 else -.62)*t)
			var sample=sin(f+sin(2.1*f)*.8)*.52+sin(f*1.52)*.25+randf_range(-.19,.19)
			bytes.append(roundi(100*sample*sin(6.5*t)*exp(-t*3)) & 255)
		var clip=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_8_BITS
		clip.mix_rate=22050
		clip.data=bytes
		clips.append(clip)
	preview()
	print("APEX_READY")
func play(i):
	voice.stream=clips[i]
	voice.play()
func save():
	saved.set_value("game","total",total)
	saved.set_value("game","level",level)
	saved.set_value("game","food",food)
	saved.save("user://evolution.cfg")
func stage():
	return int(total>=24)+int(total>=76)+int(total>=165)
func make(s,p,size):
	var d=Dino.new()
	add_child(d)
	d.position=p
	d.build(s)
	d.scale=Vector3.ONE*size
	return d
func replace(s,p,size):
	if is_instance_valid(hero):
		hero.hide()
		hero.queue_free()
	hero=make(s,p,size)
	hero.armor(level[1])
func preview():
	mode="home"
	clear_controls()
	for a in herd: a.d.queue_free()
	herd.clear()
	replace(3,Vector3(1.36,0,0),1.18)
	hero.rotation.y=-.34
	scene.follow(0)
	camera(0,4.65,.78)
func camera(x,size,y):
	cam.size=size
	cam.position=Vector3(x,y+5,18)
	cam.look_at(Vector3(x,y,0))
func clear_controls():
	move=Vector2.ZERO
	attack=-1
	sprint=-1
	stick=-1
func start():
	mode="hunt"
	clear_controls()
	life=100
	energy=100
	face=1
	cooldown=0
	protection=1.
	next_spawn=2
	notice=0
	for a in herd: a.d.queue_free()
	herd.clear()
	replace(form,Vector3.ZERO,MASS[form])
	scene.follow(0)
	camera(1,5.6+form*.92,.74)
	spawn(4,2.1,0)
	spawn(4,-4.2,1.4)
	spawn(5,6.9,-1.7)
	spawn(6,12,1.5)
	print("APEX_RUN")
func spawn(s,x,z):
	var d=make(s,Vector3(x,0,z),MASS[s])
	var health=[0,0,0,0,12,44,96][s]
	herd.append({"d":d,"hp":health,"max":health,"dir":-1,"panic":0.,"wait":0.,"phase":randf()*TAU})
func cost(i):
	return 8+level[i]*8
func buy(i):
	if level[i]>=3 or food<cost(i): return
	food-=cost(i)
	level[i]+=1
	hero.armor(level[1])
	save()
	play(2)
func feed(amount):
	food+=amount
	total+=amount
	life=minf(100.,life+22)
	notice=1.5
	message="+%d FOOD"%amount
	play(1)
	if form!=stage():
		form=stage()
		replace(form,hero.position,MASS[form])
		hero.rotation.y=0 if face==1 else PI
		life=100
		protection=2
		notice=2.5
		message="EVOLVED   /   "+Dino.NAMES[form].to_upper()
		play(2)
	save()
func bite():
	if cooldown>0: return
	cooldown=.5
	hero.bite_time=.36
	play(0)
	print("APEX_BITE")
	var best=999.
	var target=null
	for a in herd:
		var offset=a.d.position-hero.position
		var forward=offset.x*face
		if forward<-.23 or forward>hero.mouth*hero.scale.x+.57+a.d.scale.x*.53: continue
		if absf(offset.z)>.72+.23*form: continue
		if offset.length()<best:
			best=offset.length()
			target=a
	if target==null: return
	var prey=target.d
	target.hp-=15+form*9+level[0]*8
	target.panic=2.4
	prey.hit=.21
	if target.hp<=0:
		herd.erase(target)
		prey.queue_free()
		feed([0,0,0,0,8,19,38][prey.kind])
func pause_game():
	clear_controls()
	mode="paused"
	print("APEX_PAUSE")
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="hunt": pause_game()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		match mode:
			"home": get_tree().quit()
			"hunt": pause_game()
			"paused","genes": mode="hunt"
			_: preview()
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		elif e.keycode==KEY_SPACE and mode in ["home","dead"]: start()
		elif e.keycode==KEY_M and mode=="hunt":
			clear_controls()
			mode="genes"
	if e is InputEventScreenDrag and e.index==stick and mode=="hunt":
		move=((e.position-anchor)/76.).limit_length()
	if not e is InputEventScreenTouch: return
	var p=e.position
	if not e.pressed or e.canceled:
		if e.index==stick:
			stick=-1
			move=Vector2.ZERO
		if e.index==attack: attack=-1
		if e.index==sprint: sprint=-1
		return
	match mode:
		"home","dead":
			if p.y>=400 and p.y<556: start()
			elif p.y>=556: mode="guide"
		"guide": preview()
		"genes":
			if p.y>570: mode="hunt"
			elif p.y>=195 and p.x>85 and p.x<1195: buy(clampi(int((p.x-85)/370.),0,2))
		"paused":
			if p.x<640: mode="hunt"
			else: preview()
		"hunt":
			if p.y<114 and p.x>1150: pause_game()
			elif p.y<114 and p.x>765:
				clear_controls()
				mode="genes"
			elif p.distance_to(Vector2(1130,579))<108:
				attack=e.index
				bite()
			elif p.distance_to(Vector2(950,619))<82: sprint=e.index
			elif p.x<765 and stick<0:
				stick=e.index
				anchor=p
				if p.distance_to(Vector2(152,582))<117:
					anchor=Vector2(152,582)
					move=((p-anchor)/76.).limit_length()
func wildlife(dt):
	next_spawn-=dt
	if next_spawn<=0 and herd.size()<7:
		var s=[4,4,5,4,6,5].pick_random()
		spawn(s,hero.position.x+randf_range(6,10)*(face if randf()>.22 else -face),randf_range(-2.2,2.2))
		next_spawn=1.3
	for a in herd.duplicate():
		var d=a.d
		var delta=hero.position-d.position
		var dist=delta.length()
		if dist>19:
			herd.erase(a)
			d.queue_free()
			continue
		a.wait-=dt
		a.panic-=dt
		var pace=.53
		var dz=.35*sin(clock+a.phase)
		var threat=d.kind==6
		if dist<3.45 or a.panic>0:
			a.dir=1 if delta.x>0 else -1
			if threat:
				pace=2.1 if dist>1.92 else 0.
				dz=clampf(delta.z,-1.5,1.5)
				if absf(delta.x)<2.13 and absf(delta.z)<.86 and a.wait<=0 and protection<=0:
					d.bite_time=.36
					a.wait=1.5
					life=maxf(0,life-(34-7*level[1]))
					hero.hit=.24
					play(3)
					protection=.76
					hero.position.x+=a.dir*.64
			else:
				a.dir*=-1
				pace=2.62 if d.kind==4 else 3.09
				dz=.69*sin(clock*2+a.phase)
		d.position.x+=dt*pace*a.dir
		d.position.z=clampf(d.position.z+dt*dz,-2.36,2.36)
		d.rotation.y=lerp_angle(d.rotation.y,0 if a.dir==1 else PI,minf(1,dt*11))
		d.animate(dt,pace,clock+a.phase)
func _physics_process(dt):
	hud.queue_redraw()
	if mode in ["paused","genes","dead"]: return
	clock+=dt
	sky.clock=clock
	sky.queue_redraw()
	if mode!="hunt":
		hero.animate(dt,0.,clock)
		return
	cooldown=maxf(0,cooldown-dt)
	protection-=dt
	notice-=dt
	var axis=move if stick>=0 else Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if absf(axis.x)>.12: face=1 if axis.x>0 else -1
	var fast=(sprint>=0 or Input.is_key_pressed(KEY_SHIFT)) and energy>0 and axis.length()>.1
	energy=clampf(energy+dt*(-30 if fast else 14),0,100)
	var v=axis*(4.24+level[2]*.55+form*.24)*(1.56 if fast else 1.)
	hero.position+=Vector3(v.x,0,v.y)*dt
	hero.position.z=clampf(hero.position.z,-2.45,2.45)
	hero.rotation.y=lerp_angle(hero.rotation.y,0 if face>0 else PI,minf(1.,dt*16))
	if attack>=0 or Input.is_key_pressed(KEY_SPACE): bite()
	hero.animate(dt,v.length(),clock)
	wildlife(dt)
	scene.follow(hero.position.x)
	sky.scroll=hero.position.x
	var zoom=5.6+form*.92
	camera(lerpf(cam.position.x,hero.position.x+face*zoom*.17,dt*5),lerpf(cam.size,zoom,dt*3),.74+form*.12)
	if life<=0:
		clear_controls()
		mode="dead"
