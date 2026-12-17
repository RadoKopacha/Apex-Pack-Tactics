extends "res://hunting.gd"
var bulk=0
var hold_id=-1
var hold_item=-1
var hold_tab=0
var hold_origin=Vector2.ZERO
var hold_seconds=0.
var next_buy=3.
var detail_id=-1
var utility=false
var pending=""
var hint=""
var scroll_id=-1
var scroll_at=0.
var scroll_origin=0.
var scroll_y=0.
var hatch_fx=0.
func batch(i,kind):
	var n=0
	var limit=[1,10,100,10000][bulk]
	for j in limit:
		if not (c.buy(i) if kind==0 else c.upgrade(i)): break
		n+=1
	return n
func purchase(i,id,p):
	var n=batch(i,tab)
	transact(n>0)
	if not n: return
	if tab==0:
		if not crew.has(i):
			rotate_crew(true)
			if not crew.has(i): crew[-1]=i
		if not c.muted: audio.voice(i,true)
	hold_id=id
	hold_tab=tab
	hold_item=i
	hold_origin=p
	hold_seconds=0.
	next_buy=3.
func repeat_buy(dt):
	if hold_id<0: return
	if tab!=hold_tab or menu or utility or page>=0 or hunt!="" or modal!="" or intro>0:
		hold_id=-1
		return
	hold_seconds+=dt
	while hold_seconds>=next_buy:
		var n=batch(hold_item,hold_tab)
		if n==0:
			hold_id=-1
			tell("Out of DNA")
			break
		if next_buy==3.: print("HOLD_BUY")
		next_buy+=.18
		feedback()
		c.save_game()
func shell_hit(amount):
	c.wear+=amount
	if c.wear<c.hardness(): return
	c.egg+=1
	c.wear=0
	hatch_fx=.53
	shatter(E)
	var award=ceilf((10+c.egg*2)*c.tap()+c.rate(false)*2)
	c.gain(award)
	tell("Egg "+str(c.egg)+" hatched   +"+num(award))
	c.save_game()
func utilities(p):
	if p.y<140:
		utility=false
		pending=""
	elif p.y>=265 and p.y<685:
		var j=int((p.y-265)/140)
		if not c.relic[j] and c.shards>=j+1:
			c.shards-=j+1
			c.relic[j]=1
			transact(true)
	elif p.y>=790 and p.y<910:
		pending=""
		DisplayServer.clipboard_set(c.pack_save())
		hint="Code copied. Save it before changing apps."
	elif p.y>=945 and p.y<1070:
		if pending=="":
			var code=DisplayServer.clipboard_get()
			if Colony.new().unpack_save(code):
				pending=code
				hint="Tap again to replace current progress."
			else: hint="Copy a valid Amber Nest save first."
		else:
			if c.unpack_save(pending):
				c.save_game()
				get_tree().reload_current_scene()
			pending=""
func utility_draw():
	draw_rect(Rect2(0,0,720,1280),INK)
	label(42,84,"‹ Nest",28,MINT)
	label(0,177,"Nest keepsakes",39,WHITE,720)
	label(0,228,num(c.shards)+" fossil shards",24,GOLD,720)
	for j in 3:
		var y=265+j*140
		box(30,y,660,123,24,Color("21474c"))
		label(62,y+48,c.RELICS[j],30)
		label(62,y+91,["One tap per second","Events every 16s","Gold markings"][j],22,MINT)
		label(470,y+72,"Owned" if c.relic[j] else str(j+1)+" shards",24,GOLD,200)
	label(0,742,"Save transfer",32,WHITE,720)
	for i in 2:
		box(50,790+i*155,620,120,23,GOLD if not i else MINT)
		label(50,862+i*155,["Copy save code","Paste save code" if pending=="" else "Confirm replacement"][i],32,INK,620)
	label(0,1135,hint,24,WHITE,720)
	label(0,1203,"Keep the code in Notes for your next install.",22,MINT,720)
func stats_draw():
	var i=detail_id
	draw_rect(Rect2(0,0,720,1280),Color("081f2ae8"))
	box(36,192,648,905,35,INK)
	label(36,275,c.NAMES[i],39,GOLD,648)
	dino(i,Vector2(360,459),1.85,1,.25+.25*sin(clock*4),c.alpha[i]>0,c.relic[2]>0)
	label(36,599,c.TRAITS[i],27,WHITE,648)
	label(36,667,["Juvenile","Adult","Elder","Ancient"][c.stage(i)]+"   •   "+str(c.owned(i))+" owned",28,MINT,648)
	label(36,748,num(c.strength(i))+" DNA per hit",28,WHITE,648)
	label(36,809,"Every %.2fs"%[c.DELAY[i]/c.speed(i)],28,WHITE,648)
	label(36,885,"Evolves at 10, 25 and 50 copies",23,GOLD,648)
	label(36,1004,"Tap to return",26,MINT,648)

const Colony=preload("res://colony.gd")
const E=Vector2(360,380)
const POS=[Vector2(145,550),Vector2(570,550),Vector2(115,354),Vector2(605,354)]
var crew=[]
var rotate_time=0.
var shift=0
var motion={}
var show_hit=0.

func rotate_crew(force=false):
	var ready=[]
	for q in 20:
		var i=(roster*5+q)%20
		if c.active(i): ready.append(i)
	if ready.is_empty():
		crew.clear()
		return
	if force: shift=0
	elif ready.size()>4: shift=(shift+1)%ready.size()
	crew.clear()
	for j in mini(4,ready.size()): crew.append(ready[(shift+j)%ready.size()])
	if hungry>=0 and not crew.has(hungry): hungry=-1
	rotate_time=12.
	
func update_motion(dt):
	show_hit-=dt
	
	rotate_time-=dt
	if rotate_time<=0 and (hungry<0 or rotate_time< -4.) and (rotate_time< -1. or motion.is_empty()):
		rotate_crew()
	for i in motion.keys():
		motion[i]+=dt
		var t=motion[i]
		if t>=.57:
			motion.erase(i)
			anim[i]=0.
			continue
		anim[i]=smoothstep(.10,.24,t)*(1.-smoothstep(.24,.48,t))
		if t>=.24 and t-dt<.24 and crew.has(i):
			var where=contact(i)
			wob=maxf(wob,.10)
			sparks(where,5)
			if show_hit<=0:
				pop(where,"+"+num(c.strength(i)),MINT)
				show_hit=.8
			if not c.muted: audio.voice(i)
			if i in [1,7,9]:
				shake=.075
				if not c.muted: audio.play(2,.8,-17.)
func contact(i):
	return [Vector2(287,470),Vector2(433,470),Vector2(252,359),Vector2(468,359)][maxi(0,crew.find(i))]

var c=Colony.new()
var roster=0
var chapter=0
var tab=0
var menu=false
var swipe_fx=0.
var slash_dir=Vector2.RIGHT
var last_tool=0
var ember=0.
var freeze_time=0.
func calls(p):
	if p.y<200 or p.y>=1100:
		menu=false
		feedback()
		return
	if p.y>=390 and p.y<900:
		c.tool_id=int((p.y-390)/170)
		feedback(1)
		c.save_game()
		print("NEST_TOOL_",c.tool_id)
	elif p.y>=938 and p.y<1040:
		c.muted=not c.muted
		c.save_game()
		feedback()
func unleash(delta):
	last_tool=c.tool_id
	slash_dir=delta.normalized()
	c.power=0
	swipe_fx=.54
	wob=.45
	shake=.19
	wave=.46
	sparks(E,46)
	feedback(2)
	var n=c.tap()*c.combo()
	match last_tool:
		0:
			n=n*(7 if c.early() else 24)+c.rate(false)*(1 if c.early() else 4)
			tell("Shell echo   +"+num(n))
		1:
			n*=4 if c.early() else 12
			ember=9.
			tell("Sun bloom   •   3× taps")
		2:
			n*=4 if c.early() else 12
			freeze_time=8.
			c.rush=maxf(8.,c.rush)
			tell("Herd call   •   3× crew")
	n*=1+c.skills[12]
	shell_hit(6)
	attack_guardian(8)
	c.gain(n)
	pop(E-Vector2(0,55),"+"+num(n),WHITE)
	c.save_game()
	print("NEST_STRIKE_",last_tool)
func calls_view():
	draw_rect(Rect2(0,0,720,1280),Color("071f29"))
	valley(0)
	draw_rect(Rect2(0,0,720,1280),Color("092733c9"))
	label(0,87,"A M B E R   N E S T",23,GOLD,720)
	label(0,163,"Nest calls",53,WHITE,720)
	box(27,217,666,1015,40,Color("f7ebce"))
	label(40,281,"Choose a call",36,INK,640)
	label(40,327,"Fill the meter, then swipe across the egg.",25,INK,640)
	for j in 3:
		var y=390+j*170
		var active=j==c.tool_id
		box(51,y,618,149,25,Color("13504e") if active else Color("e9d8b5"))
		draw_circle(Vector2(130,y+74),53,Color("163c41"))
		emblem(j,Vector2(130,y+78),1.,.6)
		label(207,y+53,CALLS[j],30,WHITE if active else INK)
		label(207,y+92,["Echoes your taps and crew","3× tap power for 9s","3× crew speed for 8s"][j],22,GOLD if active else INK)
		label(207,y+123,["An instant burst of DNA","Warm the egg with sunlight","Slows time around the nest"][j],20,WHITE if active else Color("506761"))
		draw_circle(Vector2(614,y+46),17,MINT if active else Color("c5ae86"))
		if active: draw_polyline(PackedVector2Array([Vector2(605,y+46),Vector2(612,y+53),Vector2(623,y+39)]),INK,4,true)
	label(71,995,"Sound & vibration",29,INK)
	box(485,938,158,84,38,Color("34634f") if not c.muted else Color("685d50"))
	label(485,991,"Off" if c.muted else "On",28,WHITE,158)
	label(55,1078,"Lifetime DNA   "+num(c.lifetime)+"     /     v0.6",23,INK,610)
	box(54,1110,612,94,32,INK)
	label(54,1170,"Back to nest",32,WHITE,612)
func strike_fx():
	var t=1.-swipe_fx/.54
	var col=[GOLD,Color("ffaf4e"),MINT][last_tool]
	for j in 3:
		draw_arc(E,30+250*t+j*24,0,TAU,72,Color(col,1.-t),5,true)
	for j in 12:
		var q=Vector2.from_angle(j*TAU/12+t*.3)
		star(E+q*(90+t*184),15*(1.-t),col)
	emblem(last_tool,E,1.8-t*.8,0.)
var previous=0
var chosen=0
func exit_map():
	scroll_id=-1
	tab=previous
	feedback()
	print("NEST_MAP_CLOSED")
func map_point(i):
	i=i%9
	return Vector2([144,360,576][i%3]+[0,-24,18][int(i/3.)]*(1 if i%3==0 else (-1 if i%3==2 else 0)),354+int(i/3.)*303-scroll_y)
func map_touch(p):
	if p.y<135:
		exit_map()
		return
	if p.y<211:
		chapter=clampi(int(p.x/180),0,3)
		scroll_y=0.
		chosen=chapter*9
		tip_time=0
		return
	for i in range(chapter*9,chapter*9+9):
		if map_point(i).y>=284 and map_point(i).y<=842 and p.distance_to(map_point(i))<92:
			chosen=i
			feedback()
			return
	if p.y<1134 or p.y>1248: return
	var j=chosen%3
	if chosen>=6 and chosen<9 and c.skills[chosen]:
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
var wait=25.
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
var anim=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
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
	rotate_crew(true)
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
	if what in [NOTIFICATION_WM_GO_BACK_REQUEST,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		hold_id=-1
		scroll_id=-1
		press=-1
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and (utility or detail_id>=0 or hunt!=""):
		utility=false
		pending=""
		detail_id=-1
		hunt=""
		return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and page>=0:
		page=-1
		return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and menu:
		menu=false
		return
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
	return sin(PI*clampf(motion.get(i,.19)/.19,0.,1.))
func pos(i):
	var slot=maxi(0,crew.find(i))
	var r=POS[slot]+Vector2(9*sin(clock*1.8+i),0)
	var dir=1 if slot%2==0 else -1
	if i==2:
		r+=Vector2(16*sin(clock*1.7),-35+16*cos(clock*2))
		for a in flies:
			if a[2]==0: return r.lerp(a[0],clampf(a[1]/3.,0,1))
	var a=anim[i]
	var jump=sin(a*PI)
	var target=contact(i)+Vector2(-dir*55,26)
	return r.lerp(target,a)+Vector2(-dir*windup(i)*14,-jump*(35 if i in [0,5,11,12] else 11))
func strike(i):
	c.gain(c.strength(i))
	if i==3: c.aura=7.+5*c.skills[4]+6*c.skills[31]
	if i==4:
		c.frenzy+=25+25*c.skills[25]
		if c.frenzy>=100:
			c.rush=9.+5*c.skills[28]
			c.frenzy=0
	if crew.has(i) and not motion.has(i) and tab!=3 and page<0:
		motion[i]=0.
func attack_guardian(amount):
	if boss<=0: return
	hp-=amount+c.skills[9]
	if hp<=0:
		boss=0.
		shatter(E)
		tell(c.victory())
		c.save_game()
		print("GUARDIAN_WON")
func crack(p,slam):
	c.taps+=1
	if boss<=0: c.since+=1
	c.power=mini(8,c.power+(2 if slam else 1)*(1+c.skills[24]))
	var crit=cracks<0 and p.distance_to(spot)<52
	c.heat=minf(1.,c.heat+(.032 if c.early() else .055)*(1.+c.skills[0]*.5))
	c.idle=0
	var n=c.tap()*(3 if ember>0 else 1)*(8 if bloom>0 else 1)*c.combo()*(c.slam_power() if slam else 1)
	if crit:
		n*=((3 if c.early() else 5)+2*c.gene[2]+c.rare[2])*(1+c.skills[6])*(1+c.skills[27])*pow(1.1,c.mastery[2])
		cracks=5.
		c.burst=4.
	shell_hit(4 if slam else (2 if crit else 1))
	attack_guardian(5 if slam else (3 if crit else 1))
	if slam or crit:
		wave=.46
		for i in 20:
			if c.active(i): strike(i)
	c.gain(n)
	wob=.32
	sparks(p,18 if slam or crit else 6)
	pop(p,("CRITICAL  " if crit else ("SLAM  " if slam else ""))+"+"+num(n),WHITE)
	feedback(2 if slam else (3 if crit else 0))
	if mystery>0:
		hits+=1
		if hits>=c.hatch_hits():
			mystery=0
			var i=randi()%3
			c.rare[i]+=1
			tell("Hatched a shiny "+c.RARE[i]+"!")
			sparks(E,40)
			c.save_game()
func collect(a):
	if a[2]==0:
		c.burst=12.
		c.heat=maxf(c.heat,.5 if c.early() else 1.)
		c.idle=-4. if c.early() else -10.
		tell("AMBER FLY   •   Crew frenzy!")
	else:
		chain+=1
		var n=ceilf(c.rate(false)*8+c.tap()*24)*chain*(1+2*c.skills[5])*(1+c.skills[29])*(.18 if c.early() else 1.)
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
	if hold_id>=0: hold_id=-1
	if id==scroll_id: scroll_id=-1
	if falling>0: return
	if modal!="":
		if modal=="The Asteroid" and p.y>=670 and p.y<775 and p.x>360:
			falling=1.5
			feedback(2)
		modal=""
		return
	if hunt!="":
		hunt_touch(c,p)
		feedback()
		return
	if detail_id>=0:
		detail_id=-1
		return
	if utility:
		utilities(p)
		return
	if page>=0:
		camp_touch(c,p)
		feedback()
		return
	if intro>0:
		intro=0.
		return
	if menu:
		calls(p)
		return
	if tab==3:
		if p.y>210 and p.y<900:
			scroll_id=id
			scroll_origin=p.y
			scroll_at=scroll_y
			map_touch(p)
			return
		map_touch(p)
		return
	if p.y<120 and p.x>=377 and p.x<=596:
		press=-1
		report=""
		page=0
		feedback()
		print("FIELD_CAMP")
		return
	if (p.y<120 and p.x>596) or (p.y>=635 and p.y<704 and p.x<119):
		press=-1
		menu=true
		feedback()
		print("NEST_MENU")
		return
	if p.y>=704:
		if p.y<793:
			previous=tab
			tab=clampi(int(p.x/180),0,3)
			if tab==2:
				hunt="map"
				tab=previous
				press=-1
				print("NEST_TAB_2")
				return
			if tab==3:
				scroll_y=0
				press=-1
				tip_time=0.
				chosen=maxi(0,c.skills.find(0))
				chapter=int(chosen/9.)
				scroll_y=200. if chosen%9>=6 else 0.
			feedback()
			print("NEST_TAB_",tab)
			return
		if p.y<850:
			if p.x>=577:
				bulk=(bulk+1)%4
				feedback()
				return
			if tab==1: return
			roster=clampi(int(p.x/144),0,3)
			feedback()
			rotate_crew(true)
			print("NEST_ROSTER_",roster)
			return
		var i=int((p.y-850)/84)
		if i>=5: return
		if tab==0:
			i+=roster*5
			if p.x<125: detail_id=i
			elif c.count[i]>=10 and p.x<490: transact(c.merge(i))
			else: purchase(i,id,p)
		elif tab==1:
			if i<3: purchase(i,id,p)
			elif i==3:
				utility=true
				hint=""
			else:
				if c.reward()>0: modal="The Asteroid"
				else: tell(num(c.next_goal()-c.lifetime)+" DNA to next prestige")
		return
	if impact>0 and p.distance_to(rock())<94:
		hit_rock()
		return
	if hungry>=0 and p.distance_to(pos(hungry)-Vector2(0,75))<54:
		c.mood[hungry]=18.+12*c.skills[13]
		hungry=-1
		tell("Fed!   "+str(2+c.skills[22])+"× speed for "+str(18+12*c.skills[13])+"s")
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
	if e is InputEventScreenDrag:
		var pos2=to_local(e.position)
		if e.index==hold_id and pos2.distance_to(hold_origin)>46: hold_id=-1
		if e.index==scroll_id: scroll_y=clampf(scroll_at+scroll_origin-pos2.y,0.,210.)
	if e is InputEventScreenTouch:
		if not e.pressed and e.index==hold_id: hold_id=-1
		if tab==3 and not e.pressed and e.index==scroll_id:
			scroll_id=-1
			var release=to_local(e.position)
			if not e.canceled and absf(release.y-scroll_origin)<14: map_touch(release)
			return
		if e.pressed: touch(to_local(e.position),e.index)
		elif e.index==press:
			held=maxf(held,(Time.get_ticks_msec()-started)*.001)
			var delta=to_local(e.position)-point
			if not e.canceled:
				if c.power>=8 and delta.length()>=105: unleash(delta)
				else: crack(point,held>=1.)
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
	audio.score(int(c.total>=2500)+int(c.total>=30000),c.music and not c.muted,dt)
	simulate(dt)
	repeat_buy(dt)
	hatch_fx-=dt
	if hunt!="" or utility or detail_id>=0:
		c.gain(c.rate(false)*dt)
		if hunt!="": hunting_step(c,dt)
		queue_redraw()
		return
	if intro>0 and modal=="":
		intro-=dt
		queue_redraw()
		return
	if page<0 and tab!=3 and modal=="" and not menu and falling<=0:
		if boss>0:
			boss-=dt
			if boss<=0: tell("Guardian escaped")
		elif c.since>=40 and impact<=0 and mystery<=0 and flies.is_empty() and press<0:
			c.since=0
			intro=2.3
			boss=18.
			maxhp=22+mini(30,c.wins*3)
			hp=maxhp
			if not c.muted: audio.voice(9,true)
	if menu:
		queue_redraw()
		return
	update_motion(dt)
	ember-=dt
	freeze_time-=dt
	swipe_fx-=dt
	autosave+=dt
	if autosave>6:
		var medal=c.discover()
		if medal!="" and tip_time<=0: tell(medal+"   +5% DNA")
		c.save_game()
		autosave=0.
	if press>=0: held=(Time.get_ticks_msec()-started)*.001
	if falling>0:
		falling-=dt
		if falling<=0:
			c.reset()
			crew.clear()
			motion.clear()
			anim.fill(0.)
			shift=0
			boss=0.
			c.since=0
			shatter(E)
			press=-1
			hungry=-1
			flies.clear()
			mystery=0
			impact=0.
			bloom=0.
			tab=1
			sparks(E,80)
			shake=.38
			c.save_game()
			tell("New era   •   Fossil shards gained")
	c.idle+=dt
	if c.idle>.9+2*c.skills[18]: c.heat=maxf(0.,c.heat-dt*.17)
	wob-=dt
	shake-=dt
	wave-=dt
	tip_time-=dt
	if tab!=3 and page<0 and modal=="": mystery-=dt
	cracks-=dt
	if cracks<0 and cracks+dt>=0: spot=E+Vector2(randf_range(-64,64),randf_range(-83,83))
	if cracks< -2.6-2*c.skills[2]: cracks=4.
	if tab!=3 and page<0 and modal=="" and falling<=0 and freeze_time<=0 and boss<=0:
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
		hungry=-1
		if rotate_time<=0: rotate_crew()
		var list=[]
		for i in crew:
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
		c.gain(c.tap()*c.relic[0]+c.land_income())
	for i in 20:
		c.mood[i]-=dt
		
		if not c.active(i): continue
		c.phase[i]+=dt*c.speed(i)/c.DELAY[i]
		while c.phase[i]>=1.:
			c.phase[i]-=1.
			strike(i)
	for a in flies.duplicate():
		if tab==3 or page>=0 or modal!="" or freeze_time>0: continue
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
			var idx=j+row*3+9*chapter
			var a=map_point(idx)
			var b=map_point(idx+3)
			var edge=col if c.skills[idx] else Color("476069")
			a.y=maxf(275,a.y)
			b.y=minf(908,b.y)
			draw_line(a,b,edge,6,true)
			star(a.lerp(b,fmod(clock*.45,.68)+.17),11,edge)
	for k in 4:
		var filled=c.skills.slice(k*9,k*9+9).count(1)
		box(6+180*k,127,168,79,18,GOLD if k==chapter else INK)
		label(6+180*k,160,["Origins","Ancients","Wilds","Eclipse"][k],24,INK if k==chapter else WHITE,168)
		label(6+180*k,190,str(filled)+" / 9",19,INK if k==chapter else MINT,168)
	for i in range(9*chapter,9*chapter+9):
		var p=map_point(i)
		if p.y<284 or p.y>842: continue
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
			dino([0,3,2,1,4,0,3,1,2,10,7,11,13,6,12,9,14,8,11,5,12,10,2,7,3,4,0,8,6,14,2,1,13,5,9,10][i],p,.56,1,0.,i%9>=6,done>0)
		if done:
			draw_circle(p+Vector2(43,37),17,MINT)
			draw_polyline(PackedVector2Array([p+Vector2(35,37),p+Vector2(41,43),p+Vector2(51,31)]),INK,4,true)
		box(p.x-103,p.y+74,206,39,14,Color("0b252c"))
		label(p.x-103,p.y+101,c.SKILLS[i],22,col if not locked else WHITE,206)
	box(703,277,6,595,3,INK)
	box(703,277+scroll_y*1.55,6,250,3,MINT)
	label(20,902,"Drag to explore",18,MINT,680)
	var node=chosen
	var j=node%3
	var done=c.skills[node]>0
	var rank=done and node>=6 and node<9
	var locked=node>=3 and not c.skills[node-3]
	box(18,918,684,342,36,Color("1b4248"))
	label(40,978,c.SKILLS[node],36,WHITE,640)
	label(40,1022,c.PERKS[node],28,colors[j],640)
	var detail=["Build the combo ring faster","Increase every helper’s output","Keep amber cracks open longer","Hold the egg for one second","Extend the Triceratops aura","Triple meteor shower rewards","Double the critical multiplier","Make merged dinos stronger","Hatch a shiny with fewer taps","Every hit wounds a guardian twice","Earn more DNA while away","Recover an extra bone per trek","Double the DNA from swipes","Feeding boosts last longer","Improve artifact rarity rolls","Increase all manual tap yields","Improve your entire crew","Earn twice as many boss shards","Combos cool down later","Shorter gaps between attacks","Applies to new expeditions","Press and hold for a stronger slam","Feed a hungry dinosaur","Earn for four more hours away","Each tap fills two marks","Each honk fills half the meter","Extra shards on every return","Aim at glowing cracks","Extends Parasaurolophus rushes","Double the falling rock rewards","Hatch shiny eggs faster","Longer Triceratops boosts","More DNA from guardian eggs","Triples all tap income","Triples all helper income","Doubles taps and crew output"][node]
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

	var paper=Color("f7edcf")
	var muted=Color("395e58")
	box(0,702,720,640,30,Color("112f35"))
	draw_rect(Rect2(0,793,720,487),paper)
	for i in 4:
		var x=i*180
		if tab==i:
			box(x+4,714,172,80,22,paper)
			draw_rect(Rect2(x+4,759,172,36),paper)
		label(x,758,["Dinos","Upgrades","Hunt","Skills"][i],27,INK if tab==i else WHITE,180)
	if tab==3:
		tree_view()
		return
	if tab==0:
		for j in 4:
			if roster==j: box(10+j*144,843,124,5,2,Color("a75923"))
			label(j*144,826,["Nest","Giants","Ancients","Apex"][j],22,Color("9e471c") if roster==j else muted,144)
	else: label(35,828,"Hold 3 seconds to keep buying",22,INK)
	box(581,798,126,45,17,INK)
	label(581,829,["×1","×10","×100","MAX"][bulk],23,GOLD,126)
	for row in 5:
		var i=row+roster*5 if tab==0 else row
		var y=850+row*84
		if row%2==0: box(9,y,702,83,17,Color("ecdebc"))
		if tab!=2 or i>=2:
			draw_circle(Vector2(68,y+43),37,Color("d4c194"))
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
			if i<3: emblem([1,2,0][i],Vector2(67,y+44),.72,0.)
			elif i==3:
				poly([Vector2(44,y+36),Vector2(55,y+36),Vector2(69,y+25),Vector2(69,y+64),Vector2(55,y+53),Vector2(44,y+53)],INK)
				for r in [12,21]: draw_arc(Vector2(70,y+45),r,-.88,.88,16,INK,4,true)
			else: meteor(Vector2(66,y+58),.41)
			if i<3:
				title=c.GENES[i]+"   Lv "+str(c.gene[i])
				desc=["Tap power +100%","Food • +40% crew power","Critical multiplier +2"][i]
				price=num(c.cost(i))
				ok=c.dna>=c.cost(i)
			elif i==3:
				title="Keepsakes & saves"
				desc="Spend shards or transfer progress"
				ok=true
				price="Open"
			else:
				title="Asteroid   •   +"+num(c.prestige)+"%"
				desc=num(c.lifetime)+" / "+num(c.next_goal())+" DNA"
				box(128,y+74,340,6,3,INK)
				if c.progress()>.025: box(128,y+74,340*c.progress(),6,3,GOLD)
				ok=c.reward()>0
				price="+"+num(c.reward())+" levels" if ok else str(floori(100*c.progress()))+"%"
		else:
			if i==0:
				label(37,y+37,"Shards "+num(c.shards)+"   •   Prestige +"+num(c.prestige)+"%",26,INK)
				label(37,y+69,"Catch a wobble with %d taps to hatch a shiny"%(c.hatch_hits()),22,muted)
				continue
			if i==1:
				for j in 3:
					dino([0,2,3][j],Vector2(55+j*228,y+45),.43,1,0.,false,true)
					label(96+j*228,y+36,c.RARE[j],19,INK)
					label(96+j*228,y+65,["Tap +25%","Crew +20%","Crit +1"][j]+" ×"+str(c.rare[j]),17,muted)
				continue
			var j=i-2
			star(Vector2(66,y+44),27,INK)
			title=c.RELICS[j]
			desc=["One free tap per second","Events every 16s","Distinct glowing markings"][j]
			price="Owned" if c.relic[j] else str(j+1)+" shard"+("s" if j else "")
			ok=c.shards>j and c.relic[j]==0
		label(127,y+36,title,mini(26,int(560./maxi(1,title.length()))),INK)
		label(127,y+67,desc,19 if desc.length()>29 else 21,muted)
		box(502,y+14,192,63,18,Color("844119") if ok else Color("b8a780"))
		box(502,y+9,192,63,18,Color("ffb747") if ok else Color("ded0ad"))
		if hold_id>=0 and hold_item==i and hold_tab==tab: box(502,y+70,maxf(2,192*minf(1,hold_seconds/3.)),5,2,INK)
		label(502,y+53,price,20 if price.length()>11 else 25,INK if ok else muted,192)
func _draw():
	era_tint=c.eras
	if modal=="":
		if hunt!="":
			hunt_draw(c)
			return
		if utility:
			utility_draw()
			return
		if detail_id>=0:
			stats_draw()
			return
	if page>=0 and modal=="":
		camp(c)
		return
	if menu and modal=="":
		calls_view()
		return
	if tab==3 and modal=="":
		tree_view()
		return
	var stage=int(c.total>=2500)+int(c.total>=30000)
	valley(stage)
	landscape()
	weather()
	var offset=Vector2(sin(clock*148)*6,cos(clock*156)*4) if shake>0 else Vector2.ZERO
	var pulse=1.+maxf(wob,0.)*.16*sin(41*wob)+(.045*sin(clock*20) if mystery>0 else 0.)
	var charge=minf(1.,held) if press>=0 else 0.
	if hatch_fx<.27: shell(E+offset,sin(clock*30)*maxf(wob,0.)*.44+(.15*sin(clock*17) if mystery>0 else 0.),pulse*clampf(1.-hatch_fx/.27,.05,1.),c.heat,charge,stage,float(c.wear)/c.hardness(),c.mutation)
	if wave>0: draw_arc(E,160+(1.-wave/.46)*280,0,TAU,90,Color(1,1,.8,wave*2),9,true)
	if cracks<0:
		draw_circle(spot,41,Color("ff800080"))
		draw_circle(spot,29,Color("ed6718"))
		draw_polyline(PackedVector2Array([spot+Vector2(12,-29),spot+Vector2(-11,1),spot+Vector2(10,0),spot+Vector2(-9,27)]),WHITE,8,true)
		star(spot+Vector2(13,-26),13+5*sin(clock*8),GOLD)
	for slot in crew.size():
		var i=crew[slot]
		var p=pos(i)+offset
		var facing=1 if slot%2==0 else -1
		if i in [1,6]: facing*=-1
		if i!=2:
			if slot>=2:
				var edge=Vector2(0 if slot==2 else 720,385)
				var d=1 if slot==2 else -1
				poly([edge,edge+Vector2(196*d,0),edge+Vector2(149*d,25),edge+Vector2(42*d,49),edge+Vector2(0,85)],Color("63433b"))
				limb(edge,edge+Vector2(196*d,0),7,Color("79ad53") if stage==0 else Color("c58453"))
			oval(POS[slot]+Vector2(0,31),55,8,Color("12333755"))
		if c.mood[i]>0: star(p+Vector2(-45,-35),11,GOLD)
		var k=(.9 if slot>=2 else 1.08)*(1.09 if c.alpha[i] else 1.)
		dino(i,p,k*(1.+c.stage(i)*.055),facing,anim[i],c.alpha[i]>0,c.relic[2]>0 or c.legend,windup(i))
		if i==4 and anim[i]>0: draw_arc(p+Vector2(facing*42,-19),44-anim[i]*25,2.4,4.,20,WHITE,4)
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
	if swipe_fx>0: strike_fx()
	box(16,18,578,98,28,Color("102e35"))
	for i in 9:
		var dx=sin(i*.79+clock)*17
		var y=39+i*7
		draw_line(Vector2(68-dx,y),Vector2(68+dx,y),GOLD,3,true)
		draw_circle(Vector2(68-dx,y),4,MINT)
		draw_circle(Vector2(68+dx,y),4,WHITE)
	label(108,64,num(c.dna)+" DNA",30 if num(c.dna).length()>6 else 39)
	label(110,97,"+"+num(c.rate())+" / sec",22,MINT)
	box(385,28,187,45,19,Color("285654"))
	label(385,59,"Field camp",23,GOLD,187)
	label(363,94,"×"+str(c.combo())+" combo",22,GOLD,218)
	box(608,18,96,98,29,INK)
	for j in 3: limb(Vector2(635,50+17*j),Vector2(677,50+17*j),3,WHITE)
	if boss>0:
		box(122,130,476,57,23,INK)
		box(135,142,450*hp/maxhp,33,13,Color("ac4934"))
		label(122,167,"GUARDIAN   "+str(hp)+" HP    "+str(ceili(boss))+"s",22,WHITE,476)
		dino(10+c.wins%5,Vector2(350,378),1.32,1,wob,true)
	elif c.active(4):
		box(234,126,252,46,22,INK)
		label(249,157,"Frenzy",20)
		box(335,142,129,13,6,Color("456260"))
		if c.frenzy: box(335,142,c.frenzy*1.29,13,6,MINT)
	var info="Tap the egg   •   Hold to slam"
	if c.total>5: info="+"+num(c.tap()*c.combo())+" per tap   •   Hold to slam"
	if c.total>=500 and crew.size()==4 and int(clock)%12<3:
		var team=0
		for member in 20:
			if c.active(member): team+=1
		if team>4: info=str(team)+" species earning   •   4 at the nest"
	if ember>0: info="Sun bloom   3×   "+str(ceili(ember))+"s"
	if c.power>0 and c.power<8 and c.total<12: info="Charge your call   •   Tap the egg"
	if c.burst>0: info="Amber boost   "+str(ceili(c.burst))+"s"
	if c.aura>0: info="Stomp   ×2   "+str(ceili(c.aura))+"s"
	if c.rush>0: info="Stampede   ×3   "+str(ceili(c.rush))+"s"
	if c.power==8: info="Swipe to use "+CALLS[c.tool_id]+"!"
	if cracks<0 and c.power<8: info="Hit the glowing crack!"
	if tip_time>0: info=tip
	if mystery>0: info="HATCH!   "+str(hits)+" / "+str(c.hatch_hits())+"   •   "+str(ceili(mystery))+"s"
	if impact>0: info="Break the meteor!   "+str(damage)+"/8    "+str(ceili(impact))+"s"
	if bloom>0: info="Gold bloom   •   8× taps    "+str(ceili(bloom))+"s"
	if flies.size() and flies[0][2]: info="Meteor shower   •   "+str(chain)+"/6"
	if charge>=1: info="Release for "+str(c.slam_power())+"×!"
	if int(clock)%16<3 and tip_time<=0: info=["Jungle","Ancient swamp","Frozen wilds","Volcanic wastes","Meteor storm","Glow forest"][c.eras%6]+"   •   Egg "+str(c.egg+1)
	if boss>0: info="Hit the egg!   Swipe for 8 damage"
	for a in debris:
		draw_set_transform(a[0],a[2])
		poly([Vector2(-13,-6),Vector2(7,-12),Vector2(14,3),Vector2(-6,13)],WHITE)
		draw_line(Vector2(-13,-6),Vector2(7,-12),GOLD,4)
	draw_set_transform(Vector2.ZERO)
	box(26,635,668,62,24,INK)
	emblem(c.tool_id,Vector2(72,666),.65,.58)
	label(112,675,info,21 if info.length()>31 else 24,GOLD if tip_time>0 or charge>=1 or c.power==8 else WHITE,474)
	label(586,675,str(c.power)+"/8",24,MINT,86)
	drawer()
	if intro>0:
		draw_rect(Rect2(0,0,720,1280),Color("0a1a22dc"))
		var z=clampf(2.3-intro,0.,1.)
		for j in 17:
			var v=Vector2.from_angle(j*TAU/17+clock*.1)
			draw_line(Vector2(360,550)+v*141,Vector2(360,550)+v*(260+40*z),Color("ffcd5535"),9)
		dino(10+c.wins%5,Vector2(360,550),2.+z,1,sin(clock*4)*.4,true)
		label(0,250,"NEST GUARDIAN",29,GOLD,720)
		label(0,329,c.NAMES[10+c.wins%5],44,WHITE,720)
		label(0,873,"Break the shell in 18 seconds",32,WHITE,720)
		label(0,946,"Tap to skip",24,MINT,720)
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
