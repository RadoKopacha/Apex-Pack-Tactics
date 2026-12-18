extends "res://camp.gd"
const REGIONS=["Fern valley","Blackwater","Stone ridge","Ash caldera","Meteor crater"]
const FOES=[14,16,17,10,19]
const HAZARDS=["Horn charge","Toxic mist","Rockslide","Lava surge","Double impact"]
const HUES=["367351","24605c","53687c","943a30","60365f"]
var hunt=""
var area=0
var pack=[]
var timer=0.
var stamina=100.
var vitality=100.
var enemy=0.
var armor=[]
var incoming=0.
var dodge=0.
var poison=0.
var bleed=0.
var volley=0.
var frenzy_hit=0.
var flash=0.
var aim=0
var result=""
var rewards=""
var round_id=0
const PARTS=["Horns","Armor","Tail"]
var hit_at=Vector2.ZERO
var hit_word=""
var hit_fx=0.
var trail_note=""
var note_left=0.
func squad(c):
	pack.clear()
	for i in range(c.NAMES.size()-1,-1,-1):
		if c.active(i) and pack.size()<3: pack.append(i)
func begin_hunt(c):
	if pack.is_empty() or area>c.lands: return
	hunt="fight"
	hit_fx=0.
	timer=55.
	enemy=140.+area*85
	vitality=100.+minf(60,c.scales*2)
	stamina=100.
	armor=[3,4,3]
	incoming=4.
	volley=.5
	dodge=0.
	flash=0.
	bleed=0.
	poison=0.
	round_id=0
	frenzy_hit=0.
	aim=0
	print("HUNT_STARTED")
func finish(c,won):
	hunt="result"
	result="Trail lost"
	rewards="Return with a stronger pack"
	if not won: return
	var first=area==c.lands
	if first: c.lands+=1
	c.meat+=area+1
	c.scales+=1
	c.dig(area%3,1)
	var bonus=ceilf((c.rate(false)+c.tap())*(20+area*8))
	c.gain(bonus)
	result="Territory claimed" if first else "Hunt complete"
	rewards="+"+str(area+1)+" meat   +1 scale   +1 fossil"
	if area==4:
		c.legend=true
		rewards="Eclipse skin earned   •   "+c.roll()
	elif first: c.shards+=2
	c.save_game()
	print("HUNT_WON")
func hunting_step(c,dt):
	hit_fx-=dt
	note_left-=dt
	if hunt!="fight": return
	timer-=dt
	flash-=dt
	dodge-=dt
	volley-=dt
	frenzy_hit-=dt
	bleed-=dt
	poison-=dt
	incoming-=dt
	stamina=minf(100.,stamina+dt*(6 if poison>0 else 13))
	if bleed>0: enemy-=dt*4.
	if volley<=0:
		volley=.95 if not pack.has(4) else .72
		for i in pack:
			var hit=1.6+i*.16+c.stage(i)*.6
			if i in [9,19,24]: hit*=1.45
			if i in [8,15,23]: bleed=2.
			if i==5 and round_id%2==0: hit*=1.6
			enemy-=hit*(1.+c.meat*.01)*(1.55 if armor[1]==0 else 1.)
	if incoming<=0:
		if dodge<=0:
			var harm=(19+area*2)*(1. if armor[0]>0 else .62)
			if pack.has(3) or pack.has(16): harm*=.68
			if area==1: poison=3.
			if area==2: stamina=maxf(0,stamina-20)
			if area==3: harm+=6
			vitality-=harm
			flash=.28
		round_id+=1
		incoming=(1.34 if area==4 and round_id%2 else 4.1-area*.27)+(1.1 if armor[2]==0 else 0.)
	if enemy<=0: finish(c,true)
	elif timer<=0 or vitality<=0: finish(c,false)
func weak(i):
	return Vector2([177,366,565][i],438+[-6,-75,18][i]+sin(clock*3)*6)
func hunt_touch(c,p):
	if p.y<110:
		hunt="map" if hunt!="map" else ""
		print("HUNT_TO_MAP" if hunt=="map" else "HUNT_TO_NEST")
		return
	match hunt:
		"map":
			if p.y>=254 and p.y<1054:
				var z=int((p.y-254)/160)
				if z<=c.lands:
					area=z
					squad(c)
					hunt="pack"
					print("PACK_PICKER")
					note_left=0.
				else:
					trail_note="Win "+REGIONS[z-1]+" first"
					note_left=2.
		"pack":
			if p.y>=290 and p.y<970 and p.x>=20 and p.x<700:
				var i=int((p.y-290)/136)*4+int((p.x-20)/170)
				if not c.active(i):
					trail_note="Recruit "+c.NAMES[i]+" in Dinos first"
					note_left=2.
					return
				note_left=0.
				if pack.has(i): pack.erase(i)
				elif pack.size()<3: pack.append(i)
				else:
					pack.pop_front()
					pack.append(i)
			elif p.y>=1110: begin_hunt(c)
		"fight":
			if p.y>1035:
				if p.x<360 and stamina>=17:
					dodge=.88
					stamina-=17
				elif p.x>=360 and stamina>=40 and frenzy_hit<=0:
					hit_at=Vector2(360,435)
					hit_fx=.44
					hit_word="Rush  −"+str(15+4*pack.size())
					enemy-=15+4*pack.size()
					bleed=4.
					stamina-=40
					frenzy_hit=5.
			else:
				for i in 3:
					if p.distance_to(weak(i))<80 and stamina>=5:
						stamina-=5
						hit_at=weak(i)
						hit_fx=.44
						hit_word="Critical  −6" if aim==i else "−2"
						enemy-=6 if aim==i else 2
						armor[i]=maxi(0,armor[i]-1)
						aim=(i+1)%3
						break
		"result": hunt="map"
const BIOME_LIGHT=["ffdd70","8ef5dd","c3eaff","ff994b","ffc1a8"]
func vista(zone,x,y,w,h):
	var tint=Color(HUES[zone])
	var sun=Color(BIOME_LIGHT[zone])
	draw_rect(Rect2(x,y,w,h),tint.lightened(.18))
	var disc=Vector2(x+w*.68,y+h*.32)
	var r=minf(w*.16,h*.23)
	draw_circle(disc,r*1.35,Color(sun,.22))
	draw_circle(disc,r,sun)
	for j in 2:
		var pts=[Vector2(x,y+h)]
		for n in 13:
			var high=.5+.13*j+.16*sin(n*2.7+j*3+zone)+.055*cos(n*.8)
			pts.append(Vector2(x+w*n/12.,y+h*high))
		pts.append(Vector2(x+w,y+h))
		poly(pts,tint.darkened(.11+j*.32))
	draw_rect(Rect2(x,y+h*.76,w,h*.24),tint.darkened(.57))
	if zone in [0,1]:
		for side in [-1,1]:
			var stem=Vector2(x+w*(.12 if side==1 else .89),y+h*.32)
			limb(stem,stem+Vector2(-side*w*.065,h*.52),w*.019,tint.darkened(.48))
			for j in 5:
				var tip=stem+Vector2(side*w*(.04+j*.037),h*(.09*j-.21)+sin(clock*2+j)*2)
				poly([stem,tip,stem.lerp(tip,.5)+Vector2(0,-h*.075)],tint.darkened(.32))
	elif zone==3:
		poly([Vector2(x+w*.2,y+h*.78),Vector2(x+w*.43,y+h*.24),Vector2(x+w*.57,y+h*.24),Vector2(x+w*.83,y+h*.78)],Color("4b2932"))
		poly([Vector2(x+w*.43,y+h*.24),Vector2(x+w*.57,y+h*.24),Vector2(x+w*.7,y+h*.62)],LAVA)
	for j in 12:
		var q=Vector2(x+w*(.05+.9*fmod(j*.617,1.)),y+h*(.12+.72*fposmod(j*.343-clock*.11,1.)))
		if zone==4: draw_line(q,q+Vector2(-8,9),sun,2,true)
		else: draw_circle(q,1.6+sin(j+clock*3),Color(sun,.74))

func hunt_draw(c):
	draw_rect(Rect2(0,0,720,1280),Color("112125"))
	for j in 7:
		var edge=Vector2(j*115,0)
		poly([edge,edge+Vector2(68,325+35*sin(j)),edge+Vector2(106,0)],Color("1b3337"))
	badge(22,28,142,67,SLATE)
	label(22,72,"‹ Nest" if hunt=="map" else "‹ Map",25,WHITE,142)
	label(178,76,"Hunting grounds",36,BONE,430)
	emblem(3,Vector2(659,63),.93,-1.)
	match hunt:
		"map":
			slab(28,125,664,96,Color("3d3228"))
			label(52,164,"Territories  "+str(c.lands)+" / 5",25,GOLD)
			for j in 5: crystal(Vector2(391+57*j,155),17,MINT if j<c.lands else Color("8c7351"))
			label(32,202,"Meat  +"+str(c.meat)+"% crew      •      Scales  +"+str(mini(60,c.scales*2))+" HP",20,BONE,656)
			for i in 5:
				var y=254+i*160
				var ready=i<=c.lands
				var current=i==c.lands
				if current: slab(16,y-5,688,153,GOLD,21)
				slab(21,y,678,143,Color(HUES[i]).darkened(.53) if ready else Color("263338"),17)
				vista(i,36,y+11,190,118)
				oval(Vector2(131,y+110),65,8,Color("11182099"))
				dino(FOES[i],Vector2(133,y+79),.78 if i==2 else .96,1,maxf(0.,sin(clock*2+i))*.4,i==4)
				if not ready: draw_rect(Rect2(36,y+11,190,118),Color("13232980"))
				label(247,y+42,REGIONS[i],29,WHITE)
				label(247,y+80,c.NAMES[FOES[i]],22,Color(BIOME_LIGHT[i]))
				label(247,y+113,HAZARDS[i],20,BONE)
				if ready:
					badge(520,y+36,161,66,HONEY if current else JADE)
					label(533,y+78,"Hunt  ›" if current else ["+4","+25","+150","+1K","+7K"][i]+"/s",24,INK if current else WHITE,135)
				else:
					draw_arc(Vector2(602,y+56),12,PI,TAU,16,BONE,5,true)
					slab(582,y+55,40,28,COPPER,5)
					label(516,y+115,"Locked",18,BONE,173)
			label(22,1122,trail_note if note_left>0 else "Win a hunt to claim its territory",26,GOLD,676)
			label(22,1170,"Claimed lands earn DNA even while away",21,MINT,676)
		"pack":
			label(0,157,REGIONS[area],33,GOLD,720)
			for j in 3:
				var x=29+j*222
				slab(x,186,211,76,JADE if j<pack.size() else SLATE)
				if j<pack.size():
					label(x+6,218,c.NAMES[pack[j]],22,WHITE,199)
					label(x+7,246,c.attack_description(pack[j]),17,BONE,197)
				else: label(x,235,"+  Slot "+str(j+1),22,BONE,211)
			for i in c.NAMES.size():
				var x=20+(i%4)*170
				var y=290+int(i/4.)*136
				var active=c.active(i)
				var picked=pack.has(i)
				slab(x,y,162,125,Color("256c5f") if picked else (SLATE if active else Color("213036")))
				oval(Vector2(x+81,y+81),47,7,Color("101c2390"))
				var zoom=.62*c.Atlas.zoom(c.eras,i)
				if picked: dino(i,Vector2(x+80,y+58),zoom,1,.35*maxf(0.,sin(clock*3+i)),c.alpha[i]>0)
				else: thumbnail(i,Vector2(x+80,y+58),zoom,c.alpha[i]>0)
				if not active:
					draw_rect(Rect2(x+6,y+7,150,82),Color("11232799"))
				if picked:
					draw_circle(Vector2(x+19,y+20),15,GOLD)
					label(x+4,y+27,str(pack.find(i)+1),18,INK,30)
				label(x+5,y+111,c.NAMES[i],19,GOLD if picked else (WHITE if active else Color("b0bfc0")),152)
			label(16,1020,trail_note if note_left>0 else "Pick up to three hunters   •   "+str(pack.size())+"/3",23,GOLD,688)
			label(24,1061,"Tap a gold target for a critical hit",21,MINT,672)
			badge(40,1110,640,106,HONEY if pack.size() else SLATE)
			label(40,1178,"Start hunt   ›" if pack.size() else "Recruit a dinosaur first",32,INK if pack.size() else WHITE,640)
		"fight":
			slab(18,133,684,700,SLATE,23)
			vista(area,35,228,650,575)
			label(37,178,c.NAMES[FOES[area]]+"   •   "+str(ceili(timer))+"s",30,WHITE,646)
			box(65,195,590,17,7,OBSIDIAN)
			box(65,195,maxf(2,590*enemy/(140.+area*85)),17,7,LAVA)
			oval(Vector2(363,531),181,24,Color("12252c70"))
			var lunge=1.-smoothstep(0.,.35,maxf(0,incoming))
			dino(FOES[area],Vector2(368+sin(clock*91)*maxf(0.,hit_fx)*24,435+lunge*35),2.3,-1,lunge,area==4,false,maxf(0.,1.-absf(incoming-.52)*4))
			for i in 3:
				var p=weak(i)
				var lit=aim==i
				if lit: draw_circle(p,55+sin(clock*8)*5,Color("ffe48068"))
				socket(p,39,GOLD if lit else BONE)
				if lit: draw_circle(p,34,GOLD)
				label(p.x-40,p.y+9,str(armor[i]) if armor[i]>0 else "×",27,OBSIDIAN if lit else WHITE,80)
				slab(p.x-58,535,116,43,OBSIDIAN,8)
				label(p.x-58,564,PARTS[i] if armor[i] else "Broken",19,WHITE,116)
			if hit_fx>0:
				var u=1.-hit_fx/.44
				draw_arc(hit_at,42+65*u,0,TAU,32,Color(GOLD,1.-u),4,true)
				for k in 9:
					star(hit_at+Vector2.from_angle(k*TAU/9.)*(51+u*77),9*(1.-u),GOLD)
				var at=hit_at-Vector2(135,66+u*62)
				label(at.x,at.y+3,hit_word,32,OBSIDIAN,270)
				label(at.x,at.y,hit_word,32,WHITE,270)
			var danger=incoming<1.1 and dodge<=0
			slab(45,601,630,56,Color("ae3628") if danger else OBSIDIAN)
			label(49,638,"Evading!" if dodge>0 else (HAZARDS[area]+"   •   DODGE!" if danger else ("Bleeding" if bleed>0 else "Hit the gold target")),25,WHITE,622)
			for j in pack.size():
				var attack=clampf((volley-.45)*2.,0.,1.)
				var hunter=pack[j]
				var q=Vector2(360+(j-(pack.size()-1)*.5)*202,751-45*maxf(0,dodge)-attack*41)
				dino(hunter,q,.84 if hunter in [7,17] else 1.,1,attack,false,false,clampf(1.-volley*6.,0.,1.))
			label(0,892,"Pack  "+str(ceili(vitality))+" HP      •      Prey  "+str(ceili(enemy))+" HP",26,BONE,720)
			for j in 20:
				var x=60+j*30
				slab(x,933,26,27,MINT if stamina>=5*(j+1) else SLATE,5)
			label(0,1008,"Stamina   "+str(int(stamina)),21,MINT,720)
			for j in 2:
				var can=stamina>=17 if not j else stamina>=40 and frenzy_hit<=0
				badge(24+j*348,1050,324,155,(GOLD if not j else MINT) if can else SLATE)
				label(24+j*348,1121,"Dodge" if not j else "Pack rush",32,INK if can else WHITE,324)
				label(24+j*348,1164,"17 stamina" if not j else ("40 stamina" if frenzy_hit<=0 else str(ceili(frenzy_hit))+"s"),24,INK if can else WHITE,324)
			if flash>0: draw_rect(Rect2(0,0,720,1280),Color(1,.2,.1,flash))
		"result":
			dino(FOES[area],Vector2(350,425),2.3,-1,0.,true)
			label(0,656,result,45,GOLD,720)
			label(0,752,rewards,23,WHITE,720)
			label(0,1050,"Tap to return to the map",26,MINT,720)
