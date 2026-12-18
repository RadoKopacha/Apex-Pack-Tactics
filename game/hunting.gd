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
func squad(c):
	pack.clear()
	for i in range(19,-1,-1):
		if c.active(i) and pack.size()<3: pack.append(i)
var blows=[]
func begin_hunt(c):
	blows.clear()
	if pack.is_empty() or area>c.lands: return
	hunt="fight"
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
	if hunt!="fight": return
	for strike in blows.duplicate():
		strike[2]+=dt
		if strike[2]>.82: blows.erase(strike)
	timer-=dt
	flash-=dt
	dodge-=dt
	volley-=dt
	frenzy_hit-=dt
	bleed-=dt
	poison-=dt
	incoming-=dt
	stamina=minf(100.,stamina+dt*((6 if poison>0 else 13)+4*c.skills[38]))
	if bleed>0: enemy-=dt*4.*(1+c.skills[39])
	if volley<=0:
		var prior=enemy
		volley=.95 if not pack.has(4) else .72
		for i in pack:
			var hit=1.6+i*.16+c.stage(i)*.6
			if i in [9,19]: hit*=1.45
			if i in [8,15]: bleed=2.
			if i==5 and round_id%2==0: hit*=1.6
			enemy-=hit*(1.+.2*c.skills[36])*(1+c.skills[42] if enemy<(140.+area*85)*.25 else 1)*(1.+c.meat*.01)*(1.55 if armor[1]==0 else 1.)
		blows.append([Vector2(360,390),"−%.1f"%(prior-enemy),0.,false])
	if incoming<=0:
		if dodge<=0:
			var harm=(19+area*2)*(1. if armor[0]>0 else .62)
			if pack.has(3) or pack.has(16): harm*=.68
			if area==1: poison=3.
			if area==2: stamina=maxf(0,stamina-20)
			if area==3: harm+=6
			vitality-=harm*(1.-.2*c.skills[40])
			flash=.28
		elif c.skills[43]:
			enemy-=10
			blows.append([Vector2(360,425),"Counter  −10",0.,true])
		round_id+=1
		incoming=(1.34 if area==4 and round_id%2 else 4.1-area*.27)+(1.1 if armor[2]==0 else 0.)
	if enemy<=0: finish(c,true)
	elif timer<=0 or vitality<=0: finish(c,false)
func weak(i):
	return Vector2([177,366,565][i],438+[-6,-75,18][i]+sin(clock*3)*6)
func hunt_touch(c,p):
	if p.y<110:
		hunt="map" if hunt!="map" else ""
		return
	match hunt:
		"map":
			if p.y>=254 and p.y<1054:
				var z=int((p.y-254)/160)
				if z<=c.lands:
					area=z
					squad(c)
					hunt="pack"
		"pack":
			if p.y>=290 and p.y<970 and p.x>=20 and p.x<700:
				var i=int((p.y-290)/136)*4+int((p.x-20)/170)
				if not c.active(i): return
				if pack.has(i): pack.erase(i)
				elif pack.size()<3: pack.append(i)
				else:
					pack.pop_front()
					pack.append(i)
			elif p.y>=1110: begin_hunt(c)
		"fight":
			if p.y>1035:
				if p.x<360 and stamina>=17:
					dodge=.88+.3*c.skills[37]
					stamina-=17
				elif p.x>=360 and stamina>=40 and frenzy_hit<=0:
					enemy-=15+4*pack.size()
					blows.append([Vector2(360,470),"Rush  −"+str(15+4*pack.size()),0.,true])
					bleed=4.
					stamina-=40
					frenzy_hit=5.-1.5*c.skills[41]
					if c.skills[44]:
						for k in 3: armor[k]=maxi(0,armor[k]-1)
			else:
				for i in 3:
					if p.distance_to(weak(i))<80 and stamina>=5:
						stamina-=5
						enemy-=6 if aim==i else 2
						blows.append([weak(i),"Critical  −6" if aim==i else "−2",0.,aim==i])
						armor[i]=maxi(0,armor[i]-1)
						aim=(i+1)%3
						break
		"result": hunt="map"
func hunt_draw(c):
	paper_page()
	rule(22,100,668)
	label(22,72,"‹ Nest" if hunt=="map" else "‹ Map",25,INK,142)
	label(180,73,"Hunting grounds",36,INK)
	match hunt:
		"map":
			label(0,159,"Territories   "+str(c.lands)+" / 5",34,RUST,720)
			label(0,209,"Meat +"+str(c.meat)+"% crew   •   Scales +"+str(mini(60,c.scales*2))+" HP",23,PINE,720)
			for i in 5:
				var y=254+i*160
				rule(28,y,664)
				portrait(FOES[i],Vector2(122,y+74),60)
				if i<=c.lands: wash(221,y+13,271,48,PAINT[i],.32)
				label(236,y+48,REGIONS[i],31,INK)
				label(236,y+87,c.NAMES[FOES[i]]+"   /   "+HAZARDS[i],19,INK)
				label(236,y+122,["+4","+25","+150","+1K","+7K"][i]+" DNA/s" if i<c.lands else ("Hunt   ›" if i==c.lands else "Locked"),22,RUST)
			label(0,1121,"Break defenses and dodge the warning.",24,INK,720)
			label(0,1166,"Captured lands keep earning offline.",23,PINE,720)
		"pack":
			label(0,171,REGIONS[area],38,RUST,720)
			label(0,229,"Choose up to 3 owned species   •   "+str(pack.size())+"/3",24,INK,720)
			for i in 20:
				var x=20+(i%4)*170
				var y=290+int(i/4.)*136
				rule(x+4,y,152)
				if pack.has(i): wash(x+10,y+12,141,74,JADE,.32)
				if pack.has(i): draw_arc(Vector2(x+80,y+47),44,-2.8,3.2,46,RUST,4,true)
				if c.active(i): portrait(i,Vector2(x+80,y+46),35)
				else: label(x,y+64,"Locked",20,SEPIA,162)
				label(x,y+110,c.NAMES[i],13 if c.NAMES[i].length()>14 else 17,RUST if pack.has(i) else INK,162)
			label(0,1032,"Red target = critical   •   Red warning = dodge",23,PINE,720)
			if pack.size(): wash(108,1120,504,91,HONEY,.49)
			stamp(40,1110,640,112,PINE)
			label(40,1178,"Start hunt" if pack.size() else "Recruit a dinosaur first",32,INK,640)
		"fight":
			rule(38,133,644)
			label(0,201,c.NAMES[FOES[area]]+"   •   "+str(ceili(timer))+"s",38,INK,720)
			label(0,250,"Target   "+str(ceili(enemy))+" HP",28,RUST,720)
			dino(FOES[area],Vector2(369,428),2.65,-1,1. if incoming<.26 else 0.,area==4)
			for i in 3:
				var p=weak(i)
				if armor[i]>0:
					for k in armor[i]:
						var pt=p+Vector2((k-1)*24,-40)
						draw_line(pt-Vector2(3,10),pt+Vector2(3,-23),SEPIA,3,true)
				if aim==i: oval(p,46,46,Color(HONEY,.5))
				stamp(p.x-49,p.y-48,98,96,RUST if aim==i else SEPIA)
				label(p.x-55,p.y+9,str(armor[i]) if armor[i]>0 else "×",30,RUST if aim==i else INK,110)
				label(p.x-70,570,PARTS[i] if armor[i] else "Broken",24,INK,140)
			if incoming<1.1: box(44,601,632,61,24,Color("b53632"))
			label(0,642,"Evading!" if dodge>0 else (HAZARDS[area]+"   •   DODGE!" if incoming<1.1 else ("Bleeding" if bleed>0 else "Hit the red target")),26,WHITE if incoming<1.1 else INK,720)
			for j in pack.size(): dino(pack[j],Vector2(360+(j-(pack.size()-1)*.5)*202,750-44*maxf(0,dodge)),1.,1,maxf(0,volley-.52)*2)
			label(0,898,"Pack   "+str(ceili(vitality))+" HP",29,INK,720)
			rule(60,942,600)
			rule(60,963,600)
			for tick in int(stamina):
				draw_line(Vector2(62+tick*6,960),Vector2(66+tick*6,945+sin(tick)*2),PINE,3,true)
			label(0,1008,"Stamina   "+str(int(stamina)),21,PINE,720)
			for j in 2:
				wash(58+j*338,1071,254,111,LAKE if not j else POPPY,.36)
				stamp(30+j*338,1050,310,155,RUST if not j else PINE)
				label(24+j*348,1121,"Dodge" if not j else "Pack rush",32,INK,324)
				label(24+j*348,1164,"17 stamina" if not j else ("40 stamina" if frenzy_hit<=0 else str(ceili(frenzy_hit))+"s"),24,INK,324)
			for strike in blows: hit_text(strike[0]-Vector2(0,115*strike[2]),strike[1],WHITE,strike[2],strike[3])
			if flash>0: draw_rect(Rect2(0,0,720,1280),Color(1,.2,.1,flash))
		"result":
			dino(FOES[area],Vector2(350,425),2.6,-1,0.,true)
			label(0,656,result,45,RUST,720)
			label(0,752,rewards,23,INK,720)
			label(0,1050,"Tap to return to the map",26,PINE,720)

