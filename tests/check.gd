extends SceneTree
const P=preload("res://pack_controller.gd")
const S=P.Species
const O=preload("res://obstacle.gd")
const K=O.Kind
const E=O.Event
func _initialize():
	call_deferred("check")
func check():
	var g=load("res://hunt.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	var press=InputEventScreenTouch.new()
	press.pressed=true
	press.position=Vector2(350,480)
	g._input(press)
	assert(g.state=="run")
	press.position=Vector2(150,650)
	g._input(press)
	var drag=InputEventScreenDrag.new()
	drag.position=Vector2(190,570)
	g._input(drag)
	assert(g.pack.aim.y<g.pack.pos.y)
	press.index=1
	press.position=g.BUTTON
	g._input(press)
	assert(g.pack.flight>0 and g.finger==0)
	var p=P.new()
	var a=O.new(K.HERD,p.pos+Vector2(60,0),S.TRICERATOPS)
	p.jump()
	assert(a.contact(p)==E.HIT and p.team.size()==1)
	p.pos=a.pos+Vector2(0,55)
	assert(a.contact(p)==E.HUNT)
	var b=O.new(K.HERD,p.pos+Vector2(60,0),S.ANKYLOSAURUS)
	p.immune=0
	assert(b.contact(p)==E.HIT)
	p=P.new()
	p.jump()
	b.pos=p.pos+Vector2(60,0)
	b.age=1.2
	assert(b.contact(p)==E.HUNT)
	var q=O.new(K.HERD,p.pos,S.PARASAUROLOPHUS)
	var h=O.new(K.HERD,p.pos+Vector2(110,0),S.TRICERATOPS)
	assert(q.update(.01,280,p,[q,h])==E.ALARM and h.flee)
	for i in [S.STENONYCHOSAURUS,S.MICRORAPTOR,S.PACHYCEPHALOSAURUS]:
		assert(O.new(K.ALLY,p.pos,i).contact(p)==E.JOIN)
	assert(p.warning()>2 and O.new(K.ROCK,p.pos).contact(p)==E.SMASH)
	p.rest=0
	p.jump()
	assert(p.flight>1.3)
	var m=O.new(K.STRIKE,p.pos)
	assert(m.update(3.1,0,p,[])==E.HIT)
	p.flight=0
	p.immune=0
	p.advance(.6,true)
	assert(p.team.size()==4 and p.tar>0)
	p.advance(.6,true)
	assert(p.team.size()==3)
	for i in 3600:
		g.pack.immune=2
		g._physics_process(1./60)
	assert(g.world.row>26 and g.world.field.size()<24)
	print("RIFT_PASS")
	g.queue_free()
	await create_timer(.55).timeout
	quit()
