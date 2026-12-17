extends Node2D
const Pack=preload("res://pack_controller.gd")
const O=preload("res://obstacle.gd")
const K=O.Kind
const S=Pack.Species
const COLORS=["58e3c3","ffe16f","f79958","bc95ff","f27560","9bb5ce","b4db68"]
const INK=Color("10232a")
const GOLD=Color("ffda76")
const RED=Color("ff665a")
var pack=Pack.new()
var items=[]
var time:=0.0
var distance:=0.0
var wave:=0
var next:=0.0
var meteor:=8.0
var kills:=0
var running=false
var finger=-1
var anchor=Vector2.ZERO

func _input(e):
	if e is InputEventScreenTouch:
		if not e.pressed:
			if finger==e.index:
				finger=-1
		elif not running:
			if pack.units.is_empty():
				get_tree().reload_current_scene()
			else:
				running=true
		elif e.position.distance_to(Vector2(433,854))<85:
			pack.jump()
		else:
			finger=e.index
			anchor=e.position
	elif e is InputEventScreenDrag and e.index==finger:
		pack.target=(pack.target+(e.position-anchor)*1.45).clamp(Vector2(36,260),Vector2(504,722))
		anchor=e.position
	elif e.is_action_pressed("ui_accept"):
		if pack.units.is_empty():
			get_tree().reload_current_scene()
		elif running:
			pack.jump()
		else:
			running=true

func spawn():
	var x=[100,270,440].pick_random()
	var y=-820
	match wave%6:
		0,3:
			for i in 3:
				items.append(O.new(K.RECRUIT,Vector2(100+i*170,y),(i+1+int(wave/3))%4))
		1:
			items.append(O.new(K.BOULDER,Vector2(x,y)))
			items.append(O.new(K.BOULDER,Vector2(440 if x!=440 else 100,y)))
		2:
			items.append(O.new(K.PREY,Vector2(x,y),S.TRICERATOPS))
		4:
			items.append(O.new(K.TAR,Vector2(x,y)))
		5:
			items.append(O.new(K.PREY,Vector2(270,y),S.ANKYLOSAURUS))
			items.append(O.new(K.PREY,Vector2(129,y+55),S.PARASAUROLOPHUS))
	wave+=1
	next+=435

func _ready():
	spawn()
	for a in items:
		a.pos.y=160
	next=0

func _physics_process(dt):
	queue_redraw()
	if not running:
		return
	time+=dt
	var dir=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if dir!=Vector2.ZERO:
		pack.target=pack.pos+dir*20
	pack.step(dt,items.any(func(a):return a.in_tar(pack.pos)))
	var speed=(260+minf(time*2,110))*(0.39 if pack.sinking>0 else 1.0)
	distance+=dt*speed
	if distance>=next:
		spawn()
	if time>=meteor:
		items.append(O.new(K.METEOR,pack.pos))
		meteor+=7
	for a in items:
		a.step(dt,speed,pack,items)
		if not a.dead:
			kills+=a.resolve(pack)
	items=items.filter(func(a):return not a.dead)
	if pack.units.is_empty():
		running=false

func label(p,msg,size,col=Color.WHITE,width=540):
	draw_string(ThemeDB.fallback_font,p,msg,HORIZONTAL_ALIGNMENT_CENTER,width,size,col)

func tri(a,b,c,col):
	draw_colored_polygon(PackedVector2Array([a,b,c]),col)

func dino(p,s,scale_factor=1.0,angle=0.0,glide=false):
	var c=Color(COLORS[s])
	var dark=c.darkened(0.35)
	var bob=sin(time*13+p.x*0.01)*2
	draw_set_transform(p,angle,Vector2.ONE*scale_factor)
	var w=[11,8,15,8,23,26,14][s]
	var h=[20,15,19,15,27,24,28][s]
	draw_circle(Vector2(3,5),w+4,Color("38000000"))
	if s==5:
		
		# Individual swing phase supplied by the actor renderer.
		var tip=Vector2.DOWN.rotated(club_angle)*49
		draw_line(Vector2.ZERO,tip,dark,9)
		draw_circle(tip,10,c)
	else:
		tri(Vector2(-w,3),Vector2(w,3),Vector2(2,2*h+9),dark)
	for side in [-1,1]:
		var foot=Vector2(side*(w+4),9+side*bob*3)
		draw_line(Vector2.ZERO,foot,dark,7)
		draw_line(foot,foot+Vector2(0,-8),Color.IVORY,3)
		if s==3 or s==0:
			for j in (2 if s==3 else 1):
				var y=-10+j*17
				for f in 4:
					tri(Vector2(0,y),Vector2(side*((40 if glide else 23)-f*2),y+f*5),Vector2(0,y+16),c.lightened(f*0.09))
	draw_set_transform(p,angle,Vector2(w,h)*scale_factor)
	draw_circle(Vector2.ZERO,1,c)
	draw_set_transform(p,angle,Vector2.ONE*scale_factor)
	for i in 3:
		if s==5:
			for j in [-1,0,1]:
				draw_circle(Vector2(j*13,i*12-12),5,dark)
		else:
			draw_line(Vector2(-w*0.65,i*7),Vector2(3,i*7+3),dark,3)
	var head=Vector2(0,-h+bob)
	if s==4:
		draw_circle(head+Vector2(0,7),25,dark)
		for side in [-1,1]:
			tri(head+Vector2(side*6,0),head+Vector2(side*16,0),head+Vector2(side*14,-27),Color.IVORY)
	draw_circle(head,14 if s==2 else 10,c.lightened(0.17))
	if s==2:
		draw_arc(head,12,PI,TAU,20,Color.IVORY,6)
	if s==6:
		draw_line(head,head+Vector2(19,22),GOLD,7)
	for side in [-1,1]:
		var eye=head+Vector2(side*7,-3)
		draw_circle(eye,6 if s==1 else 3,INK)
		draw_circle(eye,1.4,Color.WHITE)
	draw_set_transform(Vector2.ZERO)

var club_angle=0.0

func _draw():
	draw_rect(Rect2(0,0,540,960),Color("234942"))
	for i in 75:
		var p=Vector2((i*137)%540,fmod(i*73+distance,980)-10)
		draw_line(p,p+Vector2(3,11),Color("396056"),3)
		if p.x<47 or p.x>493:
			for j in 6:
				tri(p,p+Vector2(0,17),p+Vector2.UP.rotated(j)*46,Color("173c37"))
	for a in items:
		var p=a.pos
		match a.kind:
			K.RECRUIT:
				draw_circle(p,41,INK)
				draw_arc(p,41,0,TAU,40,GOLD,2)
				dino(p,a.species,0.82)
				label(p+Vector2(-85,63),Pack.NAMES[a.species],15,Color.WHITE,170)
			K.BOULDER:
				draw_circle(p,36,INK)
				tri(p+Vector2(-33,12),p+Vector2(-6,-34),p+Vector2(32,16),Color("a39482"))
				tri(p+Vector2(-6,-34),p+Vector2(4,16),p+Vector2(32,16),Color("645a54"))
			K.TAR:
				draw_set_transform(p,0,Vector2(113,131))
				draw_circle(Vector2.ZERO,1,Color("171626"))
				draw_set_transform(Vector2.ZERO)
				for i in 7:
					draw_arc(p+Vector2(sin(i*3)*67,cos(i)*70),6+sin(time*4+i)*4,PI,TAU,12,Color("766683"),2)
			K.PREY:
				if a.species==4:
					draw_arc(p,86,PI/6,5*PI/6,32,RED,6)
				if a.species==5:
					var f=fmod(a.age,2.4)
					club_angle=lerpf(-1.48,1.48,f/0.85) if a.swing() else 1.48
					if int(a.age/2.4)%2: club_angle*=-1
					draw_arc(p,95,0,PI,32,RED if a.swing() else Color.AQUAMARINE,5)
				dino(p,a.species,1.45,a.facing)
	for i in pack.units.size():
		var p=pack.pos+Vector2((1 if i%2 else -1)*ceilf(i/2.0)*39,ceilf(i/2.0)*31)
		if i==0:
			draw_arc(p,33,0,TAU,32,RED if pack.grace>0 else GOLD,3)
		dino(p,pack.units[i],(1.1 if i==0 else 0.81)+(0.2 if pack.air>0 else 0.0),0,pack.air>0)
	if fmod(time,18)>14:
		draw_rect(Rect2(0,0,540,960),Color(0.52,0.49,0.48,0.48 if pack.warning()>2 else 0.79))
		for i in 120:
			draw_circle(Vector2(fmod(i*97+time*180,540),fmod(i*241+time*86,960)),2,Color.LIGHT_GRAY)
	for a in items:
		var p=a.pos
		if a.kind==K.METEOR and a.impact<=pack.warning():
			draw_circle(p,85,Color("77ff5334"))
			draw_arc(p,85,0,TAU,48,RED,4)
			draw_arc(p,85*a.impact/pack.warning(),0,TAU,48,GOLD,4)
		if a.kind in [K.TAR,K.BOULDER] and p.y<112 and p.y>112-pack.warning()*(260+minf(time*2,110)):
			label(Vector2(p.x-50,110),"TAR" if a.kind==K.TAR else "ROCK",18,GOLD,100)
		if a.alarm>=0:
			draw_arc(p,fmod((a.age-a.alarm)*220,250),0,TAU,48,GOLD,3)
	draw_rect(Rect2(0,0,540,73),INK)
	label(Vector2(0,47),"PACK  %d     /     %04d m     /     HUNTS  %d"%[pack.units.size(),distance/10,kills],22,GOLD)
	draw_rect(Rect2(0,785,540,175),INK)
	label(Vector2(10,856),"DRAG TO STEER",21,Color.WHITE,295)
	label(Vector2(10,890),"TAR  %d%%"%[pack.sinking*95] if pack.sinking>0 else "APEX   /   PACK TACTICS",16,GOLD,295)
	draw_circle(Vector2(433,854),62,GOLD if pack.cooldown<=0 else Color.GRAY)
	label(Vector2(363,861),"POUNCE" if pack.cooldown<=0 else "%.1f"%pack.cooldown,19,INK,140)
	if not running:
		draw_rect(Rect2(0,301,540,249),INK)
		label(Vector2(0,397),"APEX" if pack.units.size() else "PACK LOST",67,GOLD)
		label(Vector2(0,440),"P A C K    T A C T I C S",22)
		label(Vector2(0,505),"TAP TO HUNT" if pack.units.size() else "TAP TO RESET",21,Color.AQUAMARINE)


