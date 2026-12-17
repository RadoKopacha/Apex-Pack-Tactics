extends Node2D
const Dino=preload("res://dinosaur.gd")
const INK=Color("122524")
const PALE=Color("fff1cb")
const GOLD=Color("ffc359")
const JADE=Color("79dcac")
const RED=Color("ff8257")
var g
var font=SystemFont.new()
func _ready():
	font.font_names=PackedStringArray(["Arial","Roboto"])
	font.font_weight=800
func word(x,y,w,s,size,col=PALE,left=false):
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER,w,size,col)
func bar(x,y,w,h,amount,col):
	draw_rect(Rect2(x,y,w,h),Color("536359"))
	if amount>0: draw_rect(Rect2(x,y,w*minf(1,amount),h),col)
func panel(x,y,w,h,c=INK,skew=12):
	draw_colored_polygon(PackedVector2Array([Vector2(x+skew,y),Vector2(x+w,y),Vector2(x+w-skew,y+h),Vector2(x,y+h)]),c)
func _draw():
	if g==null: return
	var form=g.form
	var species=Dino.NAMES[form].to_upper()
	if g.mode in ["home","dead"]:
		panel(-140,0,752,720,INK,135)
		panel(475,0,146,720,GOLD,135)
		word(49,92,490,"A P E X    /    0 2",23,JADE,true)
		word(39,225,484,"DINO",125,PALE,true)
		word(42,294,485,"EVOLUTION",69,GOLD,true)
		word(48,366,460,"HUNT    /    FEED    /    ADAPT" if g.mode=="home" else "HUNT ENDED   •   GROWTH SAVED",22,PALE,true)
		panel(42,437,395,93,GOLD)
		word(42,496,395,"START HUNT   ›" if not g.total else "CONTINUE   ›",30,INK)
		panel(42,557,395,66,Color("28443e"))
		word(42,598,395,"FIELD GUIDE",20)
		word(46,674,430,"Петър Николов    /    2.0",16,JADE,true)
		return
	if g.mode!="hunt":
		draw_rect(Rect2(0,0,1280,720),Color("ed102422"))
		if g.mode=="paused":
			word(0,290,1280,"PAUSED",58,GOLD)
			panel(224,367,390,90,JADE)
			panel(664,367,390,90,PALE)
			word(224,424,390,"RESUME",26,INK)
			word(664,424,390,"HOME",26,INK)
		elif g.mode=="genes":
			word(0,91,1280,"MUTATIONS",49)
			word(0,147,1280,"%d FOOD    /    Growth stays when you spend"%g.food,23,GOLD)
			for i in 3:
				var x=94+i*370
				var n=g.level[i]
				var col=[RED,JADE,GOLD][i]
				panel(x,200,350,330,Color("25433b"))
				word(x,265,350,g.UP[i].to_upper(),31,col)
				word(x,319,350,["+8 bite damage","−7 damage taken","+0.55 run speed"][i],21)
				for k in 3: panel(x+47+87*k,361,78,13,col if k<n else INK,4)
				panel(x+31,417,288,76,col if g.food>=g.cost(i) and n<3 else INK)
				word(x,465,350,"MAX" if n==3 else "%d FOOD"%g.cost(i),23,INK if g.food>=g.cost(i) and n<3 else PALE)
			panel(432,586,416,77,GOLD)
			word(432,636,416,"BACK TO HUNT",23,INK)
		else:
			word(0,92,1280,"FIELD GUIDE",49,GOLD)
			for i in 4:
				panel(100,136+94*i,510,78,Color("25433b"))
				word(128,184+94*i,326,Dino.NAMES[i],25,PALE,true)
				word(450,184+94*i,142,"%d meat"%g.NEED[i],20,JADE)
			for i in 6:
				word(658,171+56*i,590,["Drag to move across the valley.","Hold BITE close to prey to feed.","Sprint to catch fleeing herds.","Avoid red horns until you grow.","Tap MUTATE to spend food.","Your forms and upgrades autosave."][i],22,PALE,true)
			word(0,561,1280,"Species changes are fictional. Markings and colors are artistic reconstructions.",19,JADE)
			word(0,654,1280,"TAP TO RETURN",23,GOLD)
		return
	for a in g.herd:
		var d=a.d
		var p=g.cam.unproject_position(d.position+Vector3.UP*(d.scale.x*2.15+.16))
		if p.x<20 or p.x>1260: continue
		var col=RED if d.kind==6 else JADE
		draw_circle(p,6,col)
		if a.hp<a.max: bar(p.x-38,p.y+10,76,6,float(a.hp)/a.max,col)
	panel(-20,0,445,107,INK)
	word(25,41,360,species,23,PALE,true)
	bar(25,57,345,12,g.life/100.,RED)
	bar(25,78,345,7,g.energy/100.,JADE)
	panel(435,14,330,74,INK)
	word(438,48,320,"APEX   /   %d MEAT"%g.total if form==3 else "GROWTH   %d / %d"%[g.total,g.NEED[form+1]],19)
	bar(464,62,264,7,1. if form==3 else float(g.total)/g.NEED[form+1],GOLD)
	panel(798,14,332,74,GOLD)
	word(798,59,332,"MUTATE    /    %d FOOD"%g.food,22,INK)
	panel(1150,14,107,74)
	word(1150,60,107,"II",26)
	if g.notice>0:
		panel(409,121,462,54)
		word(409,156,462,g.message,21,GOLD)
	var center=g.anchor if g.stick>=0 else Vector2(152,582)
	draw_circle(center,98,Color("96122524"))
	draw_arc(center,96,0,TAU,64,PALE,2,true)
	draw_circle(center+g.move*62,34,PALE)
	for i in 2:
		var p=[Vector2(950,619),Vector2(1130,579)][i]
		var r=[62,86][i]
		draw_circle(p,r+5,INK)
		draw_circle(p,r,GOLD if i else Color("28564d"))
		draw_arc(p,r,-PI/2,-PI/2+TAU*(1-g.cooldown/.5 if i else g.energy*.01),56,PALE,4)
		word(p.x-r,p.y+8,r*2,"BITE" if i else "SPRINT",27 if i else 18,INK if i else PALE)
