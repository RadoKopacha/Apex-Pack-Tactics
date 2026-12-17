extends "res://art.gd"
const Colony=preload("res://colony.gd")
const E=Vector2(360,380)
const POS=[Vector2(209,562),Vector2(608,518),Vector2(139,255),Vector2(111,367),Vector2(486,607),Vector2(133,619),Vector2(600,411),Vector2(88,522),Vector2(596,280),Vector2(343,588)]
var c=Colony.new()
var roster=0
var tab=0
var previous=0
var chosen=0
func exit_map():
	tab=previous
	feedback()
	print("NEST_MAP_CLOSED")
func map_point(i):
	return Vector2([144,360,576][i%3]+[0,-24,18][int(i/3.)]*(1 if i%3==0 else (-1 if i%3==2 else 0)),354+int(i/3.)*207)
func map_touch(p):
	if p.y<135:
		exit_map()
		return
	for i in 9:
		if p.distance_to(map_point(i))<92:
			chosen=i
			feedback()
			return
	if p.y<1134 or p.y>1248: return
	var j=chosen%3
	if chosen>=6 and c.skills[chosen]:
		if c.rank(j): transact(true)
		else: tell("Need "+num(c.rank_cost(j))+" fossil shards")
	elif c.skills[chosen]: tell("Already learned")
	elif chosen>=3 and not c.skills[chosen-3]: tell("Learn "+c.SKILLS[chosen-3]+" first")
	elif c.learn(chosen):
		transact(true)
		tell(c.SKILLS[chosen]+" learned")
		print("NEST_SKILL")
	else: tell("Need "+num(c.COSTS[chosen]-c.dna)+" more DNA")
var press=-1
var held=0.
var point=E
var wob=0.
var wave=0.
var shake=0.
var cracks=3.
var spot=E
var care=13.
var hungry=-1
var dish=0
var event=0
var wait=15.
var impact=0.
var damage=0
var chain=0
var bloom=0.
func rock():
	return Vector2(365+110*sin(impact*.73),168+(9.-impact)*45)
func prize(seconds,taps,title):
	var n=ceilf(c.rate(false)*seconds+c.tap()*taps)
	c.gain(n)
	tell(title+"   +"+num(n)+" DNA")
	sparks(E,40)
	wave=.46
	c.save_game()
func hit_rock():
	damage+=1
	sparks(rock(),12)
	feedback(2 if damage==8 else 0)
	if damage==8:
		impact=0.
		shake=.32
		c.shards+=1
		c.rush=12.
		prize(120,250,"+1 shard")
func meteor(p,k):
	draw_set_transform(p,-.22,Vector2.ONE*k)
	poly([Vector2(-30,0),Vector2(-21,-98),Vector2(-8,-74),Vector2(3,-131+12*sin(clock*19)),Vector2(30,0)],Color("fe6b37"))
	poly([Vector2(-22,0),Vector2(-2,-78),Vector2(21,0)],GOLD)
	draw_circle(Vector2.ZERO,36,Color("ffb33366"))
	draw_circle(Vector2.ZERO,31,GOLD)
	draw_circle(Vector2.ZERO,26,Color("8b4232"))
	draw_circle(Vector2(-9,-7),9,Color("532e32"))
	draw_circle(Vector2(14,1),6,Color("532e32"))
	star(Vector2(-8,14),9,WHITE)
	draw_set_transform(Vector2.ZERO)
var flies=[]
var mystery=0.
var hits=0
var anim=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
var particles=[]
var texts=[]
var modal=""
var tip=""
var tip_time=0.
var falling=0.
var sleep_time=0.
var autosave=0.
var audio=preload("res://sound.gd").new()
var started=0
func _ready():
	font.font_names=PackedStringArray(["Arial","Roboto"])
	font.font_weight=800
	c.restore()
	if c.earned>0: modal="Welcome back!"
	add_child(audio)
	layout()
	get_viewport().size_changed.connect(layout)
	print("NEST_READY")
func layout():
	var size=get_viewport_rect().size
	scale=size/Vector2(720,1280)
func feedback(i=0):
	if c.muted: return
	if OS.get_name()=="Android": Input.vibrate_handheld([10,23,38,19][i])
	audio.play(i)
func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and tab==3:
		exit_map()
		return
	if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST or what==NOTIFICATION_WM_GO_BACK_REQUEST:
		press=-1
		sleep_time=Time.get_unix_time_from_system()
		c.save_game()
		if what==NOTIFICATION_WM_GO_BACK_REQUEST: get_tree().quit()
	elif what==NOTIFICATION_APPLICATION_RESUMED and sleep_time>0:
		c.away(Time.get_unix_time_from_system()-sleep_time)
		sleep_time=0.
		if c.earned>0: modal="Welcome back!"
		c.save_game()
func num(v):
	if not is_finite(v): return "∞"
	if v>=1e18:
		var exp10=floor(log(v)/log(10.))
		return "%.2fe%d"%[v/pow(10.,exp10),int(exp10)]
	if v>0 and v<10 and absf(v-round(v))>.001: return "%.2f"%v
	for i in range(5,0,-1):
		if v>=pow(1000,i): return "%.1f%s"%[v/pow(1000,i),["","K","M","B","T","Q"][i]]
	return str(int(v))
func tell(s):
	tip=s
	tip_time=2.
func pop(p,s,col=GOLD):
	texts.append([p,s,col,.88])
func sparks(p,n):
	for j in n:
		particles.append([p,Vector2.from_angle(randf()*TAU)*randf_range(70,360),randf_range(.27,.65)])
func windup(i):
	var remaining=(1.-c.phase[i])*c.DELAY[i]/c.speed(i)
	return sin(PI*clampf(1.-remaining/.34,0.,1.)) if anim[i]<=0 else 0.
func pos(i):
	var r=POS[i]+Vector2(11*sin(clock*1.8+i),0)
	if i==2:
		r+=Vector2(65*sin(clock*1.7),39*cos(clock*2))
		for a in flies:
			if a[2]==0: return r.lerp(a[0],clampf(a[1]/3.,0,1))
	var target=[Vector2(284,507),Vector2(537,503),Vector2(215,330),Vector2(198,421),Vector2(461,532),Vector2(268,497),Vector2(527,405),Vector2(178,483),Vector2(543,342),Vector2(408,504)][i]
	var a=maxf(anim[i],smoothstep(.0,.13,.13-(1.-c.phase[i])*c.DELAY[i]/c.speed(i)))
	var jump=sin(a*PI)
	return r.lerp(target,a)+Vector2((1 if i==1 or i==4 else -1)*windup(i)*19,-jump*[38,4,36,13,22,61,6,8,24,34][i])
func strike(i):
	if tab==3:
		c.gain(c.strength(i))
		if i==3: c.aura=7.+5*c.skills[4]
		if i==4:
			c.frenzy+=25
			if c.frenzy>=100:
				c.frenzy=0
				c.rush=9.
		return
	if not c.muted and tab!=3: audio.voice(i)
	c.gain(c.strength(i))
	anim[i]=1.
	wob=maxf(wob,.13)
	var contact=[Vector2(334,464),Vector2(443,432),Vector2(258,367),Vector2(248,397),Vector2(397,502),Vector2(303,471),Vector2(459,393),Vector2(242,395),Vector2(463,316),Vector2(345,485)][i]
	sparks(contact,6 if i!=1 else 14)
	if i!=1: pop(contact+Vector2([-50,0,-56,-81,41,-100,95,-75,29,25][i],[55,0,-68,12,53,30,-15,-40,-71,50][i]),"+"+num(c.strength(i)),MINT)
	if i in [7,9]: shake=.12
	if i==1:
		shake=.16
		feedback(2)
		sparks(Vector2(465,470),8)
		pop(Vector2(508,435),"CRIT +"+num(c.strength(i)))
	if i==3:
		c.aura=7.+5*c.skills[4]
		tell("STOMP   •   2× crew speed")
	if i==4:
		c.frenzy+=25
		if c.frenzy>=100:
			c.rush=9.
			c.frenzy=0
			tell("STAMPEDE   •   3× crew speed")
func crack(p,slam):
	var crit=cracks<0 and p.distance_to(spot)<52
	c.heat=minf(1.,c.heat+.065*(1.+c.skills[0]*.5))
	c.idle=0
	var n=c.tap()*(8 if bloom>0 else 1)*c.combo()*(10+10*c.skills[3] if slam else 1)
	if crit:
		n*=(5+2*c.gene[2]+c.rare[2])*(1+c.skills[6])*pow(1.1,c.mastery[2])
		cracks=5.
		c.burst=4.
	if slam or crit:
		wave=.46
		for i in 10:
			if c.active(i): strike(i)
	c.gain(n)
	wob=.32
	sparks(p,18 if slam or crit else 6)
	pop(p,("CRITICAL  " if crit else ("SLAM  " if slam else ""))+"+"+num(n),WHITE)
	feedback(2 if slam else (3 if crit else 0))
	if mystery>0:
		hits+=1
		if hits>=14-6*c.skills[8]:
			mystery=0
			var i=randi()%3
			c.rare[i]+=1
			tell("Hatched a shiny "+c.RARE[i]+"!")
			sparks(E,40)
			c.save_game()
func collect(a):
	if a[2]==0:
		c.burst=12.
		c.heat=1.
		c.idle=-10.
		tell("AMBER FLY   •   Crew frenzy!")
	else:
		chain+=1
		var n=ceilf(c.rate(false)*8+c.tap()*24)*chain*(1+2*c.skills[5])
		c.gain(n)
		pop(a[0],"×"+str(chain)+"  +"+num(n))
		if chain==6:
			c.shards+=1
			prize(60,150,"Clean sweep! +1 shard")
	sparks(a[0],16)
	flies.erase(a)
	feedback(3)
func transact(ok):
	if ok:
		feedback(1)
		c.save_game()
		print("NEST_BUY")
	else: tell("Need more DNA or shards")
func touch(p,id):
	if falling>0: return
	if modal!="":
		if modal=="The Asteroid" and p.y>=670 and p.y<775 and p.x>360:
			falling=1.5
			feedback(2)
		modal=""
		return
	if tab==3:
		map_touch(p)
		return
	if p.y>=704:
		if p.y<793:
			previous=tab
			tab=clampi(int(p.x/180),0,3)
			if tab==3:
				press=-1
				tip_time=0.
				chosen=maxi(0,c.skills.find(0))
			feedback()
			print("NEST_TAB_",tab)
			return
		if tab==0 and p.y<850:
			roster=0 if p.x<360 else 1
			feedback()
			print("NEST_ROSTER_",roster)
			return
		var i=int((p.y-850)/84) if tab==0 else int((p.y-793)/95)
		if i>=5: return
		if tab==0:
			i+=roster*5
			if c.count[i]>=10 and p.x<490: transact(c.merge(i))
			else:
				var bought=c.buy(i)
				transact(bought)
				if bought and not c.muted: audio.voice(i,true)
		elif tab==1:
			if i<3: transact(c.upgrade(i))
			elif i==3:
				c.muted=not c.muted
				c.save_game()
				feedback()
			else:
				if c.reward()>0: modal="The Asteroid"
				else: tell(num(c.next_goal()-c.lifetime)+" DNA to next prestige")
		elif i>=2:
			var j=i-2
			if c.relic[j]>0: tell("Already active")
			elif c.shards>=j+1:
				c.shards-=j+1
				c.relic[j]=1
				transact(true)
			else: tell("Earn shards with The Asteroid")
		return
	if impact>0 and p.distance_to(rock())<94:
		hit_rock()
		return
	if hungry>=0 and p.distance_to(pos(hungry)-Vector2(0,75))<54:
		c.mood[hungry]=18.
		hungry=-1
		tell("Fed!   2× speed for 18s")
		feedback(1)
		return
	for a in flies:
		if a[1]>=0 and p.distance_to(a[0])<56:
			collect(a)
			return
	if ((p-E)/Vector2(142,169)).length()<=1 and press<0:
		press=id
		held=0.
		started=Time.get_ticks_msec()
		point=p
		wob=.14
func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed: touch(to_local(e.position),e.index)
		elif e.index==press:
			held=maxf(held,(Time.get_ticks_msec()-started)*.001)
			if not e.canceled: crack(point,held>=1.)
			print("NEST_SLAM" if held>=1 else "NEST_TAP")
			press=-1
func spawn_event():
	if event==3:
		impact=9.
		damage=0
		feedback(2)
	elif event==4:
		bloom=12.
		c.rush=12.
		feedback(3)
	elif event==2:
		mystery=8.
		hits=0
	else:
		chain=0
		for j in (6 if event else 1):
			flies.append([Vector2(70+j*109,125),-j*.52,event])
	event=(event+1)%5
	wait=24.-8*c.relic[1]
func _process(dt):
	clock+=dt
	autosave+=dt
	if autosave>6:
		c.save_game()
		autosave=0.
	if press>=0: held=(Time.get_ticks_msec()-started)*.001
	if falling>0:
		falling-=dt
		if falling<=0:
			c.reset()
			press=-1
			hungry=-1
			flies.clear()
			mystery=0
			impact=0.
			bloom=0.
			tab=2
			sparks(E,80)
			shake=.38
			c.save_game()
			tell("New era   •   Fossil shards gained")
	c.idle+=dt
	if c.idle>.9: c.heat=maxf(0.,c.heat-dt*.17)
	wob-=dt
	shake-=dt
	wave-=dt
	tip_time-=dt
	if tab!=3 and modal=="": mystery-=dt
	cracks-=dt
	if cracks<0 and cracks+dt>=0: spot=E+Vector2(randf_range(-64,64),randf_range(-83,83))
	if cracks< -2.6-2*c.skills[2]: cracks=4.
	if tab!=3 and modal=="" and falling<=0:
		wait-=dt
		bloom-=dt
		if impact>0:
			impact-=dt
			if impact<=0:
				shake=.24
				prize(damage*4,damage*8,"Impact")
		if wait<=0: spawn_event()
	care-=dt
	if care<=0:
		var list=[]
		for i in 10:
			if c.active(i): list.append(i)
		if list.size():
			hungry=list.pick_random()
			dish=randi()%3
		care=22.
	c.aura-=dt
	c.burst-=dt
	c.rush-=dt
	c.auto+=dt
	if c.auto>=1.:
		c.auto-=1.
		c.gain(c.tap()*c.relic[0])
	for i in 10:
		c.mood[i]-=dt
		anim[i]=maxf(0.,anim[i]-dt*3)
		if not c.active(i): continue
		c.phase[i]+=dt*c.speed(i)/c.DELAY[i]
		if c.phase[i]>=1.:
			c.phase[i]-=1.
			strike(i)
	for a in flies.duplicate():
		if tab==3 or modal!="": continue
		a[1]+=dt
		if a[1]<0: continue
		if a[2]==0:
			a[0]=Vector2(65+56*a[1],240+72*sin(a[1]*2))
			if c.active(2) and a[1]>=3.: collect(a)
		else: a[0]+=Vector2(0,134)*dt
		if a[0].x>760 or a[0].y>677: flies.erase(a)
	for a in particles.duplicate():
		a[0]+=a[1]*dt
		a[1].y+=650*dt
		a[2]-=dt
		if a[2]<=0: particles.erase(a)
	for a in texts.duplicate():
		a[0].y-=dt*109
		a[3]-=dt
		if a[3]<=0: texts.erase(a)
	queue_redraw()
func tree_view():
	var colors=[GOLD,MINT,Color("ff9177")]
	draw_rect(Rect2(0,0,720,1280),Color("0b252c"))
	for j in 35:
		draw_rect(Rect2(0,140+j*23,720,24),Color("17444a").lerp(Color("0b252c"),j/35.))
	for j in 55:
		star(Vector2((j*193)%711,148+(j*53)%747),2+sin(clock+j),Color("f7de9166"))
	box(20,35,126,69,32,Color("235059"))
	label(20,80,"‹  Nest",26,WHITE,126)
	label(174,84,"Skill tree",44)
	label(445,61,num(c.dna)+" DNA",25,GOLD,250)
	label(445,97,num(c.shards)+" shards",21,MINT,250)
	for j in 3:
		var col=colors[j]
		var x=map_point(j).x
		draw_line(Vector2(360,167),Vector2(x,242),col.darkened(.43),5,true)
		draw_line(Vector2(x,240),Vector2(x,350),col.darkened(.43),5,true)
		box(x-80,215,160,50,24,INK)
		label(x-80,249,["TALON","HERD","AMBER"][j],22,col,160)
		for row in 2:
			var idx=j+row*3
			var a=map_point(idx)
			var b=map_point(idx+3)
			var edge=col if c.skills[idx] else Color("476069")
			draw_line(a,b,edge,6,true)
			star(a.lerp(b,.68),11,edge)
	oval(Vector2(360,180),27,36,GOLD)
	oval(Vector2(355,175),18,26,WHITE)
	star(Vector2(362,184),15,Color("df8432"))
	for i in 9:
		var p=map_point(i)
		var col=colors[i%3]
		var done=c.skills[i]
		var locked=i>=3 and not c.skills[i-3]
		if i==chosen:
			draw_circle(p,72+sin(clock*4)*3,Color(col,.16))
			draw_arc(p,68,0,TAU,64,WHITE,3,true)
		draw_circle(p,58,col if not locked else Color("48636b"))
		draw_circle(p,52,Color("102c33") if not done else col.darkened(.69))
		if locked:
			draw_arc(p-Vector2(0,5),15,PI,TAU,24,WHITE,5,true)
			box(p.x-21,p.y-6,42,29,6,WHITE)
			draw_circle(p+Vector2(0,6),4,INK)
		else:
			dino([0,3,2,1,4,0,3,1,2][i],p,.62,1,0.,i>=6,done>0)
		if done:
			draw_circle(p+Vector2(43,37),17,MINT)
			draw_polyline(PackedVector2Array([p+Vector2(35,37),p+Vector2(41,43),p+Vector2(51,31)]),INK,4,true)
		box(p.x-103,p.y+74,206,39,14,Color("0b252c"))
		label(p.x-103,p.y+101,c.SKILLS[i],22,col if not locked else WHITE,206)
	var node=chosen
	var j=node%3
	var done=c.skills[node]>0
	var rank=done and node>=6
	var locked=node>=3 and not c.skills[node-3]
	box(18,918,684,342,36,Color("1b4248"))
	label(40,978,c.SKILLS[node],36,WHITE,640)
	label(40,1022,c.PERKS[node],28,colors[j],640)
	var detail=["Build the combo ring faster","Increase every helper’s output","Keep amber cracks open longer","Hold the egg for one second","Extend the Triceratops aura","Triple meteor shower rewards","Double the critical multiplier","Make merged dinos stronger","Hatch a shiny with fewer taps"][node]
	if rank: detail=["Tap","Crew","Crit"][j]+" mastery   Lv "+str(c.mastery[j])+"   •   +10% each rank"
	if locked: detail="Requires "+c.SKILLS[node-3]
	label(40,1085,tip if tip_time>0 else detail,24,GOLD if tip_time>0 else WHITE,640)
	var action="Learn for "+num(c.COSTS[node])+" DNA"
	if locked: action="Locked"
	if done: action="Learned"
	if rank: action="Rank up   •   "+num(c.rank_cost(j))+" shards"
	box(53,1134,614,94,29,colors[j] if not locked else Color("779497"))
	label(53,1192,action,29,INK,614)
func drawer():

	draw_rect(Rect2(0,704,720,576),Color("102c33"))
	for i in 4:
		var x=i*180
		box(x+6,713,168,69,21,GOLD if tab==i else Color("20444a"))
		label(x,758,["Dinos","Upgrades","Hatchery","Skills"][i],26,INK if tab==i else WHITE,180)
	if tab==3:
		tree_view()
		return
	if tab==0:
		for j in 2:
			box(13+j*350,791,343,52,16,Color("316a66") if roster==j else INK)
			label(13+j*350,826,["First crew","Giants & hunters"][j],23,MINT if roster==j else WHITE,343)
	for row in 5:
		var i=row+roster*5 if tab==0 else row
		var y=850+row*84 if tab==0 else 793+row*95
		box(13,y,694,80 if tab==0 else 87,19,Color("21474c"))
		var title=""
		var desc=""
		var price=""
		var ok=false
		if tab==0:
			dino(i,Vector2(70,y+47),.47 if i==7 else .56,1,0.,c.alpha[i]>0,c.relic[2]>0)
			title=c.NAMES[i]+"  ×"+str(c.count[i])
			if c.alpha[i]>0: title+="  ♛"+str(c.alpha[i])
			desc=c.TRAITS[i] if not c.active(i) else str(c.owned(i)%25)+"/25 to ×2   •   "+num(c.strength(i))+"/hit"
			if c.count[i]>=10: desc="MERGE 10   ›   ALPHA  ×"+str(25+15*c.skills[7])
			price="Buy "+num(c.price(i))
			ok=c.dna>=c.price(i)
		elif tab==1:
			star(Vector2(66,y+44),28,[GOLD,MINT,Color.CORAL,WHITE,Color.ORANGE][i])
			if i<3:
				title=c.GENES[i]+"   Lv "+str(c.gene[i])
				desc=["Tap power +100%","Food • +40% crew power","Critical multiplier +2"][i]
				price=num(c.cost(i))
				ok=c.dna>=c.cost(i)
			elif i==3:
				title="Sound & vibration"
				desc="Tap to toggle feedback"
				ok=not c.muted
				price="On" if ok else "Off"
			else:
				title="Asteroid   •   +"+num(c.prestige)+"%"
				desc=num(c.lifetime)+" / "+num(c.next_goal())+" DNA"
				box(128,y+74,340,6,3,INK)
				if c.progress()>.025: box(128,y+74,340*c.progress(),6,3,GOLD)
				ok=c.reward()>0
				price="+"+num(c.reward())+" levels" if ok else str(floori(100*c.progress()))+"%"
		else:
			if i==0:
				label(37,y+37,"Shards "+num(c.shards)+"   •   Prestige +"+num(c.prestige)+"%",26,GOLD)
				label(37,y+69,"Catch a wobble with %d taps to hatch a shiny"%(14-6*c.skills[8]),22,WHITE)
				continue
			if i==1:
				for j in 3:
					dino([0,2,3][j],Vector2(55+j*228,y+45),.43,1,0.,false,true)
					label(96+j*228,y+36,c.RARE[j],19,MINT)
					label(96+j*228,y+65,["Tap +25%","Crew +20%","Crit +1"][j]+" ×"+str(c.rare[j]),17)
				continue
			var j=i-2
			star(Vector2(66,y+44),27,MINT)
			title=c.RELICS[j]
			desc=["One free tap per second","Events every 16s","Permanent neon skins"][j]
			price="Owned" if c.relic[j] else str(j+1)+" shard"+("s" if j else "")
			ok=c.shards>j and c.relic[j]==0
		label(127,y+36,title,26 if title.length()<21 else 22)
		label(127,y+67,desc,20,MINT)
		box(502,y+10,192,67,17,GOLD if ok else Color("315b60"))
		label(502,y+53,price,20 if price.length()>11 else 25,INK if ok else WHITE,192)
func _draw():
	if tab==3 and modal=="":
		tree_view()
		return
	var stage=int(c.total>=2500)+int(c.total>=30000)
	valley(stage)
	var offset=Vector2(sin(clock*148)*6,cos(clock*156)*4) if shake>0 else Vector2.ZERO
	var pulse=1.+maxf(wob,0.)*.16*sin(41*wob)+(.045*sin(clock*20) if mystery>0 else 0.)
	var charge=minf(1.,held) if press>=0 else 0.
	shell(E+offset,sin(clock*30)*maxf(wob,0.)*.44+(.15*sin(clock*17) if mystery>0 else 0.),pulse, c.heat,charge)
	if wave>0: draw_arc(E,160+(1.-wave/.46)*280,0,TAU,90,Color(1,1,.8,wave*2),9,true)
	if cracks<0:
		draw_circle(spot,41,Color("ff800080"))
		draw_circle(spot,29,Color("ed6718"))
		draw_polyline(PackedVector2Array([spot+Vector2(12,-29),spot+Vector2(-11,1),spot+Vector2(10,0),spot+Vector2(-9,27)]),WHITE,8,true)
		star(spot+Vector2(13,-26),13+5*sin(clock*8),GOLD)
	for i in [3,6,8]:
		if not c.active(i): continue
		var d=1 if i==3 else -1
		var a=Vector2(0 if d==1 else 720,POS[i].y+31)
		var b=a+Vector2(212*d,0)
		poly([a,b,b+Vector2(-27*d,26),a+Vector2(92*d,42),a+Vector2(0,94)],Color("47363a"))
		poly([a,b,b+Vector2(-29*d,15),a+Vector2(68*d,25),a+Vector2(0,48)],Color("926245"))
		limb(a,b,7,Color("79ad53") if stage==0 else Color("c58453"))
		for j in 3:
			var q=a+Vector2((22+28*j)*d,0)
			poly([q,q+Vector2(10*d,29-j*4),q+Vector2(20*d,0)],Color("396356") if stage==0 else Color("753e39"))
	for i in [3,1,4,0,2,5,6,7,8,9]:
		if not c.active(i): continue
		var p=pos(i)+offset
		if i!=2: oval(Vector2(POS[i].x,POS[i].y+29),53,9,Color("12333755"))
		if c.mood[i]>0 or c.rush>0 or c.aura>0: oval(p,84,48,Color("ffd03966"))
		if i==0 and not c.active(5) and not c.active(7):
			for j in mini(3,c.count[i]-1): dino(0,p-Vector2(48+j*49,-22+12*(j%2)),.49,1,anim[i])
		dino(i,p,[.86,1.12,.9,1.03,.96,.78,1.02,.99,.96,1.06][i]*(1.11 if c.alpha[i] else 1.),1 if p.x<360 or i in [1,6] else -1,anim[i],c.alpha[i]>0,c.relic[2]>0,windup(i))
		if i==4 and anim[i]>0: draw_arc(p-Vector2(42,19),44-anim[i]*25,2.4,4.,20,WHITE,4)
	if hungry>=0:
		var p=pos(hungry)-Vector2(0,75)
		box(p.x-49,p.y-25,98,50,24,WHITE)
		label(p.x-49,p.y+8,["Fern","Berry","Bone"][dish],22,INK,98)
	for a in flies:
		if a[1]<0: continue
		var p=a[0]
		if a[2]:
			meteor(p,1.)
			continue
		else:
			for j in [-1,1]: oval(p+Vector2(j*19,-15+sin(clock*40)*6),15,9,WHITE)
		draw_circle(p,24,Color("f89423"))
		star(p,19,WHITE)
	if impact>0:
		var r=rock()
		meteor(r,1.9)
		box(r.x-78,r.y+73,156,15,7,INK)
		box(r.x-75,r.y+76,(8-damage)*18.75,9,4,GOLD)
	if bloom>0:
		for i in 12:
			star(E+Vector2.from_angle(clock+i*TAU/12)*191,10,GOLD)
	for a in particles: star(a[0],8*a[2]+3,GOLD)
	for a in texts:
		var x=clampf(a[0].x-145,0,430)
		label(x,a[0].y-23,a[1],31,INK,290)
		label(x,a[0].y-26,a[1],31,a[2],290)
	box(18,19,684,98,33,INK)
	star(Vector2(61,67),27,GOLD)
	label(99,81,num(c.dna)+" DNA",31 if num(c.dna).length()>6 else 41)
	label(400,60,"+"+num(c.rate())+" / sec",25,MINT,289)
	label(400,93,["JUNGLE","VOLCANO","METEOR TWILIGHT"][stage]+"   /   v0.2",16,WHITE,289)
	box(203,128,314,49,22,INK)
	label(207,161,"×"+str(c.combo()),26,GOLD,72)
	label(282,159,"Frenzy",19)
	box(360,146,137,14,7,Color("456260"))
	if c.frenzy: box(360,146,c.frenzy*1.37,14,7,MINT)
	var info="Tap the egg   •   Hold to slam"
	if c.total>5: info="+"+num(c.tap()*c.combo())+" per tap   •   Hold to slam"
	if c.burst>0: info="Amber boost   "+str(ceili(c.burst))+"s"
	if c.aura>0: info="Stomp   ×2   "+str(ceili(c.aura))+"s"
	if c.rush>0: info="Stampede   ×3   "+str(ceili(c.rush))+"s"
	if cracks<0: info="Hit the glowing crack!"
	if tip_time>0: info=tip
	if mystery>0: info="HATCH!   "+str(hits)+" / "+str(14-6*c.skills[8])+"   •   "+str(ceili(mystery))+"s"
	if impact>0: info="Break the meteor!   "+str(damage)+"/8    "+str(ceili(impact))+"s"
	if bloom>0: info="Gold bloom   •   8× taps    "+str(ceili(bloom))+"s"
	if flies.size() and flies[0][2]: info="Meteor shower   •   "+str(chain)+"/6"
	if charge>=1: info="Release for "+str(10+10*c.skills[3])+"×!"
	box(87,642,546,51,25,INK)
	label(87,676,info,23,GOLD if tip_time>0 or charge>=1 else WHITE,546)
	drawer()
	if modal!="":
		draw_rect(Rect2(0,0,720,1280),Color("061a21bf"))
		box(38,471,644,325,35,INK)
		label(38,547,modal,42,GOLD,644)
		if modal=="The Asteroid":
			label(38,602,"Trade crew, DNA & upgrades for "+num(c.reward())+" shards",21,WHITE,644)
			label(38,644,"Permanent bonus  +"+num(c.prestige)+"%  →  +"+num(c.available())+"%",22,MINT,644)
			label(39,733,"Cancel",30,WHITE,318)
			box(365,670,292,97,26,GOLD)
			label(365,731,"Reset",32,INK,292)
		else:
			label(38,634,"Crew earned +"+num(c.earned)+" DNA",32,MINT,644)
			label(38,726,"Tap to continue",25,WHITE,644)
	if falling>0:
		var p=Vector2(650,-95).lerp(E,1.-falling/1.5)
		poly([p+Vector2(-64,-56),p+Vector2(189,-308),p+Vector2(79,35)],Color.CORAL)
		draw_circle(p,90,GOLD)
		draw_circle(p,77,Color("9b5642"))
		for j in [-1,1]:
			draw_circle(p+Vector2(30*j,-20),18,WHITE)
			draw_circle(p+Vector2(30*j,-14),9,INK)
		oval(p+Vector2(0,31),15,19,INK)
