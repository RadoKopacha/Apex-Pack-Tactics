extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://nest.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.c=g.Colony.new()
	var c=g.c
	c.muted=true
	g.modal=""
	g.crack(g.E,true)
	assert(c.dna==5 and not c.buy(0))
	assert(c.price(0)==39 and c.cost(0)==143 and c.skill_cost(0)==78)
	c.gain(32)
	g.crack(g.E,false)
	g.crack(g.E,false)
	g.touch(Vector2(580,890),0)
	assert(c.count[0]==1 and c.dna==0)
	g._process(1.3)
	assert(c.dna==1)
	g.cracks=-1.
	g.spot=g.E
	g.crack(g.E,false)
	assert(c.dna==5 and c.burst>0)
	for i in 34: g.crack(g.E,false)
	assert(c.combo()==4)
	c.gain(100000)
	for i in 9: assert(c.buy(0))
	assert(c.merge(0) and c.strength(0)==25)
	for i in range(1,5): assert(c.buy(i))
	for i in 3: assert(c.upgrade(i))
	g.strike(3)
	assert(c.aura>0)
	for i in 4: g.strike(4)
	assert(c.rush>0)
	g.spawn_event()
	g._process(3.1)
	assert(g.flies.size()==0 and c.burst>10)
	g.spawn_event()
	assert(g.flies.size()==6)
	g.collect(g.flies[0])
	g.spawn_event()
	for i in 14: g.crack(g.E,false)
	assert(c.rare[0]+c.rare[1]+c.rare[2]==1)
	g.hungry=0
	g.touch(g.pos(0)-Vector2(0,75),0)
	assert(c.mood[0]>0)
	c.away(300)
	assert(c.earned>0)
	g.touch(Vector2(640,750),0)
	assert(g.tab==3)
	var before=c.dna
	g.touch(g.map_point(3),0)
	g.touch(Vector2(360,1180),0)
	assert(c.dna==before and not c.skills[3])
	g.touch(g.map_point(0),0)
	g.touch(Vector2(360,1180),0)
	assert(c.skills[0] and c.dna==before-78 and not c.learn(0))
	for j in range(1,9): assert(c.learn(j))
	assert(c.strength(0)>60)
	c.save_game()
	var check=g.Colony.new()
	check.restore()
	assert(check.skills==c.skills and check.alpha==c.alpha and check.rare==c.rare)
	print("SAVE_DELTA ",check.dna-c.dna)
	assert(absf(check.dna-check.earned-c.dna)<.00001)
	g.touch(Vector2(78,61),0)
	assert(g.tab==0)
	g.flies.clear()
	g.spawn_event()
	assert(g.impact==9.)
	var old=c.shards
	for j in 8: g.touch(g.rock(),0)
	assert(g.impact==0 and c.shards==old+1)
	g.spawn_event()
	assert(g.bloom>0)
	g.tab=1
	c.gain(c.next_goal())
	for d in 20:
		if not c.active(d): assert(c.buy(d))
	g.touch(Vector2(520,1200),0)
	assert(g.modal=="The Asteroid")
	g.touch(Vector2(530,715),0)
	g._process(1.6)
	assert(c.skills[8] and c.shards>=1 and c.count[0]==0 and c.dna==0 and c.rare==check.rare)
	g.touch(Vector2(550,1140),0)
	g.touch(Vector2(500,310),0)
	g.touch(Vector2(70,50),0)
	assert(c.relic[0]==1)
	var b=g.Colony.new()
	b.gain(b.next_goal()-1)
	b.count.fill(1)
	assert(b.reward()==0)
	b.count[19]=0
	b.gain(1)
	assert(b.reward()==0)
	b.count[19]=1
	assert(b.reward()==10)
	b.reset()
	assert(b.reward()==0 and b.next_goal()==75e12 and is_equal_approx(b.tap(),1.1))
	b.gain(b.next_goal())
	b.count.fill(1)
	b.reset()
	assert(b.prestige==20 and b.shards==20 and b.reward()==0)
	b.skills.fill(1)
	assert(b.rank(0) and b.shards==19 and is_equal_approx(b.tap(),1.32*1.75*6*1.35))
	b.gain(10000000)
	for i in 25: assert(b.buy(0))
	assert(b.milestone(0)==2 and b.price(0)==ceilf(39*pow(1.15,25)))
	var p=b.price(0)
	assert(b.merge(0) and b.price(0)==p and b.milestone(0)==2)
	b.save_game()
	var back=g.Colony.new()
	back.restore()
	assert(back.prestige==20 and back.mastery[0]==1 and back.shards==19)
	var world=g.Colony.new()
	var seen={}
	var shapes={}
	for age in 5:
		assert(world.NAMES.size()==20)
		world.gain(world.next_goal())
		for j in 20:
			var title=world.NAMES[j]
			assert(not seen.has(title))
			seen[title]=true
			assert(world.buy(j) and world.strength(j)>0)
			assert(world.Atlas.model(age,j)==age*20+j)
			var shape=JSON.stringify(world.Atlas.form(age,j).slice(1))
			assert(not shapes.has(shape))
			shapes[shape]=true
		assert(world.reward()==10)
		world.reset()
	assert(seen.size()==100 and world.cycle()==1 and world.next_goal()==30e12)
	assert(world.total==0 and world.collected()==0 and world.reward()==0 and world.tap()>1.)
	world.count.fill(1)
	world.gain(world.next_goal()*8)
	assert(world.reward()==20)
	var pace=g.Colony.new()
	pace.gain(6e12)
	pace.count.fill(1)
	assert(not pace.ready_to_ascend())
	pace.gain(24e12)
	assert(pace.ready_to_ascend() and pace.reward()==10)
	pace.gene[1]=3
	var first_boost=pace.strength(0)
	pace.gene[1]=4
	assert(is_equal_approx(1.05*first_boost,pace.strength(0)))
	assert(is_equal_approx(2.5,pace.milestone(0,49)))
	print("ALPHA_PACING_PASS")
	print("ERA_PASS")
	assert(g.num(1e80).contains("e"))
	print("PRESTIGE_PASS")
	g.c=g.Colony.new()
	g.c.muted=true
	g.c.gain(1e9)
	g.tab=0
	g.touch(Vector2(215,820),0)
	assert(g.roster==1)
	for j in 5:
		g.touch(Vector2(560,893+j*84),0)
		assert(g.c.count[j+5]==1)
		g.strike(j+5)
	g._process(.05)
	assert(g.c.rate()>12000 and g.c.rate()<20000)
	print("TEN_DINOS_PASS")
	g.c=g.Colony.new()
	g.c.muted=true
	g.impact=0.
	g.flies.clear()
	g.bloom=0.
	g.cracks=4.
	g.mystery=0.
	g.hungry=-1
	g.wait=100.
	for j in 3:
		g.touch(Vector2(650,65),0)
		assert(g.menu)
		g.touch(Vector2(320,460+j*170),0)
		g.touch(Vector2(356,1148),0)
		assert(g.c.tool_id==j and not g.menu)
		for a in 8: g.crack(g.E,false)
		assert(g.c.power==8)
		var init=g.c.dna
		g.touch(g.E,0)
		var e=InputEventScreenTouch.new()
		e.index=0
		e.position=g.to_global(Vector2(530,380))
		e.pressed=false
		g._input(e)
		assert(g.c.power==0 and g.c.dna>init and g.last_tool==j)
		if j==0: assert(g.c.dna-init==7*g.c.combo())
		if j==1: assert(g.ember==9.)
	g.impact=8.
	g._process(.1)
	assert(g.impact==8. and g.c.rush>7.)
	g.c.save_game()
	var loaded=g.Colony.new()
	loaded.restore()
	assert(loaded.tool_id==2 and loaded.power==0)
	print("RELIC_PASS")
	g.c=g.Colony.new()
	g.c.muted=true
	g.c.gain(1e12)
	g.tab=0
	g.touch(Vector2(286,820),0)
	assert(g.roster==2)
	for j in 5:
		g.touch(Vector2(560,893+j*84),0)
		assert(g.c.active(j+10))
		g.strike(j+10)
		g.pos(j+10)
	for j in 18: assert(g.c.learn(j))
	g.impact=0
	g.freeze_time=0
	g.debris.clear()
	g.c.since=40
	g._process(.01)
	assert(g.intro>0 and g.hp==22)
	g.touch(g.E,0)
	for j in 11: g.crack(g.E,false)
	assert(g.c.wins==1 and g.c.bones[0]==2 and g.debris.size()==23)
	g.touch(Vector2(470,62),0)
	assert(g.page==0)
	g.touch(Vector2(210,160),0)
	g.touch(Vector2(370,352),0)
	assert(g.c.trip==0)
	g.c.save_game()
	var post=g.Colony.new()
	post.restore()
	assert(post.due==g.c.due and post.trip==0 and post.wins==1)
	assert(post.claim_trip(post.due-1)=="")
	assert(post.claim_trip(post.due)!="" and post.bones[0]==4)
	assert(post.claim_trip(post.due)=="")
	assert(not post.depart(1,g.now()))
	post.dig(0,2)
	assert(post.bones[0]==5 and post.discover()!="")
	for i in 5:
		post.gain(post.next_goal())
		post.count.fill(1)
		post.reset()
	assert(post.eras==5 and post.fuse(post.grades.find(post.grades.max())))
	post.gain(39)
	assert(post.buy(0))
	var tomorrow=g.now()+86400
	assert(post.depart(1,tomorrow) and post.due==tomorrow+1800)
	print("CAMP_PASS")
	g.page=-1
	g.c=g.Colony.new()
	g.c.muted=true
	g.c.gain(2e12)
	for j in 36: assert(g.c.learn(j))
	g.c.count.fill(1)
	g.c.mood.fill(60.)
	g.c.aura=60.
	g.c.burst=60.
	g.c.rush=60.
	g.roster=0
	g.rotate_crew(true)
	g.motion.clear()
	g.anim.fill(0.)
	g.c.phase.fill(0.)
	g.wait=100.
	var rest=0
	var lunges=0
	var prev=0.
	var before_hits=g.c.dna
	for frame in 240:
		g._process(1./60.)
		if g.anim[0]==0: rest+=1
		if g.anim[0]>.95 and prev<=.95: lunges+=1
		prev=g.anim[0]
		assert(g.crew.size()==4)
	assert(rest>50 and lunges>=5 and lunges<=8 and g.c.dna>before_hits)
	assert(g.c.phase[0]<1.)
	print("ANIMATION_PASS ",rest," restful frames, ",lunges," lunges")
	var colors=[]
	for j in 15:
		assert(not colors.has(g.evolved(j)))
		colors.append(g.evolved(j))
	g.touch(Vector2(640,750),0)
	g.touch(Vector2(630,150),0)
	assert(g.chapter==3)
	g.scroll_y=210
	g.touch(g.map_point(35),0)
	assert(g.chosen==35)
	print("WILDS_PASS")
	g.exit_map()
	g.tab=0
	g.c=g.Colony.new()
	g.c.muted=true
	g.c.gain(1e17)
	g.touch(Vector2(400,817),0)
	assert(g.roster==3)
	for j in 5:
		g.touch(Vector2(600,891+j*84),0)
		assert(g.c.active(j+15))
	g.repeat_buy(2.99)
	assert(g.c.count[19]==1)
	g.repeat_buy(.02)
	assert(g.c.count[19]==2)
	var up=InputEventScreenTouch.new()
	up.pressed=false
	up.index=0
	g._input(up)
	g.repeat_buy(3.)
	assert(g.pending_purchase)
	g._process(.01)
	assert(not g.pending_purchase)
	var saved=g.Colony.new()
	saved.restore()
	assert(saved.count[19]==2)
	assert(g.c.count[19]==2)
	g.bulk=1
	assert(g.batch(0,0)==10)
	g.bulk=2
	assert(g.batch(1,0)==100)
	g.bulk=3
	assert(g.batch(1,1)>1 and g.c.dna<g.c.cost(1))
	g.c.gain(1e15)
	g.c.wear=0
	g.shell_hit(35)
	assert(g.c.egg==0 and g.c.wear==35)
	g.shell_hit(1)
	assert(g.c.egg==1 and g.c.wear==0 and g.c.hardness()>36)
	for zone in 5:
		g.area=zone
		g.squad(g.c)
		g.begin_hunt(g.c)
		assert(g.hunt=="fight" and g.pack.size()==3)
		for frame in 550:
			if g.hunt!="fight": break
			if g.incoming<.3 and g.dodge<=0: g.hunt_touch(g.c,Vector2(120,1160))
			elif frame%5==0: g.hunt_touch(g.c,g.weak(g.aim))
			g.hunting_step(g.c,.1)
		assert(g.c.lands==zone+1)
	assert(g.c.legend and g.c.land_income()>0)
	var other=g.Colony.new()
	var code=g.c.pack_save()
	assert(other.unpack_save(code) and other.egg==1 and other.lands==5 and other.count==g.c.count)
	assert(not other.unpack_save(code+"X"))
	print("HUNT_SAVE_PASS")
	g.c=g.Colony.new()
	g.c.muted=true
	g.c.eras=2
	g.c.mutation=3
	g.c.relic[2]=1
	g.refresh_palette()
	assert(g.enamel_key==Vector3i(0,3,2) and g.portrait_key==Vector2i(2,1))
	g.hunt=""
	g.tab=0
	g.crew.clear()
	g.motion.clear()
	g.particles.clear()
	g.texts.clear()
	g.cracks=5.
	g.boss=0.
	g.ember=0.
	g.bloom=0.
	var expected=0.
	for i in 30:
		g.crack(g.E,false)
		expected+=g.c.tap()*g.c.combo()
	assert(g.c.dna==expected and g.c.taps==30)
	assert(g.particles.size()<=72 and g.texts.size()<=12)
	for i in 65: g._process(1./60.)
	assert(g.particles.is_empty() and g.texts.is_empty())
	g.wob=.01
	g._process(.05)
	assert(g.wob==0.)
	print("PERFORMANCE_PASS")
	var site=g.Colony.new()
	var old_data={}
	for field in site.FIELDS:
		if field not in ["depth","dig_zone","dig_start","dig_end"]: old_data[field]=site.get(field)
	old_data.count=site.count.slice(0,20)
	old_data.alpha=site.alpha.slice(0,20)
	old_data.count[19]=3
	old_data.count.append_array([1,2,3,4,5])
	old_data.alpha.append_array([0,1,0,0,0])
	var old_raw=JSON.stringify(old_data)
	assert(site.unpack_save("NEST6."+old_raw.sha256_text().left(16)+"."+Marshalls.utf8_to_base64(old_raw)))
	assert(site.count.size()==20 and site.count[19]==3 and site.alpha[4]==1 and site.count[9]==5)
	site.dna=1e10
	for d in range(10,15):
		assert(site.buy(d) and site.strength(d)>0)
	var first_time=site.dig_time()
	site.excavate(200,2)
	var resumed=g.Colony.new()
	assert(resumed.unpack_save(site.pack_save()))
	resumed.gain(resumed.next_goal())
	resumed.count.fill(1)
	resumed.reset()
	assert(resumed.eras==1 and resumed.dig_end==200+first_time)
	assert(resumed.excavate(199+first_time,0)=="")
	assert(resumed.excavate(200+first_time,0)!="")
	assert(resumed.bones[2]==1 and resumed.depth==1 and resumed.dig_time()>first_time)
	print("QUARRY_PASS")
	var sheet=load("res://art.gd").new()
	root.add_child(sheet)
	var counters=[0]
	sheet.draw.connect(func():
		for age_index in 5:
			sheet.era_tint=age_index
			for idx in 20:
				for phase_index in 5:
					sheet.clock=phase_index*.3
					sheet.dino(idx,Vector2(200,300),1.,1,phase_index*.25,phase_index==4)
					counters[0]+=1
	)
	for age_index in 5:
		var team=g.Colony.new()
		team.eras=age_index
		var flyers=0
		var grazers=0
		for idx in 20:
			if team.Atlas.flies(age_index,idx):
				flyers+=1
				team.count[idx]=1
				assert(team.collector()==idx)
				team.count[idx]=0
			if team.Atlas.form(age_index,idx)[0]=="H": grazers+=1
		assert(flyers>=3 and grazers>=8)
	sheet.queue_redraw()
	await process_frame
	await process_frame
	assert(counters[0]>=500)
	g.modal="Era ledger"
	g.intro=0.
	var before_era=g.c.eras
	var before_cash=g.c.dna
	for era_id in 5:
		g.touch(Vector2(82+136*era_id,173),0)
		assert(g.subject().eras%5==era_id)
		for j in 20:
			g.touch(Vector2(80+170*(j%4),310+145*floori(j/4.)),0)
			assert(g.reading and g.detail_id==j and g.modal=="")
			g.touch(Vector2(636,1152),0)
			assert(g.detail_id==(j+1)%20)
			g.touch(Vector2(72,1152),0)
			assert(g.detail_id==j)
			g.touch(Vector2(355,1152),0)
			assert(g.modal=="Era ledger")
	g.touch(Vector2(64,58),0)
	assert(g.guide_age==-1 and g.c.eras==before_era and g.c.dna==before_cash)
	print("GUIDE_PASS")
	var mine=g.Colony.new()
	mine.stamp_mine=100
	mine.advance_mine(106)
	assert(mine.shaft==1 and mine.stone==4)
	mine.advance_mine(106)
	assert(mine.shaft==1)
	mine.advance_mine(2000)
	assert(mine.strata()==1 and mine.bones[1]>0)
	for role in 4: assert(mine.train_mine(role,2000))
	var copy_mine=g.Colony.new()
	assert(copy_mine.unpack_save(mine.pack_save()))
	assert(copy_mine.shaft==mine.shaft and copy_mine.miners==mine.miners)
	copy_mine.advance_mine(600000)
	assert(copy_mine.strata()==5 and copy_mine.finds_mine.count(1)==6)
	copy_mine.count.fill(1)
	copy_mine.total=copy_mine.next_goal()
	var end_depth=copy_mine.shaft
	copy_mine.reset()
	assert(copy_mine.eras==1 and copy_mine.shaft==end_depth)
	print("EXCAVATION_PASS")
	assert(sheet.rigs.size()==100)
	for idx in 100:
		var frame=sheet.CELLS[idx]
		assert(frame[2]>100 and frame[3]>45)
		assert(frame[0]+frame[2]<=1440 and frame[1]+frame[3]<=900)
	print("SPRITE_PASS 100")
	print("ANATOMY_PASS ",shapes.size()," forms ",counters[0]," poses")
	sheet.queue_free()
	g.queue_free()
	await process_frame
	print("NEST_PASS")
	quit()
