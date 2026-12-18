extends "res://mine.gd"
var bulk=0
var hold_id=-1
var hold_item=-1
var hold_tab=0
var hold_origin=Vector2.ZERO
var hold_seconds=0.
var next_buy=3.
var pending_purchase=false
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
		pending_purchase=true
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
		slab(30,y,660,123,SLATE)
		crystal(Vector2(74,y+60),26,[HONEY,MINT,Color("ae9aff")][j])
		label(117,y+48,c.RELICS[j],30)
		label(117,y+91,["One tap per second","Events every 16s","Gold markings"][j],22,MINT)
		label(470,y+72,"Owned" if c.relic[j] else str(j+1)+" shards",24,GOLD,200)
	label(0,742,"Save transfer",32,WHITE,720)
	for i in 2:
		badge(50,790+i*155,620,120,HONEY if not i else MINT)
		label(50,862+i*155,["Copy save code","Paste save code" if pending=="" else "Confirm replacement"][i],32,INK,620)
	label(0,1135,hint,24,WHITE,720)
	label(0,1203,"Keep the code in Notes for your next install.",22,MINT,720)
const Colony=preload("res://colony.gd")
const E=Vector2(360,380)
const POS=[Vector2(145,550),Vector2(570,550),Vector2(115,354),Vector2(605,354)]
var crew=[]
var rotate_time=0.
var shift=0
var motion={}
var lands_at={}
var opening=-10.
var show_hit=0.

func rotate_crew(force=false):
	var ready=[]
	for q in c.NAMES.size():
		var i=(roster*5+q)%c.NAMES.size()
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
		if t>=.48 and t-dt<.48: lands_at[i]=clock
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
	valley(0)
	draw_rect(Rect2(0,0,720,1280),Color("08181fe3"))
	for j in 9:
		var p=Vector2(45+j*78,118+sin(clock*1.6+j)*25)
		draw_line(Vector2(p.x,0),p,COPPER,3,true)
		crystal(p,15+j%3*6,GOLD if j%2 else JADE)
	slab(21,190,678,1052,Color("263a3f"),30)
	label(48,260,"Nest calls",43,GOLD,624)
	label(47,308,"Choose a boost. Charge it with 8 taps.",24,WHITE,626)
	label(47,345,"Swipe across the egg to release it.",22,MINT,626)
	for j in 3:
		var y=390+j*170
		var active=j==c.tool_id
		var tone=[Color("75dce3"),GOLD,MINT][j]
		slab(44,y,632,148,Color("265d58") if active else OBSIDIAN,19)
		socket(Vector2(130,y+72),59,tone if active else SLATE)
		emblem(j,Vector2(130,y+74),1.2,.3)
		label(208,y+47,CALLS[j],30,tone)
		label(208,y+87,["Echoes your taps and crew","3× tap power for 9s","3× crew speed for 8s"][j],22,WHITE)
		label(208,y+120,["Instant DNA","Warm the egg with sunlight","Slows events around the nest"][j],19,Color("bdd4c8"))
		if active:
			crystal(Vector2(626,y+43),19,tone)
			star(Vector2(618,y+37),5+sin(clock*5)*3,WHITE)
	label(66,994,"Sound & vibration",27,WHITE)
	badge(485,938,158,78,JADE if not c.muted else SLATE)
	label(485,988,"Off" if c.muted else "On",28,WHITE,158)
	label(48,1070,"Lifetime DNA   "+num(c.lifetime)+"     /     v0.7 Alpha",22,BONE,624)
	badge(54,1110,612,94,HONEY)
	label(54,1170,"Back to nest",32,OBSIDIAN,612)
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
	else: tell("Need "+num(c.skill_cost(chosen)-c.dna)+" more DNA")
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
var anim=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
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
const Painter=preload("res://art.gd")
func _ready():
	var atlas=Painter.new()
	atlas.draw.connect(atlas.paint_portraits)
	portrait_cache=cache_surface(TILE*Vector2i(5,4),atlas)
	var enamel=Painter.new()
	enamel.draw.connect(enamel.paint_enamel)
	shell_cache=cache_surface(EGG_SIZE,enamel)
	font.font_names=PackedStringArray(["Arial","Roboto"])
	font.font_weight=800
	c.restore()
	refresh_palette()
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
	if underground and what==NOTIFICATION_WM_GO_BACK_REQUEST:
		underground=false
		c.save_game()
		return
	if pending_purchase and what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST]:
		pending_purchase=false
		c.save_game()
	if what in [NOTIFICATION_WM_GO_BACK_REQUEST,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		hold_id=-1
		scroll_id=-1
		press=-1
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and detail_id>=0:
		close_study()
		return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and modal=="Era ledger":
		modal=""
		guide_age=-1
		return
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
		# Android can discard offscreen render targets while the game is paused.
		portrait_key=Vector2i(-1,-1)
		enamel_key=Vector3i(-1,-1,-1)
		c.away(Time.get_unix_time_from_system()-sleep_time)
		sleep_time=0.
		if c.earned>0:
			reading=false
			guide_age=-1
			detail_id=-1
			modal="Welcome back!"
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
	if texts.size()>=12: texts.pop_front()
	texts.append([p,s,col,.88])
# Bound visual work under bursts of taps. Every hit still earns its full reward.
const MAX_SPARKS=72
func sparks(p,n):
	var count=mini(n,MAX_SPARKS)
	var excess=particles.size()+count-MAX_SPARKS
	if excess>0:
		for j in excess: particles.pop_back()
	for j in count:
		particles.append([p,Vector2.from_angle(randf()*TAU)*randf_range(70,360),randf_range(.27,.65)])
func windup(i):
	return sin(PI*clampf(motion.get(i,.19)/.19,0.,1.))
func pos(i):
	var slot=maxi(0,crew.find(i))
	var r=POS[slot]+Vector2(9*sin(clock*1.8+i),0)
	var dir=1 if slot%2==0 else -1
	if c.Atlas.flies(c.eras,i):
		r+=Vector2(16*sin(clock*1.7),-35+16*cos(clock*2))
		for a in flies:
			if a[2]==0 and c.collector()==i: return r.lerp(a[0],clampf(a[1]/3.,0,1))
	var a=anim[i]
	var jump=sin(a*PI)
	var target=contact(i)+Vector2(-dir*55,26)
	var wind=windup(i)
	match c.Atlas.form(c.eras,i)[1]:
		"armor": return r.lerp(target,a)+Vector2(-dir*wind*21,19*jump)
		"plates": return r.lerp(target,a)+Vector2(dir*jump*22,-jump*17)
		"bird": return r.lerp(target,a)+Vector2(dir*jump*13,-jump*74)
		"runner": return r.lerp(target,a)+Vector2(dir*jump*18,-jump*20)
		"duck": return r.lerp(target,a)+Vector2(-dir*wind*30,-jump*28)
		"giant": return r.lerp(target,a)+Vector2(0,-jump*8)
		"grazer": return r.lerp(target,a)+Vector2(0,-jump*26)
	if c.Atlas.form(c.eras,i)[1]=="frill": return r.lerp(target,a)+Vector2(-dir*wind*27,wind*12-7*a)
	if c.Atlas.swings(c.eras,i): return r.lerp(target,a)+Vector2(-dir*wind*18,jump*13)
	if c.Atlas.flies(c.eras,i): return r.lerp(target,a)+Vector2(-dir*wind*19,-jump*54)
	return r.lerp(target,a)+Vector2(-dir*wind*14,-jump*(42 if c.Atlas.form(c.eras,i)[1] in ["runner","raptor"] else 15))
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
		for i in c.NAMES.size():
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
	if underground:
		mine_touch(c,p,id)
		return
	if hold_id>=0: hold_id=-1
	if id==scroll_id: scroll_id=-1
	if falling>0: return
	if modal!="":
		if modal=="Era ledger":
			guide_input(p)
			feedback()
			return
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
		if p.y>=1100 and p.y<1220 and (p.x<150 or p.x>=570):
			detail_id=(detail_id+(19 if p.x<150 else 1))%20
		else: close_study()
		feedback()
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
		if (p.y<704 or p.y>=793) and not (p.y<120 and p.x>=377): return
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
		page=5 if c.dig_end and now()>=c.dig_end else 0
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
			opening=clock
			if p.x>=282 and p.x<437:
				press=-1
				enter_mine(c)
				feedback()
				print("NEST_MINE")
				return
			tab=0 if p.x<130 else (1 if p.x<282 else (2 if p.x<562 else 3))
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
			if p.x>=462:
				modal="Era ledger"
				print("ERA_LEDGER")
				return
			roster=clampi(int(p.x/115.4),0,3)
			feedback()
			rotate_crew(true)
			print("NEST_ROSTER_",roster)
			return
		var i=int((p.y-850)/84)
		if i>=5: return
		if tab==0:
			i+=roster*5
			if p.x<340: detail_id=i
			elif p.x<490:
				if c.count[i]>=10: transact(c.merge(i))
				else: detail_id=i
			else: purchase(i,id,p)
		elif tab==1:
			if i<3: purchase(i,id,p)
			elif i==3:
				utility=true
				hint=""
			else:
				if c.reward()>0: modal="The Asteroid"
				else: modal="Era ledger"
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
var tap_logged=false
var slam_logged=false
func _input(e):
	if underground:
		if e is InputEventScreenDrag and e.index==mine_id:
			offset_mine=clampf(drag_mine-to_local(e.position).y,0.,c.strata()*436.)
			descent=0.
		if e is InputEventScreenTouch:
			if e.pressed: mine_touch(c,to_local(e.position),e.index)
			elif e.index==mine_id: mine_id=-1
		return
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
			if held>=1 and not slam_logged:
				slam_logged=true
				print("NEST_SLAM")
			elif held<1 and not tap_logged:
				tap_logged=true
				print("NEST_TAP")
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
func refresh_palette():
	refresh_art(int(c.total>=2500)+int(c.total>=30000),c.mutation,c.eras,c.relic[2]>0,guide_age if looking_ahead() else -1)

func _process(dt):
	if c.stamp_mine:
		var old_layer=c.strata()
		c.advance_mine(now())
		if underground and old_layer!=c.strata() and offset_mine>=old_layer*436.-1:
			offset_mine=c.strata()*436.
			descent=1.1
	if underground:
		clock+=dt
		descent=maxf(0.,descent-dt)
		c.gain(c.rate(false)*dt)
		if floori(clock/15.)!=floori((clock-dt)/15.): c.save_game()
		queue_redraw()
		return
	refresh_palette()
	clock+=dt
	audio.score(int(c.total>=2500)+int(c.total>=30000),c.music and not c.muted,dt)
	simulate(dt)
	repeat_buy(dt)
	if pending_purchase and hold_id<0:
		pending_purchase=false
		c.save_game()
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
			roster=0
			quotes.clear()
			bulk=0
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
			tell(c.AGES[c.eras%5]+"   •   "+c.ERA_PERKS[c.eras%5])
	c.idle+=dt
	if c.idle>.9+2*c.skills[18]: c.heat=maxf(0.,c.heat-dt*.17)
	wob=maxf(0.,wob-dt)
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
	for i in c.NAMES.size():
		c.mood[i]-=dt
		
		if not c.active(i): continue
		c.phase[i]+=dt*c.speed(i)/c.interval(i)
		while c.phase[i]>=1.:
			c.phase[i]-=1.
			strike(i)
	for j in range(flies.size()-1,-1,-1):
		var a=flies[j]
		if tab==3 or page>=0 or modal!="" or freeze_time>0: continue
		a[1]+=dt
		if a[1]<0: continue
		if a[2]==0:
			a[0]=Vector2(65+56*a[1],240+72*sin(a[1]*2))
			if a[1]>=3. and c.collector()>=0: collect(a)
		else: a[0]+=Vector2(0,134)*dt
		if a[0].x>760 or a[0].y>677: flies.erase(a)
	for j in range(particles.size()-1,-1,-1):
		var a=particles[j]
		a[0]+=a[1]*dt
		a[1].y+=650*dt
		a[2]-=dt
		if a[2]<=0:
			particles[j]=particles.back()
			particles.pop_back()
	for j in range(texts.size()-1,-1,-1):
		var a=texts[j]
		a[0].y-=dt*109
		a[3]-=dt
		if a[3]<=0: texts.remove_at(j)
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
			var animal=[0,3,2,1,4,0,3,1,2,10,7,11,13,6,12,9,14,8,11,5,12,10,2,7,3,4,0,8,6,14,2,1,13,5,9,10][i]
			thumbnail(animal,p+Vector2(5,6),.48*c.Atlas.zoom(c.eras,animal),i%9>=6)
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
	var action="Learn for "+num(c.skill_cost(node))+" DNA"
	if locked: action="Locked"
	if done: action="Learned"
	if rank: action="Rank up   •   "+num(c.rank_cost(j))+" shards"
	box(53,1134,614,94,29,colors[j] if not locked else Color("779497"))
	label(53,1192,action,29,INK,614)
func drawer():
	draw_rect(Rect2(0,702,720,578),FOREST)
	paper_area(Rect2(0,704,720,576))
	draw_line(Vector2(0,703),Vector2(720,703),BRASS,3)
	var edges=[0,130,282,437,562,720]
	for j in 5:
		var x=edges[j]
		var w=edges[j+1]-x
		var active=tab==[0,1,4,2,3][j]
		var y=711+(0 if active else 4)+6*(1.-smoothstep(0.,.18,clock-opening))
		box(x+3,y,w-6,68,9,Color("422823"))
		box(x+4,y,w-8,63,8,PAPER if active else Color("89502f"))
		for k in 3: draw_line(Vector2(x+9,y+8+k*19),Vector2(x+w-9,y+6+k*19),Color("47241729"),2)
		for d in [13,w-13]: draw_circle(Vector2(x+d,y+12),3,BRASS)
		crest_icon(j,Vector2(x+w*.5,y+17),RUST if active else GOLD)
		engraved(x+6,y+54,["Dinos","Upgrades","Excavation","Hunt","Skills"][j],22,TYPE if active else WHITE,w-12)
	if tab==0:
		for j in 5:
			var x=10+j*114
			if roster==j: draw_line(Vector2(x+9,836),Vector2(x+100,836),BRASS,4)
			if j==4:
				box(x,789,108,49,9,RUST)
				if c.ready_to_ascend(): star(Vector2(x+102,790),10,GOLD)
			label(x,821,["Nest","Giants","Ancients","Apex","Guide"][j],20,BRASS if roster==j else WHITE,108)
	else:
		label(28,824,"Hold for 3s to keep upgrading",21,BONE)
	box(581,789,120,49,9,BRASS)
	label(589,821,["×1","×10","×100","MAX"][bulk],22,TYPE,104)
	for row in 5:
		var i=row+roster*5 if tab==0 else row
		var y=850+row*84+16*(1.-smoothstep(.025*row,.18+.025*row,clock-opening))
		if tab==0:
			shop_row(i,y)
			continue
		var title=""
		var desc=""
		var price=""
		var ok=false
		var accent=[Color("f7a453"),MINT,Color("ffcf57"),Color("94cbf0"),Color("ff8365")][row]
		slab(10,y,700,77,Color("2d4243") if row%2==0 else Color("27383e"),12)
		draw_line(Vector2(116,y+10),Vector2(116,y+68),Color("162727"),3)
		socket(Vector2(65,y+38),34,accent)
		emblem(i+3,Vector2(65,y+38),.76,0.)
		if i<3:
			title=c.GENES[i]+"    Lv "+str(c.gene[i])
			desc=["Tap power ×2" if c.gene[0]<4 else "Tap power +32%","Crew power +40%" if c.gene[1]<3 else "Crew power +5%","Critical multiplier +2"][i]
			price=num(c.cost(i))+" DNA"
			ok=c.dna>=c.cost(i)
		elif i==3:
			title="Keepsakes & saves"
			desc=num(c.shards)+" shards   •   Transfer save"
			ok=true
			price="Open"
		else:
			title=c.AGES[c.eras%5]+"  ›  "+c.AGES[(c.eras+1)%5]
			desc=str(c.collected())+"/20   •   "+num(c.total)+" / "+num(c.next_goal())+" DNA"
			box(131,y+68,328,4,2,OBSIDIAN)
			if c.progress()>.025: box(131,y+68,328*c.progress(),4,2,LAVA)
			ok=c.reward()>0
			price="+"+num(c.reward())+" levels" if ok else str(floori(100*c.progress()))+"%"
		label(127,y+32,title,25,WHITE,354)
		label(127,y+60,desc,19,accent,354)
		var held_now=hold_id>=0 and hold_item==i and hold_tab==tab
		badge(495,y+9+(3 if held_now else 0),201,55,HONEY if ok else Color("465657"))
		label(510,y+46+(3 if held_now else 0),price,23,OBSIDIAN if ok else Color("d8e1d6"),171)
		if held_now: box(502,y+69,maxf(2,186*minf(1,hold_seconds/3.)),5,2,MINT)
func _draw():
	if underground:
		mine_draw(c)
		return
	era_tint=guide_age if looking_ahead() else c.eras
	if modal=="Era ledger":
		era_page()
		return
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
	wild(season)
	weather()
	glow_bugs(season)
	weave(E+Vector2(0,148),false)
	var offset=Vector2(sin(clock*148)*6,cos(clock*156)*4) if shake>0 else Vector2.ZERO
	var pulse=1.+maxf(wob,0.)*.16*sin(41*wob)+(.045*sin(clock*20) if mystery>0 else 0.)
	var charge=minf(1.,held) if press>=0 else 0.
	if hatch_fx<.27: shell(E+offset,sin(clock*30)*maxf(wob,0.)*.44+(.15*sin(clock*17) if mystery>0 else 0.),pulse*clampf(1.-hatch_fx/.27,.05,1.),c.heat,charge,stage,float(c.wear)/c.hardness(),c.mutation)
	weave(E+Vector2(0,148),true)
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
		if c.Atlas.swings(c.eras,i): facing*=-1
		var k=(.9 if slot>=2 else 1.08)*(1.09 if c.alpha[i] else 1.)*(1.+c.stage(i)*.055)
		var anatomy=c.Atlas.form(c.eras,i)
		k=minf(k,(POS[slot].x if slot%2==0 else 720-POS[slot].x)/((anatomy[8]+14)*c.Atlas.scale_for(c.eras,i)))
		if not c.Atlas.flies(c.eras,i):
			var height=(anatomy[9]*.6+30)*k*c.Atlas.scale_for(c.eras,i)
			p.y+=(31-height)*(1.-anim[i])
			if slot>=2:
				var edge=Vector2(0 if slot==2 else 720,385)
				var d=1 if slot==2 else -1
				poly([edge,edge+Vector2(196*d,0),edge+Vector2(149*d,25),edge+Vector2(42*d,49),edge+Vector2(0,85)],Color("63433b"))
				limb(edge,edge+Vector2(196*d,0),7,Color("79ad53") if stage==0 else Color("c58453"))
			oval(POS[slot]+Vector2(0,31),55,8,Color("12333755"))
		var since_land=clock-lands_at.get(i,-10.)
		if since_land<1. and not c.Atlas.flies(c.eras,i):
			var ground=POS[slot]+Vector2(0,31)
			p.y+=7*sin(since_land*22)*exp(-since_land*10)
			for d in [-1,1]:
				for toe in 3: oval(ground+Vector2(d*20+toe*5,abs(toe-1)*3),2,4,Color(.19,.09,.04,.65*(1.-since_land)))
				if since_land<.4:
					for j in 4: draw_circle(ground+Vector2(d*(16+since_land*(60+j*44)),-sin(since_land*7)*(8+j*4)),5+j,Color(1,.82,.59,.65-since_land*1.5))
		if c.mood[i]>0: star(p+Vector2(-45,-35),11,GOLD)
		dino(i,p,k,facing,anim[i],c.alpha[i]>0,c.relic[2]>0 or c.legend,windup(i))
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
	draw_rect(Rect2(0,0,720,122),FOREST)
	draw_rect(Rect2(10,9,700,104),PAPER)
	paper_area(Rect2(10,9,700,104))
	draw_rect(Rect2(17,16,686,90),RULE,false,1)
	draw_line(Vector2(369,24),Vector2(369,97),RULE,2)
	draw_line(Vector2(587,24),Vector2(587,97),RULE,2)
	socket(Vector2(62,61),32,FOREST)
	for i in 8:
		var dx=sin(i*.79+clock)*14
		var y=40+i*6
		draw_line(Vector2(62-dx,y),Vector2(62+dx,y),BRASS,2,true)
		draw_circle(Vector2(62-dx,y),3,MINT)
		draw_circle(Vector2(62+dx,y),3,WHITE)
	engraved(98,57,num(c.dna)+" DNA",34,TYPE,261)
	label(98,89,"+"+num(c.rate())+" / sec",21,FOREST,261)
	engraved(378,56,"Fossil ready!" if c.dig_end and now()>=c.dig_end else "Field camp",26,RUST,199)
	label(378,87,"×"+str(c.combo())+" combo",20,FOREST,199)
	for j in 3: limb(Vector2(625,43+17*j),Vector2(665,43+17*j),3,TYPE)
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
		for member in c.NAMES.size():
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
	if int(clock)%16<3 and tip_time<=0: info=c.AGES[c.eras%5]+"   •   "+c.ERA_PERKS[c.eras%5]
	if boss>0: info="Hit the egg!   Swipe for 8 damage"
	for a in debris:
		draw_set_transform(a[0],a[2])
		poly([Vector2(-13,-6),Vector2(7,-12),Vector2(14,3),Vector2(-6,13)],Color(SHELL_TONES[c.eras%5]).lightened(.5))
		draw_line(Vector2(-13,-6),Vector2(7,-12),GOLD,4)
	draw_set_transform(Vector2.ZERO)
	slab(26,635,668,58,PAPER)
	paper_area(Rect2(37,639,646,49))
	socket(Vector2(72,665),29,GOLD if c.power==8 else COPPER)
	emblem(c.tool_id,Vector2(72,666),.65,.58)
	label(112,675,info,21 if info.length()>31 else 24,RUST if tip_time>0 or charge>=1 or c.power==8 else TYPE,474)
	label(586,675,str(c.power)+"/8",24,FOREST,86)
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
		label(38,547,"Ascend to "+c.AGES[(c.eras+1)%5] if modal=="The Asteroid" else modal,37,GOLD,644)
		if modal=="The Asteroid":
			label(38,588,"Reset crew, DNA & genes for "+num(c.reward())+" shards",21,WHITE,644)
			label(38,618,"New cycle   •   +10% base production   •   Same goals" if c.eras%5==4 else c.ERA_PERKS[(c.eras+1)%5]+"   •   Dig progress stays",20,BONE,644)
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

var quotes={}
func shop_row(i,y):
	var key=Vector3i(i,c.owned(i),bulk)
	var quote=quotes.get(key,[0,0.])
	var qty=quote[0]
	var cost=quote[1]
	if cost>c.dna:
		qty=0
		cost=0.
	var cap=[1,10,100,10000][bulk]
	while qty<cap:
		var step_price=c.price(i,qty)
		if cost+step_price>c.dna: break
		qty+=1
		cost+=step_price
	if qty!=quote[0]:
		if quotes.size()>80: quotes.clear()
		quotes[key]=[qty,cost]
	var amount=maxi(1,qty)
	var delta=(c.strength(i,amount)-c.strength(i))*c.speed(i)/c.interval(i)
	var held_row=hold_id>=0 and hold_item==i and hold_tab==0
	var merge_ready=c.count[i]>=10
	box(11,y,698,79,8,PAPER if i%2==0 else Color("ead3a3"))
	paper_area(Rect2(14,y+3,691,72))
	var scale_factor=.68*c.Atlas.zoom(c.eras,i)
	var form=c.Atlas.form(c.eras,i)
	var body_scale=c.Atlas.scale_for(c.eras,i)
	var top_space=maxf(form[5]+form[6]+10,form[3]+(47 if form[10] in ["sail","fin","eclipse"] else 18))
	if form[0]!="F": scale_factor=minf(scale_factor,68./((top_space+form[9]+26)*body_scale))
	scale_factor=minf(scale_factor,130./((form[8]+form[4]+form[7]+20)*body_scale))
	oval(Vector2(73,y+65),37,4,Color("82462438"))
	thumbnail(i,plate_origin(i,73,y+64,scale_factor),scale_factor,c.alpha[i]>0)
	engraved(131,y+32,c.NAMES[i],23,TYPE,205)
	label(126,y+60,c.Atlas.ROLES[c.Atlas.form(c.eras,i)[0]]+"  +"+num(delta)+"/s",17,FOREST,215)
	draw_line(Vector2(344,y+15),Vector2(344,y+65),RULE,1)
	if merge_ready:
		badge(342,y+10,139,57,JADE)
		label(346,y+46,"Merge 10",21,WHITE,131)
	else:
		label(338,y+31,"×"+str(c.count[i])+("   α"+str(c.alpha[i]) if c.alpha[i] else ""),20,INK,146)
		label(338,y+56,str(25-c.owned(i)%25)+(" to ×2" if c.owned(i)<25 else " to +25%"),16,INK,146)
	var top=y+5+(3 if held_row else 0)+1.5*sin(clock*3+i) if qty else y+5
	box(491,top,209,67,9,RUST if qty else Color("4a493d"))
	label(497,top+26,"Buy ×"+str(qty) if qty else "Need "+num(ceilf(c.price(i)-c.dna)),18,WHITE if qty else BONE,197)
	label(497,top+52,num(cost if qty else c.price(i))+" DNA",21,WHITE,197)
	if held_row: box(501,y+70,maxf(2,186*minf(1,hold_seconds/3.)),5,2,JADE)

const PAPER=Color("f4e3ba")
const TYPE=Color("392c24")
const RUST=Color("a74325")
const FOREST=Color("173f39")
const BRASS=Color("dfb667")
const RULE=Color("b89a65")
const SEALS=["ad4b2e","356347","965327","395f76","64426b"]
var book_font=SystemFont.new()
var fibers:ImageTexture
var reading=false
var guide_age=-1
var sample=preload("res://colony.gd").new()
func looking_ahead():
	return guide_age>=0 and guide_age!=c.eras%5
func subject():
	if not looking_ahead(): return c
	sample.eras=guide_age
	return sample
func close_study():
	detail_id=-1
	if reading:
		modal="Era ledger"
	reading=false
func guide_input(p):
	if p.y<140:
		guide_age=-1
		modal=""
	elif p.y<218:
		guide_age=clampi(int((p.x-20)/136),0,4)
	elif p.y>=259 and p.y<984 and p.x>=23 and p.x<703:
		detail_id=int((p.y-259)/145)*4+int((p.x-23)/170)
		reading=true
		modal=""
		print("GUIDE_STUDY_",detail_id)
	elif p.y>=1120 and p.y<1230:
		if looking_ahead():
			guide_age=-1
			return
		guide_age=-1
		modal=""
		if c.ready_to_ascend(): modal="The Asteroid"
		else:
			tab=0
			for j in 20:
				if not c.active(j):
					roster=floori(j/5.)
					break

func stock():
	if fibers==null:
		book_font.font_names=PackedStringArray(["Georgia","Noto Serif","Times New Roman","serif"])
		book_font.font_weight=700
		var stock_image=Image.create(128,128,false,Image.FORMAT_RGBA8)
		var noise=RandomNumberGenerator.new()
		noise.seed=7193
		for row in 128:
			for col in 128:
				stock_image.set_pixel(col,row,Color(.32,.14,.04,noise.randf()*.065))
		for j in 290:
			var q=Vector2i(noise.randi_range(0,125),noise.randi_range(0,127))
			for off in 3: stock_image.set_pixelv(q+Vector2i(off,0),Color(.29,.12,.02,noise.randf()*.125))
		fibers=ImageTexture.create_from_image(stock_image)
	return fibers
func paper_area(rect):
	draw_texture_rect(stock(),rect,true)
func engraved(x,y,caption,n,tone,width):
	var face=font
	font=book_font
	label(x,y,caption,n,tone,width)
	font=face
func folio_top(title,folio):
	draw_rect(Rect2(0,0,720,1280),PAPER)
	draw_rect(Rect2(0,0,720,141),FOREST)
	draw_line(Vector2(0,8),Vector2(720,8),BRASS,2)
	draw_line(Vector2(0,134),Vector2(720,134),BRASS,2)
	paper_area(Rect2(0,0,720,1280))
	draw_polyline(PackedVector2Array([Vector2(52,54),Vector2(33,73),Vector2(52,92)]),PAPER,5,true)
	label(62,80,"Back",21,PAPER,62)
	label(145,47,"A M B E R    /    F I E L D   G U I D E",15,BRASS,430)
	engraved(129,109,title,54,WHITE,462)
	draw_circle(Vector2(650,73),36,BRASS,false,2,true)
	draw_circle(Vector2(650,73),30,BRASS,false,1,true)
	engraved(614,83,folio,29,BRASS,72)
func seal(pt,role,tone):
	if role=="H":
		poly([pt+Vector2(-6,4),pt+Vector2(-4,-4),pt+Vector2(8,-9),pt+Vector2(6,1),pt+Vector2(1,5)],tone)
		draw_line(pt+Vector2(-7,8),pt+Vector2(4,-4),tone,2,true)
	elif role=="F":
		for j in 3: spear(pt+Vector2(3,j*4-2),pt+Vector2(-9+j*2,-8+j*4),2.6,tone)
	elif role=="C":
		for j in 3: spear(pt+Vector2(-3+j*5,-6),pt+Vector2(-8+j*5,8),1.9,tone)
	else:
		draw_circle(pt,5,tone,false,2,true)
		draw_line(pt+Vector2(-6,6),pt+Vector2(6,-6),tone,2,true)
func field_button(x,y,w,h,caption,tone):
	box(x,y+5,w,h,13,Color("42291e"))
	box(x,y,w,h,13,tone)
	draw_rect(Rect2(x+7,y+7,w-14,h-14),Color("ffecb67d"),false,1)
	label(x+13,y+h*.5+9,caption,27,WHITE,w-26)
func plate_origin(i,x,y,s):
	var book=subject()
	var anatomy=book.Atlas.form(book.eras,i)
	var factor=book.Atlas.scale_for(book.eras,i)*s
	var drop=(anatomy[9]*.6+30)*factor
	if anatomy[0]=="F": drop=24
	var shift=(anatomy[8]*.92-77)*.42*factor
	if anatomy[0]=="F": shift=0.
	return Vector2(x+shift,y-drop)
func era_page():
	var book=subject()
	var age=book.eras%5
	var ink=Color(SEALS[age])
	folio_top(book.AGES[age],["I","II","III","IV","V"][age])
	for j in 5:
		var x=20+j*136
		if j==age:
			box(x+2,155,132,48,8,ink)
		else:
			draw_line(Vector2(x+8,200),Vector2(x+128,200),RULE,2)
		label(x+4,186,book.AGES[j],19,WHITE if j==age else TYPE,128)
	label(25,240,"PREVIEW    /    20 SPECIES" if looking_ahead() else "CYCLE "+str(c.cycle()+1)+"     /     "+str(book.collected())+" OF 20",18,TYPE)
	label(335,240,book.ERA_PERKS[age],20,ink,355)
	for j in 20:
		var x=23+j%4*170
		var y=259+floori(j/4.)*145
		var owned=book.active(j) or looking_ahead()
		var form=book.Atlas.form(book.eras,j)
		var origin=Vector2(x+84,y+98)
		var size=.69 if form[1] not in ["giant","wing","bird"] else .56
		if form[1]=="runner": size=.78
		if form[10]=="hammer": size=.55
		if form[1] in ["hunter","grazer","frill"]: size=minf(size,.69/book.Atlas.scale_for(book.eras,j))
		var reach=form[8]+form[4]+form[7]+maxi(0,book.Atlas.STUDIES[age*20+j][2])+form[6]*.7
		size=minf(size,139./(reach*book.Atlas.scale_for(age,j)))
		if form[1]=="giant": size=minf(size,89./((form[5]+form[9]+38)*book.Atlas.scale_for(age,j)))
		box(x,y+3,163,138,9,Color("b695604f"))
		box(x,y,163,138,9,Color("fff3cf") if owned else Color("efdcaf"))
		label(x+8,y+22,"%02d"%(age*20+j+1),14,ink,26)
		seal(Vector2(x+18,y+42),form[0],ink)
		oval(origin,46*book.Atlas.scale_for(book.eras,j),5,Color("72462335"))
		thumbnail(j,plate_origin(j,origin.x,origin.y,size),size,book.alpha[j]>0)
		draw_line(Vector2(x+13,y+107),Vector2(x+150,y+107),Color("c3a97a"),1)
		engraved(x+4,y+130,book.NAMES[j],19,TYPE,155)
		if not owned:
			draw_rect(Rect2(x+2,y+26,158,78),Color("eeddb434"))
			draw_circle(Vector2(x+42,y+17),4,RULE,false,1.5)
	paper_area(Rect2(22,259,676,725))
	for j in 4:
		var x=43+j*161
		var tag=["H","C","F","O"][j]
		seal(Vector2(x,1011),tag,ink)
		label(x+15,1018,book.Atlas.ROLES[tag],17,TYPE,129)
	draw_rect(Rect2(0,1040,720,240),FOREST)
	draw_line(Vector2(0,1040),Vector2(720,1040),BRASS,3)
	label(27,1080,num(book.total)+" / "+num(book.next_goal())+" DNA",24,WHITE,398)
	label(438,1080,"Prestige  +"+num(c.prestige)+"%",21,BRASS,250)
	box(34,1099,652,9,4,Color("0c2d27"))
	box(34,1099,maxf(2,652*minf(1.,book.total/book.next_goal())),9,4,BRASS)
	var action="Ascend locked  •  Find missing dino" if book.collected()<20 else "Ascend locked  •  Earn more DNA"
	if looking_ahead(): action="Return to "+c.AGES[c.eras%5]
	elif book.ready_to_ascend(): action="Ascend   •   +"+num(book.reward())+" shards"
	field_button(35,1130,650,82,action,RUST)
	label(22,1258,"Tap a specimen to inspect   •   Cycle bonus +"+str(c.cycle()*10)+"%",19,PAPER,676)

func stats_draw():
	var book=subject()
	var i=detail_id
	var id=book.Atlas.model(book.eras,i)
	var form=book.Atlas.form(book.eras,i)
	var age=book.eras%5
	var ink=Color(SEALS[age])
	folio_top(book.NAMES[i],"%02d"%(id+1))
	label(30,200,book.AGES[age].to_upper()+"     /     "+book.Atlas.ROLES[form[0]].to_upper(),24,ink,660)
	for j in 8:
		var y=249+56*j
		draw_line(Vector2(62,y),Vector2(658,y),Color("c6aa7766"),1)
		draw_line(Vector2(52,y),Vector2(70,y),RULE,2)
	var z=clampf(2.56/book.Atlas.scale_for(age,i),2.2,3.05)
	if form[0]=="F": z*=.84
	if form[1]=="giant": z*=.92
	z=minf(z,595./((form[8]+form[4]+form[7]+35)*book.Atlas.scale_for(age,i)))
	var at=plate_origin(i,360,635,z)
	if form[0]=="F": at.y=488+sin(clock*3)*11
	oval(Vector2(360,637),198,14,Color("72462333"))
	var beat=fposmod(clock,3.)
	dino(i,at,z,1,smoothstep(.35,.61,beat)*(1.-smoothstep(.61,.95,beat)),book.alpha[i]>0,book.relic[2]>0,sin(PI*clampf(beat/.36,0.,1.)))
	engraved(34,740,book.attack_description(i),39,ink,652)
	label(40,794,["Juvenile","Adult","Elder","Ancient"][book.stage(i)]+"   /   "+str(book.owned(i))+" owned",24,TYPE,640)
	draw_line(Vector2(50,832),Vector2(670,832),RULE,2)
	for j in 2:
		var x=46+314*j
		label(x,887,["DNA PER HIT" if book.active(i) else "FIRST HIT DNA","INTERVAL"][j],18,ink,314)
		engraved(x,945,[num(book.strength(i,0 if book.active(i) else 1)),"%.2f s"%[book.interval(i)/book.speed(i)]][j],38,TYPE,314)
	draw_line(Vector2(50,985),Vector2(670,985),RULE,2)
	label(30,1044,"Evolves at 10, 25 and 50 copies",24,TYPE,660)
	field_button(32,1112,112,92,"‹",FOREST)
	field_button(156,1112,408,92,"Field guide" if reading else "Back to nest",ink)
	field_button(576,1112,112,92,"›",FOREST)
	label(24,1255,"Study "+str(i+1)+" of 20   •   "+book.AGES[age],19,TYPE,672)
