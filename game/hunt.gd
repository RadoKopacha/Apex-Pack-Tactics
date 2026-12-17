extends "res://art.gd"
const World=preload("res://world_spawner.gd")
const Obj=preload("res://obstacle.gd")
const K=Obj.Kind
const E=Obj.Event
var world=World.new()
var pack=Pack.new()
var state="home"
var clock=0.
var metres=0.
var hunts=0
var points=0
var record=0
var finger=-1
var last=Vector2.ZERO
var flash=0.
var notice=""
var ttl=0.
var sound=AudioStreamPlayer.new()
var tones=[]
const BUTTON=Vector2(1130,600)
func _ready():
	var cfg=ConfigFile.new()
	if cfg.load("user://rift.cfg")==OK:
		record=cfg.get_value("hunt","best",0)
	add_child(sound)
	for hz in [280.,650.,110.,420.,880.]:
		var data=PackedByteArray()
		for i in 8000:
			var t=i/22050.
			var a=hz*TAU*(t+t*t*(.7 if hz>300 else -.8))
			data.append(roundi(sin(a+sin(a*.5)*1.5)*56*sin(t*8.65)*exp(-4*t)) & 255)
		var stream=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_8_BITS
		stream.mix_rate=22050
		stream.data=data
		tones.append(stream)
	print("APEX_READY")
func play(i):
	sound.stream=tones[i]
	sound.play()
func start():
	pack=Pack.new()
	world=World.new()
	metres=0
	hunts=0
	points=0
	flash=0
	ttl=0
	finger=-1
	state="run"
	play(1)
	print("APEX_RUN")
func jump():
	if pack.jump():
		play(0)
		print("APEX_JUMP")
func pause_game():
	finger=-1
	pack.aim=pack.pos
	state="pause"
	print("APEX_PAUSE")
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="run":
		pause_game()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if state=="run": pause_game()
		elif state=="home": get_tree().quit()
		else: state="home"
func _input(e):
	if e is InputEventScreenTouch:
		var p=e.position
		if not e.pressed or e.canceled:
			if e.index==finger: finger=-1
			return
		match state:
			"home","lost":
				if p.x<585 and p.y>=545: state="guide"
				elif p.y>=425: start()
			"guide": state="home"
			"pause":
				if p.x<640: state="run"
				else: state="home"
			"run":
				if p.y<103 and p.x>1140: pause_game()
				elif p.distance_to(BUTTON)<110: jump()
				elif finger<0:
					finger=e.index
					last=p
	elif e is InputEventScreenDrag and finger==e.index and state=="run":
		pack.aim=(pack.aim+(e.position-last)*1.45).clamp(Vector2(148,205),Vector2(915,555))
		last=e.position
	elif e.is_action_pressed("ui_accept"):
		if state=="run": jump()
		elif state=="pause": state="run"
		else: start()
	elif e.is_action_pressed("ui_cancel"):
		if state=="run": pause_game()
		else: state="home"
func event(code,a):
	if code==E.NONE: return
	if code==E.ALARM:
		play(3)
		return
	if code==E.IMPACT:
		play(2)
		return
	ttl=1.35
	match code:
		E.JOIN:
			for other in world.field:
				if other.kind==K.ALLY and absf(other.pos.x-a.pos.x)<20: other.active=false
			notice=Pack.ROLES[a.species]
			play(1)
		E.HUNT:
			hunts+=1
			points+=100
			notice="HUNT   +100"
			play(4)
		E.SMASH:
			points+=25
			notice="BOULDER   +25"
			play(0)
		E.HIT:
			flash=.36
			notice="PACK   -1"
			play(2)
func _physics_process(dt):
	queue_redraw()
	if state=="pause": return
	clock+=dt
	if state!="run": return
	flash=maxf(0,flash-dt)
	ttl-=dt
	var dir=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if dir!=Vector2.ZERO: pack.aim=pack.pos+dir*25
	var size_before=pack.team.size()
	pack.advance(dt,world.field.any(func(a): return a.sticky(pack.pos)))
	if size_before>pack.team.size(): event(E.HIT,null)
	var pace=world.tick(dt,pack)
	metres+=pace*dt*.05
	for a in world.field:
		if not a.active: continue
		if pack.team.is_empty(): break
		event(a.update(dt,pace,pack,world.field),a)
		if a.kind==K.STRIKE and not a.warned and a.impact<=pack.warning():
			play(4)
			a.warned=true
	world.field=world.field.filter(func(a):return a.active)
	if pack.team.is_empty():
		state="lost"
		finger=-1
		record=maxi(record,int(metres)+points)
		var cfg=ConfigFile.new()
		cfg.set_value("hunt","best",record)
		cfg.save("user://rift.cfg")

func txt(x,y,w,msg,size,c=CREAM):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),msg,HORIZONTAL_ALIGNMENT_CENTER,w,size,c)
func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)
func card(x,y,w,h,c):
	poly([x+14,y,x+w,y,x+w-14,y+h,x,y+h],c)
func title():
	box(0,0,1280,720,Color("4211242b"))
	poly([0,0,738,0,565,720,0,720],INK)
	poly([739,0,749,0,576,720,566,720],SUN)
	txt(34,91,525,"R I F T     /     0 1       •       C R E T A C E O U S",16,JADE)
	txt(26,257,540,"APEX" if state=="home" else "LOST",167,SUN)
	txt(39,320,515,"P A C K    T A C T I C S",33)
	txt(42,388,512,"BEST   %05d"%record if state=="home" else "%d m    /    %d HUNTS    /    %d PTS"%[metres,hunts,points+int(metres)],24,JADE)
	card(85,434,433,88,SUN)
	txt(85,490,433,"START HUNT   ›" if state=="home" else "HUNT AGAIN   ›",30,INK)
	card(85,548,433,66,Color("234249"))
	txt(85,590,433,"FIELD GUIDE",22)
	txt(58,667,465,"Петър Николов     /     v1.0",17,Color("91b7aa"))
	oval(Vector2(952,492),222,29,Color("64203532"))
	animal(Vector2(973,367),0,4.35,clock*5)
	animal(Vector2(829,469),1,2.4,clock*7)
	animal(Vector2(1100,233+12*sin(clock*2)),3,1.96,clock*4,true)
func guide():
	box(0,0,1280,720,INK)
	txt(0,66,1280,"FIELD GUIDE     /     PACK & PREY",35,SUN)
	for i in 7:
		var x=36 if i<4 else 647
		var y=157+(i%4)*134
		card(x,y-62,593,122,Color("203d40"))
		animal(Vector2(x+120,y),i,1.45 if i<4 else .94,clock*5,i==3,false,30*sin(clock*4))
		txt(x+209,y-4,350,Pack.NAMES[i],23,Color(Pack.PALETTE[i]))
		txt(x+209,y+30,350,Pack.ROLES[i],18)
	txt(646,574,602,"Pounce out of tar. Dodge strike rings.",21)
	txt(0,692,1280,"TAP TO RETURN",19,SUN)
func render_item(a):
	var p=a.pos
	if p.x>1460: return
	match a.kind:
		K.ALLY:
			draw_circle(p,55,INK)
			draw_arc(p,55+sin(clock*5)*3,0,TAU,48,Color(Pack.PALETTE[a.species]),4)
			animal(p,a.species,1.04,clock*9)
			txt(p.x-100,p.y+78,200,["RUNNER","SCOUT","BRUISER","GLIDER"][a.species],17)
		K.TAR:
			oval(p,a.radius+6,68,Color("907057"))
			oval(p,a.radius,63,Color("1a1b29"))
			for j in 11:
				draw_arc(p+Vector2(sin(j*2.7)*a.radius*.7,cos(j*2)*31),7+4*sin(clock*4+j),PI,TAU,10,Color("827389"),2)
		K.ROCK:
			oval(p+Vector2(0,21),50,15,INK)
			draw_set_transform(p)
			poly([-43,17,-29,-24,5,-45,39,-22,46,16,15,32,-21,29],Color("776762"))
			poly([-43,17,-29,-24,5,-45,39,-22,9,-18,-10,11],Color("d4a47b"))
			poly([9,-18,39,-22,46,16,15,32],Color("554950"))
			reset_pen()
		K.HERD:
			oval(p,86,32,Color("6223342c"))
			var swing=0.
			if a.species==S.TRICERATOPS:
				draw_arc(p,114,PI*.6667,PI*1.3333,48,FIRE,7)
			if a.species==S.ANKYLOSAURUS:
				var u=fmod(a.age,2.6)
				swing=cos(minf(1,u/.92)*PI)*63*(-1 if int(a.age/2.6)%2 else 1)
				draw_arc(p,121,PI/2,PI*1.5,50,FIRE if a.swinging() else JADE,7)
			animal(p,a.species,1.18,clock*(17 if a.flee else 8),false,a.species==S.TRICERATOPS,swing)
func _draw():
	valley(metres*20 if state!="home" else clock*21,clock)
	if state in ["home","lost"]:
		title()
		return
	if state=="guide":
		guide()
		return
	for a in world.field: render_item(a)
	for i in range(pack.team.size()-1,-1,-1):
		var row=ceilf(i*.5)
		var p=pack.pos+Vector2(-row*40,0 if i==0 else (1 if i%2 else -1)*(26+row*9))
		oval(p+Vector2(0,8),36,11,Color("71162729"))
		if i==0: draw_arc(p,39,0,TAU,40,SUN if pack.immune<=0 else FIRE,3)
		animal(p-Vector2(0,pack.lift()+10),pack.team[i],1.28 if i==0 else .86,pack.stride+i,pack.flight>0)
	if world.ash>0:
		box(0,0,1280,720,Color(.42,.39,.39,world.ash*(.34 if pack.scout() else .72)))
		for j in 150:
			draw_circle(Vector2(fmod(j*113+clock*154,1280),fmod(j*97+clock*80,720)),2,Color(.9,.86,.75,world.ash))
	for a in world.field:
		var p=a.pos
		if a.call>=0:
			for i in 2: draw_arc(p,fmod((a.age-a.call)*260+80*i,205),0,TAU,52,SUN,3)
		if a.kind==K.STRIKE and a.impact<=pack.warning():
			draw_circle(p,95,Color("66fc4528"))
			draw_arc(p,95,0,TAU,56,FIRE,5)
			draw_arc(p,95*a.impact/pack.warning(),0,TAU,56,SUN,4)
		if a.kind in [K.ROCK,K.TAR] and p.x>pack.pos.x and p.x-pack.pos.x<pack.warning()*(273+minf(world.elapsed*1.65,125)):
			var x=minf(1225,p.x)
			card(x-48,p.y-91,96,31,INK)
			txt(x-48,p.y-68,96,"TAR" if a.kind==K.TAR else "ROCK",16,SUN)
	if flash>0: box(0,0,1280,720,Color(1,.22,.07,flash))
	box(0,0,1280,76,INK)
	txt(12,48,168,"APEX",29,SUN)
	txt(195,47,193,"%04d m"%metres,25)
	txt(415,47,231,"HUNTS   %02d"%hunts,22)
	txt(675,47,234,"PACK   %d / 7"%pack.team.size(),22,JADE)
	for i in pack.team.size(): draw_circle(Vector2(929+i*26,39),10,Color(Pack.PALETTE[pack.team[i]]))
	box(1191,24,8,28,CREAM)
	box(1207,24,8,28,CREAM)
	if ttl>0:
		card(405,94,470,52,INK)
		txt(405,129,470,notice,22,SUN)
	box(0,615,1280,105,INK)
	txt(0,675,350,"‹   DRAG TO STEER   ›",22,JADE)
	txt(349,675,535,"TAR   %d%%   /   POUNCE!"%(pack.tar/1.15*100) if pack.tar>0 else "SCORE    %05d"%(points+metres),22,SUN)
	draw_circle(BUTTON,90,INK)
	draw_circle(BUTTON,78,SUN if pack.rest==0 else Color("476066"))
	draw_arc(BUTTON,83,-PI/2,-PI/2+TAU*(1.-pack.rest/(pack.duration+.62)),65,JADE,4)
	txt(1030,608,200,"POUNCE" if pack.rest==0 else "%.1f"%pack.rest,23,INK if pack.rest==0 else CREAM)
	if state=="pause":
		box(0,0,1280,720,Color("e210272b"))
		txt(0,320,1280,"HUNT PAUSED",54,SUN)
		card(241,385,360,87,JADE)
		card(679,385,360,87,CREAM)
		txt(241,440,360,"RESUME",25,INK)
		txt(679,440,360,"HOME",25,INK)
