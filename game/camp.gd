extends "res://art.gd"
var page=-1
var report=""
var boss=0.
var intro=0.
var hp=0
var maxhp=0
var debris=[]
var season=0.
func now():
	return int(Time.get_unix_time_from_system())
func camp_touch(c,p):
	if p.y<125:
		page=-1
		return
	if p.y<217:
		page=clampi(int(p.x/144),0,4)
		report=""
		return
	var i=int((p.y-316)/149)
	if p.y<316: return
	if page==0 and p.y>=1050: c.music=not c.music
	if page==1:
		if i<3:
			if c.depart(i,now()): report="Sent "+c.NAMES[c.lead]+" to explore"
			elif c.trip>=0: report="Expedition already underway"
			elif c.day==int(now()/86400.): report="Next trek at midnight UTC"
			else: report="Recruit a helper first"
		elif c.trip>=0 and now()>=c.due: report=c.claim_trip(now())
	if page==2 and i<4:
		report="Artifact improved by 5%" if c.fuse(i) else "Find an item and reset 5 times to fuse"
	if page==3 and i<5:
		if i<=c.wins:
			c.mutation=i
			report=c.EGGS[i]+" equipped"
		else: report="Defeat "+str(i)+" guardians first"
	if c.trip>=0: print("CAMP_TREK")
	c.save_game()
func skeleton(p,n,j):
	draw_set_transform(p,0,Vector2(.94,.94))
	for i in 5:
		var col=WHITE if i<n else Color("476565")
		match i:
			0:
				for k in 6: limb(Vector2(-85+k*12,-15),Vector2(-77+k*12,-15),4,col)
				for k in 5: draw_arc(Vector2(-73+k*10,-13),11,-.6,1.9,10,col,3,true)
			1:
				for x in [-78,-30]:
					limb(Vector2(x,-7),Vector2(x+9,13),5,col)
					limb(Vector2(x+9,13),Vector2(x,36),4,col)
					limb(Vector2(x,36),Vector2(x+12,36),3,col)
			2:
				for k in 7: limb(Vector2(-87-k*10,-13+k*3),Vector2(-94-k*10,-11+k*3),4-k*.4,col)
			3:
				limb(Vector2(-20,-14),Vector2(3,-23-j*9),6,col)
				if j==1:
					for k in 5: poly([Vector2(-82+k*13,-20),Vector2(-86+k*13,-42),Vector2(-72+k*13,-20)],col)
			4:
				var head=Vector2(17,-23-j*9)
				oval(head,19,12,col)
				limb(head,head+Vector2(26,3),6,col)
				draw_circle(head,5,INK)
				if j==0: limb(head,head+Vector2(21,-22),3,col)
	draw_set_transform(Vector2.ZERO)
func camp(c):
	draw_rect(Rect2(0,0,720,1280),Color("0c2b31"))
	box(20,29,133,70,25,Color("21474c"))
	label(20,75,"‹ Nest",26,WHITE,133)
	label(173,78,"Field camp",38)
	label(447,73,str(int(minf(c.shards,999999)))+" shards",23,GOLD,255)
	for i in 5:
		box(i*144+3,134,138,70,18,GOLD if page==i else Color("21474c"))
		label(i*144,178,["Museum","Treks","Artifacts","Eggs","Secrets"][i],21,INK if page==i else WHITE,144)
	label(24,277,["Fossil gallery","Daily expedition","Artifact vault","Egg mutations","Hidden records"][page],38,WHITE,672)
	for i in [3,3,4,5,6][page]:
		var y=316+i*(99 if page==4 else 149)
		box(26,y,668,87 if page==4 else 136,23,Color("306360") if page==3 and c.mutation==i else Color("1b4548"))
		match page:
			0:
				skeleton(Vector2(214,y+70),c.bones[i],i)
				label(272,y+48,["Styracosaurus","Stegosaurus","Brachiosaurus"][i],29)
				label(272,y+85,str(c.bones[i])+" / 5   •   +25% when complete",21,MINT)
				for j in 5: box(272+j*68,y+103,57,13,6,GOLD if j<c.bones[i] else INK)
			1:
				dino([10,12,14][i],Vector2(115,y+72),1.,1)
				label(220,y+45,["Fern hollow","Lava beds","Star basin"][i],31)
				label(220,y+80,["15 min","1 hour","4 hours"][i]+("   •   Half time" if c.eras>=3 else ""),23,MINT)
				label(220,y+113,str(i+1+c.skills[11])+" bones   +   "+str(2*(i+1))+" shards   +   artifact",21,GOLD)
			2:
				var col=Color(["648788","e6d5aa","70dcc9","c899ff","ffd258"][c.grades[i]])
				star(Vector2(97,y+71),44,col)
				label(171,y+55,c.FINDS[i],31)
				label(171,y+104,c.GRADES[c.grades[i]]+"   •   "+c.TYPES[i]+" +"+str(c.loot[i])+"%",24,col)
			3:
				oval(Vector2(100,y+65),34,47,Color(["f6ce7b","5eeae9","ff8a46","96ccff","be88ff"][i]))
				star(Vector2(100,y+65),23,INK)
				label(175,y+54,c.EGGS[i],30)
				label(175,y+98,c.GIFTS[i],23,MINT)
				label(492,y+75,"Active" if i==c.mutation else ("Equip" if i<=c.wins else str(i)+(" win" if i==1 else " wins")),22,GOLD,180)
			4:
				label(65,y+52,c.MEDALS[i] if c.badges[i] else "Undiscovered",26)
				label(493,y+52,"+5% DNA" if c.badges[i] else "?",24,GOLD,170)
	match page:
		0:
			label(0,856,"Find bones on treks and in boss fights.",24,MINT,720)
			label(0,915,"Finished skeletons boost all DNA forever.",23,WHITE,720)
			box(65,1050,590,96,25,GOLD)
			label(65,1110,"Biome music   "+("On" if c.music else "Off"),28,INK,590)
		1:
			var line="Choose one trek per UTC day"
			if c.trip>=0:
				var left=maxi(0,c.due-now())
				line=c.NAMES[c.lead]+"   "+str(ceili(left/60.))+" min left" if left else "Collect rewards"
			elif c.day==int(now()/86400.): line="Next trek at midnight UTC"
			box(35,820,650,124,30,GOLD)
			label(35,898,line,27,INK,650)
			label(0,1044,"Treks continue while you’re away.",22,MINT,720)
		2:
			label(0,972,"Best finds equip automatically.",23,MINT,720)
			label(0,1034,"Tap to fuse for 5 shards after five resets.",24,GOLD,720)
		3: label(0,1120,str(c.wins)+" wins   •   "+str(maxi(0,40-c.since))+" egg hits to guardian",23,MINT,720)
		4:
			label(0,972,"Asteroid resets   "+str(c.eras),29,WHITE,720)
			label(0,1032,"3 resets   •   Half-time expeditions",24,MINT,720)
			label(0,1081,"5 resets   •   Artifact fusion",24,MINT,720)
	if report!="": label(0,1222,report,23,GOLD,720)
func shatter(p):
	for i in 23:
		var v=Vector2.from_angle(randf()*TAU)
		debris.append([p+v*80,v*randf_range(110,380)-Vector2(0,200),randf(),1.5])
func simulate(dt):
	season+=dt
	for j in range(debris.size()-1,-1,-1):
		var a=debris[j]
		a[1].y+=980*dt
		a[0]+=a[1]*dt
		a[2]+=dt*a[1].x*.04
		if a[0].y>607 and a[1].y>0:
			a[0].y=607
			a[1]*=Vector2(.7,-.44)
		a[3]-=dt
		if a[3]<=0: debris.remove_at(j)
func weather():
	var night=.5-.5*cos(season*TAU/180)
	draw_rect(Rect2(0,0,720,704),Color(.06,.05,.22,.59*night))
	for i in 27: star(Vector2(i*181%710,130+i*89%204),3,Color(1.,.92,.74,night))
	for j in 4:
		var p=Vector2(fmod(season*39+j*40,940)-110,202+sin(j+season*.6)*20)
		var flap=sin(season*6+j)*11
		draw_polyline(PackedVector2Array([p+Vector2(-18,flap),p,p+Vector2(18,flap)]),INK,3,true)
	var rain=clampf(sin(season*.09-.8)*2,0.,1.)
	if rain>0:
		for i in 67:
			var p=Vector2(fposmod(i*193-season*95,720),fmod(i*51+season*410,680))
			draw_line(p,p+Vector2(-5,21),Color(.72,.93,1.,rain*.47),2,true)
