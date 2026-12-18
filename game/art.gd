extends Node2D
const INK=Color("123337")
const WHITE=Color("fff6d8")
const GOLD=Color("ffd060")
const MINT=Color("71ebaf")
const SKIN=["77cc65","ef9252","68cce1","b599ec","f5746a"]
var font=SystemFont.new()
var clock=0.
var boxes={}
var fitted={}
var circles={}
var small_star=PackedVector2Array()
func box(x,y,w,h,r,c):
	var key=Vector2i(r,c.to_rgba32())
	var b=boxes.get(key)
	if b==null:
		b=StyleBoxFlat.new()
		b.bg_color=c
		b.set_corner_radius_all(r)
		if boxes.size()>=96: boxes.clear()
		boxes[key]=b
	draw_style_box(b,Rect2(x,y,w,h))
func label(x,y,s,n,c=WHITE,w=0):
	var value=str(s)
	if w>0:
		var key=Vector2i(w,n)
		var entries=fitted.get(key)
		if entries==null:
			entries={}
			fitted[key]=entries
		var fit=entries.get(value,0)
		if fit==0:
			fit=n
			while fit>12 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fit).x>w-3: fit-=1
			if entries.size()>=64: entries.clear()
			entries[value]=fit
		n=fit
	draw_string(font,Vector2(x,y),value,HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT,w if w else -1,n,c)
func oval(p,w,h,c):
	var size=Vector2(w,h)
	var points=circles.get(size)
	if points==null:
		points=PackedVector2Array()
		var count=12 if maxf(w,h)<10 else 24
		for i in count: points.append(size*Vector2.from_angle(i*TAU/count))
		if circles.size()<128: circles[size]=points
	draw_colored_polygon(Transform2D(0.,p)*points,c)
func poly(a,c):
	draw_colored_polygon(PackedVector2Array(a),c)
func star(p,r,c):
	if r<.5: return
	if small_star.is_empty():
		for i in 8: small_star.append(Vector2.from_angle(i*PI/4)*(.3 if i%2 else 1.))
	draw_colored_polygon(Transform2D(Vector2(r,0),Vector2(0,r),p)*small_star,c)
func limb(a,b,r,c):
	draw_line(a,b,c,r*2,true)
	draw_circle(a,r,c)
	draw_circle(b,r,c)
var era_tint=0
const Bestiary=preload("res://atlas.gd")
func evolved(i):
	var dye=Color(["94df38","ff9255","44e6ec","c6a6ff","ff689b","00cea1","cbdf5c","66aaff","ffbb34","e85737","ff576e","f6db86","4fde78","9593fa","ed8af2","ffba55","7297ff","c5df5a","57e4b7","dd609f","ffbc69","52fcb7","ae8aff","f282aa","5acafa"][i])
	return Color.from_hsv(fposmod(dye.h+maxi(0,era_tint-1)*.067,1.),dye.s,dye.v)
const HORN=Color("fff1bf")
# The 20 original rigs mapped to catalogue positions, with individual proportions below.
const CLASSIC=[
[0,1,2,4,0,5,7,7,15,12,9,0,2,4,7,5,7,2,7,15],
[0,1,2,4,0,5,6,7,12,9,19,0,15,2,6,15,6,17,7,2],
[2,1,2,3,4,5,16,7,8,9,10,11,0,13,14,5,2,17,18,19],
[0,1,2,3,4,5,16,7,8,9,15,11,0,13,3,5,1,17,2,2],
[0,1,2,14,4,5,6,7,8,9,10,2,11,13,3,2,16,7,2,19]]
const CLASSIC_COLORS=["70c963","db7948","41bcdc","a081d1","f16b52","50b4ae","85ad5d","76acd2","df8651","b85849","cc643a","bf9a5c","69a769","649bb9","c276a5","ed9a36","596eb2","94bf52","239f8e","a84376"]
func spear(root_pt,tip,width,tone):
	var wing=(tip-root_pt).normalized().orthogonal()*width
	poly([root_pt-wing,tip,root_pt+wing],tone)
func dino(i,p,k,dir,act=0.,king=false,neon=false,wind=0.):
	var id=Bestiary.model(era_tint,i)
	var form=Bestiary.FORMS[id]
	var shape=Bestiary.STUDIES[id]
	var feature=form[10]
	var species=CLASSIC[era_tint%5][i]
	var original=id in [20,41,42,43,44,45,34,27,48,49,50,51,28,53,54,35,37,58,59]
	var base=Color(CLASSIC_COLORS[species])
	if not original:
		base=Color.from_hsv(fposmod(base.h+.11*shape[3]+.025*i,1.),.61+.048*(id%4),.84+.04*(id%4))
	if neon: base=evolved(species).lightened(.08)
	act=clampf(act,0.,1.)
	k*=Bestiary.scale_for(era_tint,i)
	i=species if species<10 else [9,0,5,4,3,5,1,7,4,9][species-10]
	var shade=base.darkened(.42)
	var light=base.lightened(.32)
	var belly=Color("ffe3a1")
	var t=clock*(4.4 if i in [1,3,6,7,9] else 7.)+species*1.73
	var jaw=act*(1. if i in [0,5,8,9] else .4)+wind*.62+maxf(0.,sin(t*.42))*.13
	var nap=smoothstep(.78,.97,sin(clock*.36+id*2.7))*(1.-smoothstep(0.,.12,act+wind)) if form[0]!="F" else 0.
	var step=sin(t+act*PI)*(1.-nap)
	var breath=sin(clock*2.7+species)*.025
	var heavy=i in [1,3,6,7]
	var flying=i==2
	var tilt=[-.34,.06,.22,-.13,-.39,-.56,.18,-.12,.24,.31][i]*act+wind*.18
	draw_set_transform(p+Vector2(0,wind*8+step*1.6),dir*tilt,Vector2(k*dir*(1.-breath*.4),k*(1.+breath-wind*.14+act*.055)))
	var tail=Vector2(-form[8]*.92,-shape[1]*.76+step*5+sin(clock*3+species)*7)
	if i in [1,6]: tail+=Vector2(-act*9,wind*19-act*35)
	if species in [0,5,12,15]: tail+=Vector2(-12,-12+wind*19)
	if species==17: tail=Vector2(-124,-22+step*14-32*act)
	if i==1 and feature in ["club","hammer"]:
		tail=Vector2(-69+wind*39-act*12,-6-54*act+wind*26)
		limb(Vector2(-26,0),tail,7,shade)
		for j in 4: draw_circle(tail.lerp(Vector2(-26,0),j*.19),7,base)
		oval(tail,17,14,shade)
		oval(tail-Vector2(2,4),16,10,base)
		oval(tail-Vector2(6,7),7,4,light)
		for j in 4:
			var v=Vector2.from_angle(PI*.72+j*.7)
			poly([tail+v*11+v.orthogonal()*4,tail+v*21,tail+v*11-v.orthogonal()*4],belly)
		if feature=="hammer":
			for s in [-1,1]: spear(tail,tail+Vector2(-9,s*27),8,MINT)
		if act>.18: draw_arc(Vector2(-20,0),75,PI+.05,PI+.88,16,GOLD,3,true)
	elif not flying:
		var start=Vector2(-15,-2)
		var ridge=PackedVector2Array()
		var liner=PackedVector2Array()
		var scales=[]
		for j in 11:
			var u=j/10.
			var q=start.lerp(tail,u)+Vector2(0,sin(u*PI)*sin(t*.61-u*3)*6)
			var radius=15.-u*13.
			ridge.append(q-Vector2(0,radius))
			liner.append(q+Vector2(0,radius))
			if j in [2,4,6,8]: scales.append([q,radius])
		liner.reverse()
		ridge.append_array(liner)
		draw_colored_polygon(ridge,base)
		draw_polyline(ridge,shade,2.4,true)
		draw_circle(tail,2,shade)
		for pair in scales:
			limb(pair[0]-Vector2(0,pair[1]),pair[0]-Vector2(3,1),pair[1]*.24,shade)
	var flap=sin(clock*(7.+id%4))*28-31-act*20
	if flying:
		var outer=Vector2(-form[9]*.85,flap)
		poly([Vector2(-18,8),outer,Vector2(-16,flap-18),Vector2(16,0)],shade)
		if form[8]>48:
			limb(Vector2(-12,1),tail,2.4,shade)
			for s in [-1,1]:
				spear(tail.lerp(Vector2.ZERO,.25),tail+Vector2(-5,s*(19 if feature=="forked" else 9)),5,base)
		for j in 2:
			var toe=Vector2(-13-j*11,17+step*4)
			limb(Vector2(-7,4),toe,3,shade)
			if feature=="four": spear(toe,toe-Vector2(25,-9),6,light)
	else:
		for side in [-1,1]:
			for j in (2 if heavy else 1):
				var x=(-20 if j==0 else 21) if heavy else -10
				var hip=Vector2(x+side*8,6)
				var s=step*side*(1 if j else -1)
				var knee=hip+Vector2(6+s*6,11)
				var foot=hip+Vector2(-2+s*11,form[9]*.6+20-maxf(0,s)*5)
				var col=shade if side==-1 else base
				var ankle=foot.lerp(knee,.38)+Vector2(-6,0)
				limb(hip,knee,9,col)
				limb(knee,ankle,6,shade)
				limb(knee,ankle,4.6,col)
				limb(ankle,foot,4,col)
				draw_line(ankle+Vector2(1,-2),foot,light,1.3,true)
				oval(foot+Vector2(4,0),10,4,col)
				for m in 2:
					var toe=foot+Vector2(7+m*5,-2)
					poly([toe,toe+Vector2(6,5),toe+Vector2(-1,5)],belly)
	var h=lerpf(22. if heavy or i==9 else (12. if flying else 16.),float(form[3]),.6)
	var width=lerpf(40.,float(form[2]),.57)
	oval(Vector2(0,0),width,h+4,shade)
	oval(Vector2(0,-2),width-2,h,base)
	oval(Vector2(3,5),width*.75,h*.57,belly)
	oval(Vector2(-3,-6),width*.8,h*.61,base)
	for j in 5:
		var x=j*11-24
		poly([Vector2(x,-h+1),Vector2(x+6,-h),Vector2(x+2,-3+j%2*4)],shade)
	for j in 9:
		var q=Vector2(-28+j*6,1+sin(j*2.7)*3)
		draw_arc(q,2.4,.15,2.7,7,light,1.4,true)
	if species in [0,5,13,18] or feature in ["mane","quill"]:
		for j in 8:
			var pt=Vector2(-32+j*7,-11)
			var tip=pt+Vector2(-15,-10+sin(t*.6+j)*3-6*wind)
			poly([pt,tip,pt+Vector2(9,-3)],shade)
			draw_line(tip,pt+Vector2(5,-3),light,1.5,true)
	if i==1:
		for j in 7:
			var a=Vector2(j*10-32,-20+abs(j-3)*3)
			poly([a-Vector2(6,0),a-Vector2(4,13),a+Vector2(7,0)],belly)
			oval(a,9,7,shade)
			oval(a-Vector2(1,3),7,4,light)
			draw_circle(a+Vector2(0,11),4,shade)
	if flying:
		var elbow=Vector2(-14,flap-10)
		var tip=Vector2(-form[9]*1.17+sin(clock*9)*10,flap+7+sin(clock*9-1.)*18)
		var wrist=Vector2(-25,13)
		var web=tip.lerp(wrist,.54)+Vector2(0,4)
		# Follow the moving wing tip so the trailing edge cannot cross the elbow.
		poly([Vector2(12,1),elbow,wrist],base)
		poly([elbow,tip,web],base)
		poly([elbow,web,wrist],base)
		for j in 3: draw_line(elbow,tip.lerp(Vector2(-25,13),.24+j*.26),shade,2,true)
		limb(Vector2(12,1),elbow,3,light)
		limb(elbow,tip,2,light)
		if form[1]=="bird" or feature=="moon":
			for j in 8:
				var quill=tip.lerp(wrist,j*.115)
				spear(quill,quill+Vector2(-13,15+sin(j*.45)*9),6,light if j%2 else base)
		if feature=="shard": crystal(elbow,10,MINT)
	elif not heavy:
		var elbow=Vector2(18+act*6,11+step*2)
		var wrist=elbow+Vector2(10+act*15,-3+5*step-6*wind)
		if feature in ["tiny","horns"]: wrist=elbow+Vector2(5,-3+act*5)
		limb(Vector2(12,1),elbow,4,shade)
		limb(elbow,wrist,3,light)
		for j in 2: draw_arc(wrist+Vector2(j*4,5),6,-1.7,.45,8,WHITE,2,true)
		if act>.28 and species in [5,13,18]:
			for j in 3: draw_arc(wrist-Vector2(5,9),28+j*6,-.9,.9,18,Color(WHITE,act),2,true)
	if i==5:
		for j in 6:
			limb(Vector2(-44+j*4,0),Vector2(-77+j*6,7+j*2),3,shade)
			limb(Vector2(17+j*2,8),Vector2(4+j*4,23+act*5),2,light)
		poly([Vector2(5,31),Vector2(17,21),Vector2(14,32)],WHITE)
	if i==6:
		for j in 8:
			var x=j*11-46
			var h1=13+20*sin(j*PI/8.)+(11 if feature=="lamp" and j%2 else 0)
			var b=Vector2(x,-19+absf(x)*.28)
			poly([b-Vector2(7,0),b-Vector2(11,h1*.5),b-Vector2(6,h1),b+Vector2(7,-h1*.5),b+Vector2(5,0)],Color("e78044"))
			limb(b,b-Vector2(5,h1*.8),1,GOLD)
			if feature=="lamp": star(b-Vector2(6,h1),6,MINT)
		for j in 3:
			var root=tail+Vector2(5+j*7,1)
			poly([root,root-Vector2(14,21+act*19),root+Vector2(5,1)],WHITE)
	if i==8:
		for j in 11:
			var x=j*6-32
			var q=Vector2(x,-10)
			var high=30+12*sin(j*PI/10.)-absf(x)*.44
			if feature=="fin": high-=j%2*13
			if feature=="hook": high*=.26
			poly([q,q+Vector2(0,-high),q+Vector2(7,-high-1),q+Vector2(7,0)],Color("a33229") if j%2 else Color("ffbc50"))
	var head=Vector2(32+form[4]*.16+shape[2]*.34,-form[5]+sin(t*.6)*2)
	if i==7: head.x+=form[4]*.14
	head+=Vector2(act*9-wind*6+sin(clock*1.25+id)*3,sin(t*.4)*2+act*4+nap*13)
	match form[1]:
		"giant": head.y+=act*25
		"duck": head.y-=act*17
		"hunter": jaw+=act*.55
		"runner": head.x+=act*10
		"bird": head.y+=act*16
		"grazer": head.y+=act*9
	if species in [3,10,11,14]: head+=Vector2(act*9,wind*11-act*7)
	if i==7: head+=Vector2(6*sin(t*.4),-wind*12+act*27)
	if species==17: head=Vector2(form[4],-form[5]+step*4+act*16)
	if species==18: oval(Vector2(-9,-12),31,24,base)
	if i==7:
		head.x+=act*14
		limb(Vector2(16,-5),head,12,base)
		limb(Vector2(26,-5),head+Vector2(7,0),4,belly)
	if i==9:
		head.x+=7
		oval(head,26,23,shade)
		box(head.x-15,head.y-19,47 if feature=="horns" else 54,30,10,base)
		oval(head+Vector2(21,12+act*11),20,7,shade)
	if i==8:
		limb(head,head+Vector2(49,4),7,base)
		limb(head+Vector2(7,6),head+Vector2(49,10+act*17),4,belly)
		draw_circle(head+Vector2(49,0),3,shade)
	limb(Vector2(18,-3),head,11 if not heavy else 15,base)
	if i==7: limb(Vector2(28,-6),head+Vector2(6,0),4,belly)
	if i==3:
		for j in 9:
			var pt=head+Vector2.from_angle(1.7+j*.44)*24
			draw_circle(pt,10,shade)
			draw_circle(pt,6,light)
		oval(head-Vector2(9,4),20,25,base)
	if feature in ["tube","spear"] or (flying and form[1]=="wing" and feature!="antler"):
		var end=head+Vector2(-39,-17 if flying else -22)
		limb(head-Vector2(5,9),end,6,shade)
		limb(head-Vector2(6,12),end-Vector2(0,3),3,GOLD)
	if flying:
		poly([head,head+Vector2(49,4+10*act),head+Vector2(9,12)],Color("e07936"))
		poly([head-Vector2(0,8),head+Vector2(51,1),head+Vector2(8,5)],GOLD)
	else:
		if i in [0,5,8,9]:
			poly([head,head+Vector2(31,4),head+Vector2(29,12+jaw*12),head+Vector2(1,9)],Color("572838"))
			oval(head+Vector2(17,9+jaw*8),12,3,Color("fa8778"))
		oval(head+Vector2(14,9+jaw*11),17,5,shade)
		oval(head+Vector2(16,11+jaw*11),15,4,belly)
		oval(head+Vector2(17,2),18,10,base)
		draw_circle(head+Vector2(28,0),2,shade)
		if i in [0,5,8,9]:
			for m in (6 if i==9 or i==8 else 3): poly([head+Vector2(13+m*5,9),head+Vector2(17+m*5,9),head+Vector2(15+m*5,14)],WHITE)
	oval(head,19,17,base)
	if i==3 and feature in ["three","crown","thorn"]:
		for x in [-10,4,23]:
			var q=head+Vector2(x,-9)
			poly([q-Vector2(5,0),q+Vector2(18,-24 if x<20 else -13),q+Vector2(7,1)],WHITE)
	if species==0:
		for j in 4:
			poly([head+Vector2(-14+j*4,-9),head+Vector2(-25+j*5,-16-j*3+step*2),head+Vector2(-5+j*4,-14)],light)
	if species==5:
		for j in 4: limb(head-Vector2(6+j*3,9),head-Vector2(22+j*4,23-j*4),3,shade)
	match species:
		15:
			limb(head+Vector2(-5,-17),head+Vector2(12,-23),5,Color("d74023"))
			for j in 6: poly([Vector2(-37+j*9,-10),Vector2(-33+j*9,-24),Vector2(-28+j*9,-12)],shade)
		16:
			for j in 5: oval(Vector2(j*13-27,-9),8,9,light)
			limb(head+Vector2(5,-9),head+Vector2(28,-18),3,GOLD)
		17:
			for j in 7: draw_circle(Vector2(-28+j*9,-21),3,GOLD)
		18:
			limb(head,head+Vector2(40,5),7,GOLD)
			limb(Vector2(15,-7),Vector2(38,25),7,shade)
			for j in 3: limb(Vector2(38,22+j*4),Vector2(55,20+j*6),2,WHITE)
		19:
			limb(head+Vector2(9,-3),head+Vector2(48,0),10,base)
			limb(head+Vector2(-17,-18),head+Vector2(39,-11),4,shade)
			for j in 5: limb(Vector2(-33+j*10,-14),Vector2(-21+j*10,3),3,belly)
		10:
			for x in [-12,8]:
				poly([head+Vector2(x,-16),head+Vector2(x-8,-36),head+Vector2(x+10,-16)],WHITE)
		11:
			oval(head-Vector2(3,14),19,15,Color("ebcc8d"))
			oval(head-Vector2(5,20),13,6,WHITE)
		12:
			for j in 2:
				oval(head+Vector2(j*11-6,-20),9,12,Color("ef6047"))
				oval(head+Vector2(j*11-6,-16),7,8,GOLD)
		13:
			limb(Vector2(15,-3),Vector2(34,12),6,base)
			for j in 3: draw_arc(Vector2(32,43+j*5),36,-1.5,-.4+act*.35,12,WHITE,3,true)
		14:
			for j in 6:
				var v=Vector2.from_angle(2.6+j*.42)
				poly([head+v*24-v.orthogonal()*6,head+v*57,head+v*24+v.orthogonal()*6],belly)
	if neon:
		for m in 3: star(Vector2(-21+m*11,-5),4,GOLD)
	classic_marks(id,feature,head,tail,base,shade,light,belly,step,act)
	if id in [49,89]:
		oval(head+Vector2(30,0),14,11,base)
		oval(head+Vector2(36,0),2.6,2,shade)
		limb(head+Vector2(15,-13),head+Vector2(31,-12),2,light)
	if id in [0,5,20,25,45,55,60,65,75,85]:
		for j in 3:
			draw_circle(head+Vector2(13+j*4,4+j%2),1.25,light)
	if id in [40,39,91,98]:
		for j in 5: spear(head+Vector2(-9,-7),head+Vector2(-20-j*4,-18+j*4),4,light)
	if id in [69,70,72,93]:
		for j in 6:
			var root_pos=Vector2(j*7-18,h*.6)
			spear(root_pos,root_pos+Vector2(-6,13+step*2),4,belly)
	for row in 2:
		for j in 5:
			var sc=Vector2(-19+7*j+row*3,-6+row*6)
			if form[1] in ["raptor","wing","bird"]: spear(sc,sc+Vector2(-10,6+step*2),3,light if j%2 else shade)
			else: draw_arc(sc,3.3,.25,2.88,5,Color(light,.74),1.6,true)
	var eye=head+Vector2(6,-4)
	for j in 3:
		var mark=head+Vector2(-12+j*4,4+j%2*2)
		limb(mark,mark+Vector2(-3,4),1.2,shade)
	if nap>.55 or fmod(clock+id*.49,3.8)<.14 and act<.1:
		draw_arc(eye,6,.1,3.,14,INK,2.5,true)
	else:
		draw_circle(eye,8,Color("272329"))
		draw_circle(eye,6.3,Color("ffb73f") if species%3 else MINT)
		eye.x+=1.2*sin(clock*1.4+id)
		oval(eye+Vector2(1.7,0),3,5.6,Color("132129"))
		draw_circle(eye+Vector2(3,-2),1.9,Color.WHITE)
	limb(eye-Vector2(8,10+act*3),eye+Vector2(6,-8),2,shade)
	if king:
		var q=head-Vector2(2,16)
		poly([q-Vector2(14,0),q-Vector2(20,21),q-Vector2(7,12),q-Vector2(0,28),q+Vector2(8,-12),q+Vector2(20,-21),q+Vector2(14,0)],GOLD)
		draw_circle(q-Vector2(0,8),4,Color.TOMATO)
	draw_set_transform(Vector2.ZERO)

func classic_marks(id,feature,head,tail,base,shade,light,belly,step,act):
	var top=head-Vector2(1,13)
	match feature:
		"shoulder","spike":
			for j in 3:
				var q=Vector2(23-j*10,-8)
				spear(q,q+Vector2(-24-j*3,-27+j*7),6,belly)
		"fork","branch","stars":
			for j in 8:
				var q=Vector2(14,-4).lerp(head,.13+j*.094)
				var end=q+Vector2(-28+step*2,-16)
				limb(q,end,2.4,shade)
				if feature=="branch":
					limb(end+Vector2(7,4),end+Vector2(4,-9),2.4,light)
				elif feature=="stars": star(end,5,GOLD)
				else: spear(q,end-Vector2(3,3),3,belly)
		"crest","fan","comb":
			for j in 4:
				var q=top+Vector2(-9+j*5,0)
				limb(q,q+Vector2(-5+step*2,-9-j%3*3),4,GOLD if j%2 else LAVA)
		"nose","thorn":
			spear(head+Vector2(24,-6),head+Vector2(32,-29),6,HORN)
		"boss":
			oval(head+Vector2(20,-8),13,10,belly)
			oval(head+Vector2(19,-11),9,4,WHITE)
		"antler":
			var q=top-Vector2(15,35)
			limb(top,q,4,shade)
			limb(q,q+Vector2(-25,7),3,light)
			limb(q,q-Vector2(6,17),2,light)
		"moon","halo","loop","ram","eclipse":
			var halo=top+Vector2(-6,-13+step*2)
			draw_arc(halo,16,-.6,5.25,28,shade,8,true)
			draw_arc(halo,16,-.6,5.25,28,MINT if id>=80 else GOLD,5,true)
			if feature=="eclipse":
				for j in 6:
					var v=Vector2(-34+j*9,-16)
					crystal(v-Vector2(0,9*sin(j*.6)),8,MINT)
		"geode":
			for j in 7: crystal(Vector2(-31+j*10,-25-8*sin(j*.5)),9,MINT)
		"tusk":
			draw_arc(head+Vector2(34,-3),13,-.7,2.4,14,HORN,5,true)
		"keel":
			spear(head+Vector2(23,7),head+Vector2(18,21+act*8),9,GOLD)
		"beak","hook":
			spear(head+Vector2(28,0),head+Vector2(40,8),7,belly)
		"sickle","four","plume":
			for j in 4:
				spear(tail.lerp(Vector2.ZERO,.25),tail+Vector2(-7,j*6-10),4,light if j%2 else shade)
		"ridge","mane","quill":
			for j in 7:
				var q=Vector2(-31+j*8,-16)
				limb(q,q+Vector2(-6,-6-(j%3)*3),3,light)
	match id:
		1,21,66:
			for j in 5: oval(Vector2(-28+j*11,-10),5,4,light)
		4,13,31,80:
			for side in [-1,1]:
				spear(head+Vector2(15+side*7,8),head+Vector2(20+side*9,17),3,WHITE)
		8,15,30,35,59:
			limb(head-Vector2(4,13),head+Vector2(17,-15),3,light)
		17,79:
			oval(head+Vector2(19,1),15,9,base)
			draw_circle(head+Vector2(25,-1),2,shade)
		24,60:
			oval(head+Vector2(24,7),11,4,GOLD)
		26:
			for j in 4:
				var q=tail.lerp(Vector2.ZERO,.08*j)
				spear(q,q+Vector2(-13,-30+j*4),5,HORN)
		52:
			oval(head+Vector2(20,7),9,7,GOLD)
		65:
			oval(head+Vector2(5,-4),11,12,belly)
		73,93:
			for j in 3: draw_arc(Vector2(33,38+j*4),29,-1.52,-.4+act*.35,12,HORN,3,true)
		84:
			if act>.05:
				for j in 2: draw_arc(head+Vector2(18,1),22+act*21+12*j,-.9,.9,12,MINT,2,true)
		85,98:
			for j in 4: spear(tail+Vector2(8,0),tail+Vector2(-16,j*6-12),5,light)
		89,94:
			draw_arc(head+Vector2(34,-1),14,-.38,2.36,12,WHITE,4,true)
	if id>=80:
		for j in 3: star(Vector2(-22+j*10,-7+step*2),3+j%2,MINT)

func valley(stage):
	var sky=[["d77641","ffe6a5"],["285448","bcc87e"],["702131","ff962d"],["456ea8","e4fcff"],["141b53","307779"]][era_tint%5]
	for i in 64: draw_rect(Rect2(0,i*11,720,12),Color(sky[0]).lerp(Color(sky[1]),i/54.))
	draw_circle(Vector2(544,218),82,Color("ffefaf66"))
	draw_circle(Vector2(544,218),63,WHITE)
	for i in 16:
		var p=Vector2(fmod(i*193+clock*7,850)-65,125+i*57%200)
		if stage==2:
			draw_line(p,p+Vector2(48,-45),Color("ffcc9688"),5)
			star(p,9,GOLD)
		else: oval(p,58,8,Color("fffbd749"))
	for i in 6:
		var x=i*157-44
		var y=250+i*77%159
		poly([Vector2(x-160,546),Vector2(x-29,y),Vector2(x+26,y),Vector2(x+194,546)],Color(["b05835","518777","803b48","7ca8be","62488e"][era_tint%5]))
		poly([Vector2(x-29,y),Vector2(x-84,546),Vector2(x+194,546),Vector2(x+26,y)],Color("173f495a"))
		if era_tint%5 in [2,3]: poly([Vector2(x-29,y),Vector2(x+26,y),Vector2(x+62,y+67),Vector2(x+10,y+25),Vector2(x-20,y+94)],WHITE if era_tint%5==3 else Color("ff7044"))
	for j in 2:
		for i in 16:
			draw_circle(Vector2(i*53,481+54*j+32*sin(i*7.7)),78,Color(["287469","154e49"][j] if not stage else ["683448","42283f"][j]))
	for side in [-1,1]:
		var root=Vector2(360+side*341,190)
		draw_line(root,Vector2(360+side*320,560),INK,32)
		for j in 9:
			var d=Vector2.from_angle(j*.62+.035*sin(clock+j))*155
			poly([root,root+d*.48+d.orthogonal()*.21,root+d+Vector2(0,39),root+d*.56-d.orthogonal()*.12],Color(["14534a","196858","25846a"][j%3]) if not stage else Color("40283b"))
	draw_rect(Rect2(0,560,720,160),Color("16413c") if not stage else Color("392436"))
	oval(Vector2(360,574),422,89,Color("348264") if not stage else Color("813d46"))
	oval(Vector2(360,572),277,59,Color("a99455"))
	oval(Vector2(360,565),237,45,Color("d8b962"))
	for i in 42:
		var p=Vector2(i*117%720,635+i*43%87)
		var d=Vector2(sin(i)*33,-33-i%5*7)
		poly([p-Vector2(10,0),p+d,p+Vector2(14,0)],Color(["245749","347860","133f3e"][i%3]))
const JEWELS=[Color("39e4cc"),Color("ff854e"),Color("b1a1ff")]
const CALLS=["Shell echo","Sun bloom","Herd call"]
const OBSIDIAN=Color("14232a")
const SLATE=Color("33464a")
const COPPER=Color("be7340")
const JADE=Color("238579")
const BONE=Color("ffe7af")
const LAVA=Color("e65b35")
const HONEY=Color("ffb633")

# Faceted basalt with a chipped edge, a light bevel and an inset seam.
func slab(x,y,w,h,tone,cut=12):
	var d=minf(cut,minf(h,w)*.25)
	var rim=PackedVector2Array([Vector2(x,y+d),Vector2(x+d,y),Vector2(x+w-d*1.35,y),Vector2(x+w,y+d),Vector2(x+w,y+h-d*1.2),Vector2(x+w-d,y+h),Vector2(x+d,y+h),Vector2(x,y+h-d),Vector2(x,y+d)])
	var under=PackedVector2Array()
	for q in rim: under.append(q+Vector2(0,5))
	draw_colored_polygon(under,Color("0c191e"))
	draw_colored_polygon(rim,tone)
	draw_polyline(rim,tone.darkened(.48),3,true)
	draw_polyline(rim.slice(0,4),tone.lightened(.36),3,true)
	draw_polyline(rim.slice(4,8),tone.darkened(.38),5,true)
	poly([rim[1],rim[1]+Vector2(d*1.4,1),rim[0]+Vector2(1,d*.4)],tone.lightened(.16))
	poly([rim[5],rim[5]-Vector2(d*1.5,2),rim[4]-Vector2(2,d)],tone.darkened(.24))

func badge(x,y,w,h,tone):
	slab(x,y,w,h,tone,15)
	draw_line(Vector2(x+19,y+6),Vector2(x+w-22,y+6),Color(1,1,1,.22),2,true)
	for sx in [x+10,x+w-10]:
		var a=Vector2(sx,y+h*.5)
		poly([a+Vector2(0,-6),a+Vector2(4,0),a+Vector2(0,6),a-Vector2(4,0)],tone.darkened(.46))

func socket(p,r,tone):
	draw_circle(p+Vector2(0,3),r+3,Color("11191b"))
	draw_circle(p,r+1,tone)
	draw_circle(p,r-3,OBSIDIAN)
	draw_arc(p,r-1,PI,TAU-.4,28,tone.lightened(.45),2,true)
	for j in 3:
		draw_circle(p+Vector2.from_angle(PI*.5+j*TAU/3.)*(r-1),2,BONE)

func crystal(p,r,c):
	var a=p-Vector2(0,r)
	var b=p+Vector2(r*.74,-r*.22)
	var e=p+Vector2(0,r)
	var f=p-Vector2(r*.74,r*.22)
	var mid=p+Vector2(-r*.21,r*.18)
	poly([a,b,mid,f],c)
	poly([b,e,mid],c.darkened(.38))
	poly([e,f,mid],c.lightened(.1))
	poly([a,mid,f],c.lightened(.55))
	draw_polyline(PackedVector2Array([f,a,b,e,f]),c.darkened(.45),1.7,true)

func emblem(i,p,size,angle):
	var tick=clock*2.7+i
	draw_set_transform(p+Vector2(0,sin(tick)*1.8*size),angle*.15,Vector2.ONE*size)
	var z=Vector2.ZERO
	match i:
		0: # Resonating fossil shell
			for r in [31,39]:
				draw_arc(z,r+sin(tick)*3,-1.2,1.2,20,Color("8cf0ed"),3,true)
			oval(Vector2(-6,0),26,29,Color("995536"))
			oval(Vector2(-8,-3),24,26,BONE)
			var line=PackedVector2Array()
			for j in 51:
				var a=j*.235
				var v=Vector2.from_angle(a)
				var q=Vector2(-8,-3)+v*(2+j*.4)
				line.append(q)
				if j>26 and j%3==0: draw_line(q,q+v*5,COPPER,2,true)
			draw_polyline(line,COPPER,4,true)
			crystal(Vector2(-8,-3),7,MINT)
		1: # Sunstone
			for j in 10:
				var v=Vector2.from_angle(j*TAU/10.+clock*.34)
				var q=v.orthogonal()*8
				poly([v*18+q,v*42,v*18-q],LAVA)
				poly([v*19,v*42,v*18-q],GOLD)
			draw_circle(z,22,Color("a24c1d"))
			draw_circle(z,19,GOLD)
			crystal(z,17,Color("ff8024"))
			star(Vector2(-6,-9),5+sin(tick)*3,WHITE)
		2: # Carved horn with bands
			for j in 15:
				var t=j/14.
				var a=Vector2(-32+56*t,19-43*t*t)
				draw_circle(a,4+12*t,Color("855139"))
				draw_circle(a-Vector2(1,2),3+11*t,Color("edc281") if j not in [5,6,10,11] else JADE)
				draw_circle(a-Vector2(1,6),2+t*3,WHITE)
			oval(Vector2(24,-25),18,10,GOLD)
			oval(Vector2(24,-25),13,6,OBSIDIAN)
			for j in 2: draw_arc(Vector2(-27,13),16+j*9+sin(tick)*3,PI,PI+1.5,13,MINT,3,true)
		3: # Curved talons
			for j in 3:
				var a=Vector2(-31+j*19,15-abs(j-1)*7)
				var tip=a+Vector2(22,-43+abs(j-1)*7)
				poly([a-Vector2(6,0),a+Vector2(-3,-21),tip,a+Vector2(9,-17),a+Vector2(9,1)],BONE)
				poly([a-Vector2(6,0),a+Vector2(-3,-21),tip,a+Vector2(2,-19)],WHITE)
				limb(a-Vector2(6,-2),a+Vector2(9,2),4,COPPER)
				limb(a-Vector2(5,-9),a+Vector2(7,9),3,LAVA)
		4: # Prime cut
			limb(Vector2(-28,25),Vector2(26,-22),6,BONE)
			for d in [-1,1]:
				for j in [-1,1]: draw_circle(Vector2(28*d+4*j,-24*d+4*j),7,WHITE)
			oval(z,27,24,Color("762e22"))
			oval(Vector2(-1,-4),26,22,LAVA)
			oval(Vector2(9,-8),19,17,Color("ffd19c"))
			oval(Vector2(9,-8),15,13,Color("ba3930"))
			draw_circle(Vector2(9,-8),5,WHITE)
			draw_arc(z,19,2.,3.55,14,Color("ff9973"),4,true)
		5: # Amber eye
			for j in 8:
				var v=Vector2.from_angle(j*PI/4.)
				draw_line(v*28,v*36,COPPER,3,true)
			crystal(z,33,HONEY)
			oval(z,19,12,Color("702f20"))
			oval(z,15,9,GOLD)
			oval(z,4,10,INK)
			star(Vector2(-6,-6),5+sin(tick)*2,WHITE)
		6:
			for j in 3:
				crystal(Vector2((j-1)*18,abs(j-1)*12),24 if j==1 else 16,[MINT,Color("4fc2ff"),Color("c383de")][j])
			star(Vector2(-8,-15),7+sin(tick)*2,WHITE)
		7:
			for j in 3:
				var a=Vector2(j*10-15,12-j*6)
				poly([a-Vector2(12,5),a+Vector2(31,-35-sin(tick+j)*7),a+Vector2(8,10)],GOLD if j==1 else LAVA)
			draw_circle(Vector2(-9,9),23,LAVA)
			draw_circle(Vector2(-9,9),18,Color("723b36"))
			for j in 4: draw_circle(Vector2(-9,9)+Vector2.from_angle(j*1.7)*11,4,COPPER)
	draw_set_transform(z)
func landscape():
	var biome=[0,1,3,2,5][era_tint%5]
	if not biome: return
	draw_rect(Rect2(0,0,720,704),[Color.TRANSPARENT,Color("335c2780"),Color("bbecff95"),Color("ed481944"),Color("82355177"),Color("061349a8")][biome])
	for i in 30:
		var x=(i*167)%720
		var y=fmod(i*81+clock*35,650)
		match biome:
			1:
				if i<10: limb(Vector2(x,0),Vector2(x+sin(clock+i)*14,130+i*19),4,Color("264833"))
				oval(Vector2(x,535+i%5*21),26,5,Color("548864"))
			2: draw_circle(Vector2(x,y),2+i%4,Color.WHITE)
			3: star(Vector2(x,650-y),6,GOLD)
			4: limb(Vector2(x,y),Vector2(x+30,y-50),2,Color.CORAL)
			5:
				draw_circle(Vector2(x,y),9,Color("65ffe839"))
				star(Vector2(x,y),5,MINT)
func shell(center,angle,pulse,heat,charge,stage,fracture,mutation=0):
	var gem=JEWELS[stage] if not mutation else Color(["ffffff","30fcd0","ff5726","9fdfff","d68eff"][mutation])
	oval(center+Vector2(0,165),128,17,Color("39261d68"))
	draw_set_transform(center,angle,Vector2.ONE*pulse)
	var zero=Vector2.ZERO
	for j in 7: draw_circle(zero,183-j*7,Color(gem,.045))
	for j in 24:
		var a=j*TAU/24-PI/2
		draw_arc(zero,177,a+.025,a+.232,9,GOLD if heat>j/24. else Color("12333778"),6,true)
	if charge>0: draw_arc(zero,164,-PI/2,TAU*charge-PI/2,100,WHITE,9,true)
	if shell_cache!=null:
		draw_texture_rect(shell_cache.get_texture(),Rect2(-144,-168,288,336),false)
	else:
		draw_enamel(mutation,gem)
	for j in 6:
		var growth=clampf(fracture*6.-j,0.,1.)
		if growth<=0: continue
		var a=j*2.4-.55+era_tint*.71
		var pts=PackedVector2Array()
		for q in 7:
			var dir=Vector2.from_angle(a+(.08 if q%2 else -.05))
			var point_crack=dir*Vector2(1.,1.23)*(47+q*10)
			if q>0 and q>growth*6:
				pts.append(pts[-1].lerp(point_crack,growth*6-q+1))
				break
			pts.append(point_crack)
		draw_polyline(pts,Color(1,.51,.06,.24+.11*sin(clock*6)),18,true)
		draw_polyline(pts,Color("512d25"),4+fracture*6,true)
		if fracture>.45 and pts.size()>2: draw_polyline(PackedVector2Array([pts[2],pts[2]+Vector2.from_angle(a+1.1)*27,pts[2]+Vector2.from_angle(a+.8)*39]),Color("693722"),4,true)
		if fracture>.3:
			draw_polyline(pts,Color(gem,.38),12,true)
			draw_polyline(pts,WHITE,3,true)
			star(pts[mini(3,pts.size()-1)],7+3*sin(clock*5+j),gem)
	if mutation:
		for i in 12:
			var v=Vector2.from_angle(i*TAU/12)
			var p=v*Vector2(91,125)+Vector2(0,12)
			if mutation==4: star(p,5+3*sin(clock*4+i),WHITE)
			elif mutation==3:
				for j in 3: limb(p-Vector2.from_angle(j*PI/3)*8,p+Vector2.from_angle(j*PI/3)*8,1,WHITE)
			else: poly([p-v.orthogonal()*7,p+v*17,p+v.orthogonal()*7,p-v*12],gem)
	var core=Vector2(0,4)
	for j in 5: draw_circle(core,64-j*4,[Color("693722"),GOLD,Color("af642c"),WHITE,gem.darkened(.58)][j])
	var spiral=PackedVector2Array()
	for j in 100:
		var v=Vector2.from_angle(j*.134+clock*.12)*(4+j*.38)
		spiral.append(core+v)
		if j>50 and j%5==0: limb(core+v,core+v*.54,1.8,gem.darkened(.12))
	draw_polyline(spiral,gem,6,true)
	star(core,11+sin(clock*4)*2,WHITE)
	oval(Vector2(-45,-91),10,18,Color("ffffffbe"))
	star(Vector2(-59,-66),9,WHITE)
	for i in 6:
		var p=Vector2.from_angle(clock*.27+i*TAU/6)*Vector2(148,162)
		star(p,5+3*sin(clock*3+i),WHITE)
	draw_set_transform(zero)


# Offscreen surfaces retain the original procedurally drawn art. Only refresh
# on palette changes, never read pixels back from the GPU.
var portrait_cache:SubViewport
var shell_cache:SubViewport
const TILE=Vector2i(384,288)
const EGG_SIZE=Vector2i(432,504)
var enamel_key=Vector3i(-1,-1,-1)
var portrait_key=Vector2i(-1,-1)
var cache_neon=false
const PORTRAIT_SCALE=1.36

func cache_surface(dimensions,paint):
	var viewport=SubViewport.new()
	viewport.size=dimensions
	viewport.transparent_bg=true
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(viewport)
	viewport.add_child(paint)
	return viewport

func refresh_art(stage,mutation,era,neon,view_age=-1):
	var key=Vector2i(era if view_age<0 else view_age,int(neon))
	if portrait_key!=key:
		portrait_key=key
		var paint=portrait_cache.get_child(0)
		paint.era_tint=key.x
		paint.cache_neon=neon
		paint.queue_redraw()
		portrait_cache.render_target_update_mode=SubViewport.UPDATE_ONCE
	var shell_key=Vector3i(stage,mutation,era)
	if enamel_key!=shell_key:
		enamel_key=shell_key
		var paint=shell_cache.get_child(0)
		paint.era_tint=era
		paint.enamel_key=shell_key
		paint.queue_redraw()
		shell_cache.render_target_update_mode=SubViewport.UPDATE_ONCE

func paint_portraits():
	clock=.71
	for id in 20:
		dino(id,Vector2(TILE*Vector2i(id%5,int(id/5.)))+Vector2(213,195),PORTRAIT_SCALE,1,0.,false,cache_neon)
func thumbnail(id,p,k,king=false):
	if portrait_cache==null:
		dino(id,p,k,1,0.,king,portrait_key.y==1)
		return
	var unit=k/PORTRAIT_SCALE
	var origin=Vector2(TILE*Vector2i(id%5,int(id/5.)))
	var anchor=p+Vector2(0,sin(clock*2.7+id)*1.25)
	draw_texture_rect_region(portrait_cache.get_texture(),Rect2(anchor-Vector2(213,195)*unit,Vector2(TILE)*unit),Rect2(origin,Vector2(TILE)))
	if king:
		var q=p+Vector2(26,-23)
		poly([q+Vector2(-9,6),q+Vector2(-12,-7),q+Vector2(-4,0),q+Vector2(0,-11),q+Vector2(4,0),q+Vector2(12,-7),q+Vector2(9,6)],GOLD)
		draw_circle(q,2,LAVA)

func paint_enamel():
	draw_set_transform(Vector2(EGG_SIZE)*.5,0.,Vector2(1.5,1.5))
	var mutation=enamel_key.y
	var gem=JEWELS[enamel_key.x] if not mutation else Color(["ffffff","30fcd0","ff5726","9fdfff","d68eff"][mutation])
	draw_enamel(mutation,gem)

func draw_enamel(mutation,gem):
	for j in 17:
		var pts=[]
		for i in 72:
			var a=i*TAU/72
			pts.append(Vector2(cos(a)*(123-j*3.4)*(1.+sin(a)*.19)-j*1.65,sin(a)*(155-j*4.4)-j*2.85))
		var tone=Color("c27b45").lerp(Color("fff3c9"),smoothstep(1,11,j))
		if j<3: tone=[Color("593929"),Color("ffdc87"),Color("9e562f")][j]
		if j>2: tone=tone.lerp(Color(SHELL_TONES[era_tint%5]),.22 if era_tint%5==0 else .49)
		if mutation and j>2: tone=tone.lerp(gem.darkened(.68 if mutation in [2,4] else .03),.73)
		poly(pts,tone)
	for j in 36:
		var v=Vector2.from_angle(j*2.4)*Vector2(88,121)*(.65+.33*sin(j*4.1))
		if v.length()>66: oval(v,2+j%6,2+j%4,Color("9853315a"))
	for d in [-1,1]:
		for j in 3+era_tint%3:
			var p=Vector2((43+j*14)*d,102-j*13+sin(era_tint+j)*6)
			poly([p+Vector2(0,-14),p+Vector2(9,0),p+Vector2(0,13),p-Vector2(9,0)],Color("79472e"))
			star(p,9,gem)


	for d in [-1,1]:
		for j in 3:
			var q=Vector2(d*(53+j*15),-78+j*17)
			match era_tint%5:
				0:
					oval(q,7,10,Color("9d4a2d"))
					oval(q-Vector2(1,2),5,7,Color("f9ce73"))
				1:
					spear(q-Vector2(6*d,9),q+Vector2(7*d,9),6,Color("31704a"))
					draw_line(q,q+Vector2(3*d,-8),MINT,2)
				2:
					poly([q-Vector2(8*d,9),q+Vector2(9*d,3),q+Vector2(3*d,12)],Color("80312a"))
					limb(q,q+Vector2(3*d,5),2,GOLD)
				3:
					for k in 3:
						var ray=Vector2.from_angle(k*PI/3)*9
						draw_line(q-ray,q+ray,WHITE,3)
				4:
					star(q,10,Color("6d3aa5"))
					star(q,6,WHITE)

const SHELL_TONES=["efb44e","68c392","e96941","89dafa","b49afa"]
func cascade(at,h,col,t):
	draw_rect(Rect2(at,Vector2(47,h)),col.darkened(.24))
	for j in 7:
		var b=at+Vector2(3+j*7,0)
		var dy=fmod(t*(92+j*8)+j*57,h)
		draw_line(b,b+Vector2(0,h),col,5)
		draw_line(b+Vector2(0,dy),b+Vector2(0,minf(h,dy+24)),col.lightened(.55),3)
		oval(b+Vector2(0,h+sin(t*5+j)*4),12,6,col.lightened(.42))
func wild(t):
	var age=era_tint%5
	var moss=Color(["84843a","378761","843f38","7aa9c3","446495"][age])
	var water=Color(["80c6b7","65cdc6","ff7437","a9def8","9384f9"][age])
	for j in 4:
		var b=Vector2(fmod(t*11+j*251,1020)-154,146+j%3*36)
		for k in 5: oval(b+Vector2(k*24,-sin(PI*k/4)*14),35,12+k%2*8,Color(1,.95,.82,.22))
	for d in [-1,1]:
		var edge=Vector2(360+d*328,244+24*d)
		poly([edge-Vector2(85,0),edge+Vector2(65,0),edge+Vector2(112,248),edge+Vector2(-98,248)],moss.darkened(.48))
		cascade(edge-Vector2(22,0),228,water,t)
		for k in 6:
			oval(edge+Vector2(k*16-39,237+sin(k*3)*6),16,10,moss.darkened(.25 if k%2 else .5))
		limb(edge-Vector2(76,0),edge+Vector2(68,0),7,moss)
		for j in 6:
			var root=edge+Vector2((j-3)*20,-4)
			var tip=root+Vector2(sin(j+t)*5,-23-j%3*12)
			spear(root,tip,13,moss.lightened(.1*(j%3)))
	for j in 3:
		var b=Vector2(fmod(t*19+j*296+99,850)-65,485+sin(t*4+j)*2)
		var ink=moss.darkened(.6)
		oval(b,27,13,ink)
		spear(b,b-Vector2(64,14+sin(t*3)*6),10,ink)
		var top=b+Vector2(36,-31-j*8)
		limb(b+Vector2(15,0),top,6,ink)
		oval(top,10,6,ink)
		for k in 4: limb(b+Vector2(k*10-15,0),b+Vector2(k*10-15+sin(t*4+k*3)*7,23),4,ink)
	for d in [-1,1]:
		for j in 14:
			var b=Vector2(360+d*(246+j*9),628-j%3*6)
			var tip=b+Vector2(sin(t*2+j*.4)*11-d*(j%4)*15,-24-(j*29)%58)
			spear(b,tip,12,moss.lightened(j%4*.09))
			draw_line(b,tip,moss.darkened(.35),1.6)
func glow_bugs(t):
	var a=.5-.5*cos(t*TAU/180)
	for i in 21:
		var p=Vector2(i*191%720+sin(t+i)*23,220+(i*137)%363+cos(t*.7+i)*27)
		var f=a*(.6+.4*sin(t*3+i))
		draw_circle(p,10,Color(1,.9,.16,.17*f))
		draw_circle(p,3,Color(1,1,.47,f))
func weave(b,front):
	if not front: oval(b,157,31,Color("483026"))
	for j in 26:
		var a=j*PI/25
		var p=b+Vector2(146*cos(a),sin(a)*(25 if front else -29))
		var v=Vector2(26,-13+6*(j%5))
		limb(p-v,p+v,6,Color("492921"))
		limb(p-v,p+v,4,Color(["b16a34","db9553","8b4b2a"][j%3]))
		if j%3==0: spear(p,p+Vector2(39*cos(a),-28),12,Color("79a454"))
		if j%8==2:
			var end=p+Vector2(28,-14)
			limb(p,end,4,WHITE)
			for z in [p,end]:
				for d in [-1,1]: draw_circle(z+Vector2(2,4)*d,4,WHITE)
func crest_icon(j,b,col):
	match j:
		0:
			oval(b+Vector2(0,4),9,6,col)
			for i in 3: oval(b+Vector2(i*9-9,-6+abs(i-1)*3),3,5,col)
		1:
			for i in [-1,1]: limb(b+Vector2(i*10,1),b-Vector2(0,9),2.6,col)
			limb(b-Vector2(0,7),b+Vector2(0,10),3,col)
		2:
			limb(b+Vector2(-8,10),b+Vector2(6,-6),3,col)
			draw_arc(b+Vector2(-9,10),20,-1.7,-.02,12,col,4,true)
		3:
			draw_arc(b,9,0,TAU,20,col,2,true)
			for i in 4: draw_line(b+Vector2.from_angle(i*PI/2)*5,b+Vector2.from_angle(i*PI/2)*14,col,2)
		4:
			for i in [-1,0,1]:
				var z=b+Vector2(11*i,-7+abs(i)*4)
				draw_line(b+Vector2(0,9),z,col,2)
				draw_circle(z,4,col)
			draw_circle(b+Vector2(0,9),4,col)
