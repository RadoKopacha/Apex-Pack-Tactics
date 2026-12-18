extends "res://hunting.gd"
var underground=false
var offset_mine=0.
var drag_mine=0.
var mine_id=-1
var descent=0.
var mine_note=""
var note_until=0.
const BEDS=["Ancient Roots","Fossil Caverns","Amber Mines","Crystal Depths","Forgotten World","The Abyss"]
const TREASURE=["Root shrine","Giant skeleton","Amber egg","Prism hatchling","Lost village","Abyss guardian"]
func enter_mine(c):
	underground=true
	mine_id=-1
	descent=1.65
	offset_mine=c.strata()*436.
	if not c.stamp_mine:
		c.stamp_mine=now()
		c.save_game()
		mine_note="First mine opened  •  Digging continues offline"
	else: mine_note="Drag the rock face to visit earlier layers"
	note_until=clock+5.
func mine_touch(c,p,id):
	if p.y<106:
		if p.x<170:
			underground=false
			c.save_game()
		else: offset_mine=c.strata()*436.
	elif p.y<730:
		mine_id=id
		drag_mine=offset_mine+p.y
	elif p.y>=880 and p.y<1260:
		var j=floori((p.y-880)/95.)
		if c.train_mine(j,now()):
			c.save_game()
			mine_note=["Faster digging","More stone and fossils","More amber DNA","Tribe speed increased"][j]
			call("feedback",1)
		else: mine_note="Fully trained" if c.miners[j]>=50 else "Need "+str(c.stone_cost(j)-c.stone)+" more stone"
		note_until=clock+2.
func timber(a,b):
	draw_line(a,b,Color("321f21"),23)
	draw_line(a,b,Color("935131"),16)
	draw_line(a-Vector2(3,3),b-Vector2(3,3),Color("d89250"),4)
	for z in [a,b]: draw_circle(z,4,Color("502c24"))
func porter(x,y,t,k):
	var f=1 if cos(t)>0 else -1
	draw_set_transform(Vector2(x,y),0,Vector2(f,1))
	var coat=[Color("bf6039"),Color("368c82"),Color("805681"),Color("d79735")][k]
	var skin=Color("df915f") if k%2 else Color("ad5938")
	var step=sin(clock*9)*10 if k==1 else 0.
	var h=Vector2(0,-54-absf(step)*.45+sin(clock*3+k)*2)
	for d in [-1,1]:
		limb(Vector2(0,-22),Vector2(d*(10+step),-4),5,skin)
	limb(Vector2(0,-24),h,13,coat)
	draw_circle(h+Vector2(2,-13),15,skin)
	oval(h+Vector2(-1,-23),18,10,Color("321f20"))
	draw_circle(h+Vector2(10,-14),2,INK)
	limb(h+Vector2(-15,-21),h+Vector2(16,-21),3,GOLD)
	limb(h+Vector2(-12,23),h+Vector2(12,21),3,Color("50332b"))
	for n in 4: draw_circle(h+Vector2(-7+n*5,10+sin(n)*3),2,WHITE)
	oval(h+Vector2(-9,-32),8,7,Color("34221d"))
	draw_circle(h+Vector2(-7,-12),3,GOLD)
	if k==1:
		limb(h,h+Vector2(-16,14),4,skin)
		for i in 3: draw_circle(h+Vector2(-37+i*10,-6),8,WHITE)
		for i in 5: limb(h+Vector2(-45+i,i*5),h+Vector2(-8-i,i*5),3,Color("e9ab59") if i%2 else Color("a7562c"))
	else:
		var tip=h+Vector2(27,-20+sin(clock*4)*7)
		limb(tip,tip+Vector2(0,59),3,Color("d09f6c"))
		draw_circle(tip,7,MINT if k==2 else GOLD)
		limb(h,tip+Vector2(0,21),5,skin)
		if k==3:
			for i in 3: oval(h+Vector2(-12+i*9,-37),4,11,[MINT,GOLD,WHITE][i])
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
func bed(c,j,y):
	var wall=Color(["74402d","58404a","854329","38436a","25534e","372950"][j])
	var gem=Color(["95b957","f5d397","ffa632","64ddfa","6dec99","dd87ff"][j])
	draw_rect(Rect2(0,y,720,437),wall)
	for i in 49:
		var a=Vector2((i*179+j*37)%746,y+((i*81)%421))
		oval(a,24+i%5*7,10+i%4*5,wall.darkened(.1+.08*(i%3)))
	box(29,y+65,565,310,95,wall.darkened(.58))
	for i in 15:
		var x=50+i*37
		var b=y+65
		var v=Vector2(x+sin(i)*18,b+35+(i*31)%75)
		if j==0:
			limb(Vector2(x,b-10),v,5,Color("80402b"))
			limb(v,v+Vector2(18,26),2,gem)
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(x-22,b),Vector2(x+20,b),v]),wall)
			if i%3==0: limb(v-Vector2(5,15),v,4,gem)
	for x in [65,556]:
		timber(Vector2(x,y+105),Vector2(x,y+362))
		timber(Vector2(x,y+168),Vector2(x+(70 if x==65 else -70),y+105))
		var flame=Vector2(x,y+222)
		for r in [75,52,30]: draw_circle(flame,r,Color(1,.55,.12,.08))
		limb(flame,flame+Vector2(0,36),6,Color("b26735"))
		oval(flame,11,18+sin(clock*12+x)*4,Color("ff8332"))
		oval(flame+Vector2(0,4),6,11,GOLD)
	for h in [103,366]: timber(Vector2(37,y+h),Vector2(583,y+h))
	var fraction=clampf(float(c.shaft-c.STRATA[j])+c.work_mine/c.cut_cost(),0.,10.)*.1
	skeleton(Vector2(277,y+203),floori(5*fraction),j%3)
	if fraction<1.:
		for n in 13:
			var b=Vector2(182+13*n,y+203)
			if n>=fraction*13: oval(b,18,42+sin(n*3)*11,wall.darkened(.21))
	if j in [1,4,5]: cascade(Vector2(86,y+115),234,Color("ff642a") if j==5 else Color("49b6bd"),clock)
	if j in [2,3,5]:
		for n in 4:
			var q=Vector2(105+n*19,y+247+cos(n)*12)
			draw_circle(q,29,Color(gem,.1+.07*sin(clock*3+n)))
			crystal(q,14+4*sin(clock+n),gem)
	if c.miners[0]>=4:
		for n in 5: draw_line(Vector2(50,y+169+n*36),Vector2(85,y+169+n*36),GOLD,5)
	if c.miners[0]>=2: timber(Vector2(79,y+113),Vector2(148,y+175))
	if c.miners[1]>=2:
		for n in 3:
			var p=Vector2(345+n*28,y+329)
			box(p.x,p.y,26,25,3,Color("a76330"))
			draw_line(p,p+Vector2(23,23),GOLD,3)
	if c.miners[2]>=2:
		draw_line(Vector2(340,y+113),Vector2(340,y+165),GOLD,3)
		crystal(Vector2(340,y+178),18,MINT)
	if c.miners[3]>=2:
		for n in 10:
			var q=Vector2(96+n*48,y+116)
			poly([q,q+Vector2(32,0),q+Vector2(16,28)],GOLD if n%2 else Color("d95629"))
	if c.finds_mine[j]:
		if j in [3,5]: dino(2+j,Vector2(434,y+236),.48,-1,.3*sin(clock*4),true,true)
		elif j==2:
			oval(Vector2(428,y+202),27,37,GOLD)
			oval(Vector2(420,y+192),8,14,WHITE)
		else:
			for i in range(1+(2 if j==4 else 0)):
				var b=Vector2(390+i*53,y+231)
				draw_colored_polygon(PackedVector2Array([b-Vector2(30,0),b-Vector2(0,62),b+Vector2(30,0)]),gem)
				oval(b-Vector2(0,10),9,15,wall)
	var t=clock*1.25+j
	hunter(Vector2(152,y+355),1,true)
	for i in 7:
		var u=fposmod(clock*.668+.62+i*.036,1.)
		draw_circle(Vector2(228+u*(i-3)*20,y+349-120*u*(1-u)),3,gem)
	porter(314+sin(t)*83,y+355,t,1)
	porter(496,y+355,PI,2)
	for x in [618,699]: timber(Vector2(x,y),Vector2(x,y+436))
	box(27,y+20,566,58,14,INK)
	label(44,y+59,str(c.STRATA[j])+" m    "+BEDS[j],29,gem,534)
	label(15,y+414,TREASURE[j]+"   +2.5% DNA" if c.finds_mine[j] else "Discovery at "+str(c.STRATA[j]+10)+" m",23,WHITE,585)
func mine_draw(c):
	draw_rect(Rect2(0,0,720,1280),Color("301f23"))
	var cam=offset_mine-720*smoothstep(0.,1.65,descent)
	if cam<0:
		draw_rect(Rect2(0,0,720,180-cam),Color("77bfc2"))
		for i in 11: draw_circle(Vector2(i*74,182-cam),64,Color("418053"))
		draw_rect(Rect2(0,180-cam,720,90),Color("854828"))
	for j in c.strata()+1:
		var y=114+j*436-cam
		if y<733 and y> -345: bed(c,j,y)
	var route=436.*(c.strata()+1)-96.
	var lift=160-cam+route*(.5+.5*sin(clock*110./route))
	if lift<780 and lift>50:
		draw_line(Vector2(658,0),Vector2(658,lift),WHITE,3)
		for n in 5: draw_circle(Vector2(632+n*13,lift-7-abs(sin(n))*6),11,Color("eac28a"))
		poly([Vector2(617,lift-10),Vector2(701,lift-10),Vector2(689,lift+26),Vector2(629,lift+26)],Color("ac592d"))
		for n in 3: draw_line(Vector2(619,lift-9+n*15),Vector2(698,lift-9+n*15),Color("f1b169"),4)
		for x in [636,681]:
			var hub=Vector2(x,lift+29)
			draw_circle(hub,12,INK)
			limb(hub,hub+Vector2.from_angle(clock*5)*8,3,GOLD)
	var top=114+(c.strata()+1)*436-cam
	if top<730:
		porter(120,top+119,0,3)
		label(183,top+68,"Next   "+BEDS[c.strata()+1]+"   "+str(c.STRATA[c.strata()+1])+" m" if c.strata()<5 else "Endless descent",24,GOLD,506)
		label(183,top+111,"Fossil every "+str(maxi(15,65-c.miners[1]*5))+" m   /   Amber every "+str(maxi(18,110-c.miners[2]*10))+" m",21,WHITE,506)
	draw_rect(Rect2(0,0,720,114),INK)
	box(18,21,145,69,14,Color("b94926"))
	label(18,66,"‹ Nest",28,WHITE,145)
	label(173,57,"Excavation",35,WHITE,330)
	label(173,91,"Tap depth to return",19,MINT,330)
	box(514,21,188,69,14,Color("265352"))
	label(514,67,str(c.shaft)+" m ↓",29,GOLD,188)
	draw_rect(Rect2(0,730,720,550),INK)
	label(14,778,call("num",c.stone)+" stone",32,GOLD,310)
	label(331,776,"Next metre   "+duration_text(ceili((c.cut_cost()-c.work_mine)/c.force_mine())),24,WHITE,371)
	box(28,796,664,12,6,Color("426262"))
	box(28,796,maxf(2,664*c.work_mine/c.cut_cost()),12,6,MINT)
	label(10,853,mine_note if clock<note_until else "Museum   "+str(c.bones[0]+c.bones[1]+c.bones[2])+"/15 bones    •    "+str(c.finds_mine.count(1))+"/6 discoveries",24,WHITE,700)
	for i in 4:
		var y=880+i*95
		box(15,y,690,88,13,Color("f6e1b4"))
		if i==0: hunter(Vector2(52,y+86),1,true)
		else: porter(70,y+85,0,i)
		label(140,y+36,["Diggers","Carriers","Researchers","Tribe chief"][i]+"   Lv "+str(c.miners[i]),27,INK)
		label(140,y+67,["Faster digging","Stone & fossils","Amber DNA & shards","Tribe efficiency"][i],21,Color("734327"))
		var cost=c.stone_cost(i)
		box(475,y+8,218,72,12,Color("ad4221") if c.stone>=cost else Color("605443"))
		label(475,y+54,"MAX" if c.miners[i]>=50 else call("num",cost)+" stone",25,WHITE,218)
