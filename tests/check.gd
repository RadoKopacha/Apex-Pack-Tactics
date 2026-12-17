extends SceneTree
func _initialize():
	call_deferred("test")
func tap(g,x,y,id=0):
	var e=InputEventScreenTouch.new()
	e.position=Vector2(x,y)
	e.index=id
	e.pressed=true
	g._input(e)
func test():
	var g=load("res://hunt.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.total=0
	g.food=0
	g.level=[0,0,0]
	g.form=0
	tap(g,290,470)
	assert(g.mode=="hunt")
	tap(g,225,582)
	for i in 15: g._physics_process(.016)
	assert(g.hero.position.x>.8)
	g.herd[0].d.position=g.hero.position+Vector3.RIGHT
	tap(g,1130,600,1)
	assert(g.food==8 and g.total==8)
	tap(g,900,50)
	tap(g,190,300)
	assert(g.level[0]==1 and g.food==0)
	tap(g,450,630)
	g.feed(16)
	assert(g.form==1)
	g.feed(52)
	assert(g.form==2)
	g.feed(89)
	assert(g.form==3)
	for i in 4: g.buy(1)
	g.buy(2)
	assert(g.level==[1,3,1])
	tap(g,1200,39)
	assert(g.mode=="paused")
	tap(g,400,420)
	g.life=0
	g._physics_process(.016)
	assert(g.mode=="dead")
	g.start()
	assert(g.life==100 and g.hero.kind==3)
	var c=ConfigFile.new()
	assert(c.load("user://evolution.cfg")==OK and c.get_value("game","total")==165 and c.get_value("game","level")==g.level)
	g.queue_free()
	await create_timer(.55).timeout
	print("RIFT_PASS")
	quit()
