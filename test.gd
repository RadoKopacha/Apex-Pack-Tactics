extends SceneTree
const O=preload("res://obstacle.gd")
func _initialize():
	call_deferred("run")
func run():
	var w=load("res://main.tscn").instantiate()
	root.add_child(w)
	var p=w.pack
	var touch=InputEventScreenTouch.new()
	touch.pressed=true
	touch.position=Vector2(100,400)
	w._input(touch)
	w._input(touch)
	var drag=InputEventScreenDrag.new()
	drag.position=Vector2(150,400)
	w._input(drag)
	assert(w.running and p.target.x>270)
	touch.index=1
	touch.position=Vector2(433,854)
	w._input(touch)
	assert(p.air>0)
	var t=O.new(O.Kind.PREY,p.pos-Vector2(0,40),4)
	assert(t.resolve(p)==0 and p.units.size()==1)
	p.pos=t.pos+Vector2(45,0)
	assert(t.resolve(p)==1)
	var a=O.new(O.Kind.PREY,p.pos-Vector2(0,45),5)
	assert(a.resolve(p)==0)
	a.age=1.1
	assert(a.resolve(p)==1)
	for i in [1,2,3]:
		O.new(O.Kind.RECRUIT,p.pos,i).resolve(p)
	assert(p.warning()>2)
	var rock=O.new(O.Kind.BOULDER,p.pos)
	rock.resolve(p)
	assert(rock.dead)
	p.cooldown=0
	p.jump()
	assert(p.air>1.2)
	p.air=0
	p.grace=0
	p.step(0.5,true)
	assert(p.units.size()==4)
	p.step(0.6,true)
	assert(p.units.size()==3)
	var para=O.new(O.Kind.PREY,p.pos,6)
	para.step(0.01,250,p,[para,a])
	assert(a.fleeing)
	for i in 2400:
		p.grace=2
		w._physics_process(1.0/60)
	assert(w.wave>20)
	print("APEX_PASS")
	quit()

