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
const LINE=Color("302329")
const HORN=Color("fff1bf")
const HIDE=["388984","597cb0","ce5b36","bb843b","7f9745","50486d","539caa","a84b5f"]
const FLASH=["ffb34e","ff8262","ffe399","fbb94a","e3ebac","76d9cb","f8845a","ffe164"]
func spear(a,b,w,tone):
	if a.distance_squared_to(b)<.04: return
	var n=(b-a).normalized().orthogonal()*w
	poly([a+n,b,a-n],tone)
func barb(a,b,w,tone):
	spear(a,b,w+1.25,LINE)
	spear(a,a.lerp(b,.87),w,tone)
func taper(a,b,wa,wb,tone):
	if a.distance_squared_to(b)<.04: return
	var n=(b-a).normalized().orthogonal()
	poly([a+n*wa,b+n*wb,b-n*wb,a-n*wa],tone)
func shaft(a,b,wa,wb,tone):
	taper(a,b,wa+1.2,wb+1.2,LINE)
	taper(a,b,wa,wb,tone)
	draw_circle(a,wa,tone)
	draw_circle(b,wb,tone)
func field_leg(hip,floor_y,phase,side,quad,r,tone,gait,feature):
	var ankle=Vector2(hip.x+phase*8+side*10,floor_y-maxf(0.,phase)*6)
	var knee=hip+Vector2((5 if quad else 12)+phase*3,(floor_y-hip.y)*.45)
	var heel=ankle+Vector2(-4 if quad else -10,-11)
	shaft(hip,knee,r*1.52,r*.87,tone)
	shaft(knee,heel,r*.85,r*.62,tone.darkened(.09))
	shaft(heel,ankle,r*.61,r*.51,tone)
	oval(ankle+Vector2(3,0),r+4,4.6,LINE)
	oval(ankle+Vector2(3,-1),r+3,3.4,tone)
	for m in 3:
		var q=ankle+Vector2(2+m*3,0)
		spear(q,q+Vector2(4,4),2,HORN)
	if gait=="raptor":
		draw_arc(ankle+Vector2(10,-4),6,-1.7,1.35,7,LINE,3)
		if feature=="sickle": draw_arc(ankle+Vector2(10,-4),5,-1.55,1.3,7,HORN,1.6)

func flight_span(span,side,beat,act,bird,feature,tone,flash):
	var joint=Vector2(side*span*.43,-23-span*.3*beat+act*11)
	var outer=joint+Vector2(side*span*.71,-span*.34-15*beat+act*21)
	var root_pos=Vector2(side*4,2)
	var trailing=Vector2(side*span*.53,joint.y+span*.43)
	var elbow=joint.lerp(outer,.52)+Vector2(0,span*.24)
	poly([root_pos,joint,trailing],tone)
	poly([joint,elbow,trailing],tone)
	poly([joint,outer,elbow],tone)
	if bird or feature in ["moon","shard"]:
		for j in 10:
			var start=joint.lerp(outer,j*.096)
			var tip=start+Vector2(side*(j*2-7),span*(.61-j*.038))
			barb(start,tip,span*.095,tone.lightened(.03*j))
			if j%2==0: spear(start.lerp(tip,.52),start.lerp(tip,.86),2.6,flash)
	else:
		for j in 4:
			var d=trailing.lerp(elbow,j*.33)
			draw_line(joint,d,tone.darkened(.37),1.6,true)
		spear(joint.lerp(outer,.19),elbow,4,flash)
		barb(joint,joint+Vector2(side*5,-11),3,HORN)
	limb(root_pos,joint,4,LINE)
	limb(root_pos,joint,2.7,tone.lightened(.22))
	limb(joint,outer,2,LINE)
	draw_line(joint,outer,flash,1.4,true)

func field_tail(w,h,tail,feature,gait,shade,base,belly,sway):
	var start=Vector2(-w*.54,-2)
	var bend=start.lerp(tail,.38)+Vector2(0,-2)
	var end=tail.lerp(bend,.43)+Vector2(0,4+sway*3)
	var thick=h*.65
	if gait in ["wing","bird"]: thick=4.5
	if feature in ["sail","fin"]: thick=h*.92
	for coat in [1.35,0.]:
		var color=LINE if coat else base
		taper(start,bend,thick+coat,thick*.68+coat,color)
		taper(bend,end,thick*.68+coat,thick*.31+coat,color)
		taper(end,tail,thick*.31+coat,.65+coat,color)
		draw_circle(bend,thick*.68+coat,color)
		draw_circle(end,thick*.31+coat,color)
	draw_line(bend+Vector2(0,thick*.37),end+Vector2(0,thick*.17),belly,2,true)
	for j in 3:
		var q=bend.lerp(end,.13+j*.31)
		var r=thick*(.48-j*.1)
		spear(q-Vector2(0,r),q+Vector2(-2,r),3,shade)
	if feature in ["club","hammer"]:
		oval(tail,17,11,LINE)
		oval(tail,15,9,shade)
		oval(tail-Vector2(0,3),13,5,base)
		for j in [-1,1]:
			oval(tail+Vector2(j*7,-3),4,3,belly)
			if feature=="hammer": barb(tail,tail+Vector2(-7,j*26),9,MINT)
	elif feature in ["vane","plume","four","forked","moon","shard"] or gait=="bird":
		var fan=23 if feature in ["forked","plume"] else 12
		for j in range(-2,3):
			if feature=="forked" and abs(j)<2: continue
			barb(end,tail+Vector2(-7+abs(j)*3,fan*j*.5),5,base if j%2 else shade)
	elif gait=="plates" or feature=="spike":
		for j in 4:
			var q=tail.lerp(end,j*.23)
			barb(q,q+Vector2(-13,-21 if j%2 else 16),4,HORN)
	elif feature in ["sail","fin","quill"]:
		for j in 6:
			var q=end.lerp(tail,j*.15)
			spear(q,q+Vector2(-11,-17+j*2),5,shade)
	elif feature=="whip":
		draw_line(tail,tail+Vector2(-9,-7+sway*4),LINE,1.7,true)

func dorsal(w,h,feature,gait,shade,base,flash):
	if gait=="plates":
		for j in 9:
			var q=Vector2(-w*1.26+j*w*.24,-h*.54+abs(j-5)*1.8)
			var height=15+sin(j*.37)*25
			if feature=="shoulder" or feature=="spike":
				barb(q,q+Vector2(-21+j*2,-height),7,HORN)
			else:
				var tip=q+Vector2(-11+j*2,-height)
				var points=PackedVector2Array([q-Vector2(5,0),q.lerp(tip,.66)-Vector2(8,0),tip,q.lerp(tip,.7)+Vector2(7,0),q+Vector2(5,0)])
				draw_colored_polygon(points,flash)
				draw_polyline(points,LINE,2,true)
				spear(q,tip,4,shade)
				if feature=="lamp": crystal(tip,6,MINT)
	if feature in ["sail","fin","hump","mane","quill","eclipse"]:
		var prev=Vector2(-w*1.25,-3)
		for j in 12:
			var at=Vector2(-w*1.14+j*w*.194,-h*.5)
			var top=at+Vector2(-5,-8-sin(j*PI/12.)*(45 if feature in ["sail","eclipse"] else 28))
			if feature=="fin": top.y-=absf(6-j)*1.3+8*(j%2)
			if feature=="eclipse": top.y+=j%2*13
			if feature in ["mane","quill"]:
				barb(at,at+Vector2(-14,-13-abs(j-5)*1.6),5,shade)
			elif j:
				var end=Vector2(prev.x,0)
				poly([end,prev,top,Vector2(top.x,0)],flash if feature!="hump" else base)
				draw_line(prev,top,LINE,3,true)
				spear(top,at,2.5,shade)
				if feature=="eclipse" and j%2: crystal(top,6,MINT)
			prev=top

func skull_study(p,r,m,gait,feature,act,base,shade,flash,belly,wild,specimen):
	var carn=gait in ["hunter","raptor"]
	var wing=gait=="wing"
	var mask=gait in ["frill","armor","plates"]
	var jaw=act*(14 if carn else 6)+ (3 if carn else 0)
	if carn: m+=r*.55
	elif mask: m+=r*.37
	else: m+=r*.24
	var nose=p+Vector2(m,1)
	var brow=p-Vector2(0,r*.78)
	if gait=="frill":
		var hub=p-Vector2(r*.74,5)
		oval(hub,r*1.14,r*1.5,LINE)
		oval(hub,r*1.04,r*1.4,flash)
		oval(hub,r*.91,r*1.22,shade)
		for j in 9:
			var ray=Vector2.from_angle(2.12+j*.375)
			var q=hub+ray*Vector2(r,r*1.36)
			if feature in ["crown","thorn"]: barb(q,q+ray*(19 if wild else 14),5,HORN)
			else: draw_circle(q,2.4,HORN)
			oval(hub+ray*r*.76,3,4,flash)
	if feature in ["tube","spear"]:
		var tip=brow+Vector2(-39,-17 if feature=="tube" else -9)
		shaft(brow,tip,8,2 if feature=="spear" else 4,shade)
		draw_line(brow,tip,flash,3,true)
	elif feature=="antler":
		var branch=brow+Vector2(-14,-29)
		limb(brow,branch,3,shade)
		limb(branch,branch+Vector2(-25,7),2,shade)
		limb(branch,branch+Vector2(-9,-16),2,shade)
	elif feature in ["halo","loop","ram","eclipse","moon"]:
		var center=brow+Vector2(-7,-9)
		draw_arc(center,15,-.4,TAU-.75,26,LINE,8,true)
		draw_arc(center,15,-.4,TAU-.75,26,flash,5,true)
		if feature=="ram": draw_arc(center,9,PI*.3,TAU,19,HORN,4,true)
	if feature in ["twin","fan","crest","comb"]:
		for j in (2 if feature=="twin" else 1):
			var q=brow+Vector2(j*12-3,-4)
			var width=6 if feature=="twin" else 11
			oval(q,width+1,13,LINE)
			oval(q,width,11,flash)
			spear(q+Vector2(2,7),q-Vector2(2,9),4,shade)
	var slim=feature in ["needle","sail","hook","fin"] or gait in ["duck","runner","bird"]
	var lip=r*(.38 if slim else .58)
	var jaw_tip=nose+Vector2(-2,lip*.79+jaw)
	var chin=p+Vector2(1,r*.55)
	if carn:
		poly([p+Vector2(0,2),nose+Vector2(-1,1),jaw_tip,chin],Color("692537"))
		spear(chin,jaw_tip,3.8,Color("d86554"))
	shaft(chin,jaw_tip,r*.38,2 if wing else lip*.39,shade)
	draw_line(chin+Vector2(0,3),jaw_tip+Vector2(0,1),belly,2.4,true)
	if wing:
		barb(p,nose+Vector2(8,3),r*.84,HORN)
		if feature=="keel": barb(p+Vector2(15,3),p+Vector2(15,22),8,flash)
	else:
		var top=p+Vector2(minf(r*.61,m*.3),-r*.66)
		var upper=PackedVector2Array([p-Vector2(3,0),top,nose-Vector2(6,lip),nose+Vector2(1,-lip*.54),nose+Vector2(1,lip*.56),nose+Vector2(-3,lip*.84),p+Vector2(0,lip*.9)])
		draw_colored_polygon(upper,base)
		draw_polyline(upper,LINE,1.9,true)
		draw_line(top,nose-Vector2(4,lip*.71),base.lightened(.32),1.8,true)
		if carn or feature=="tusk":
			for j in 5:
				var q=p+Vector2(m*(.41+j*.122),lip*.74)
				spear(q,q+Vector2(-1,4+j%2*2),1.7,HORN)
		if gait=="duck" or feature in ["beak","hook"] or mask:
			barb(nose-Vector2(3,1),nose+Vector2(9,5),lip*.84,shade if gait=="duck" else HORN)
		draw_circle(nose-Vector2(4,lip*.38),1.7,LINE)
	if feature=="teeth":
		for j in 4:
			var q=p+Vector2(m*(.38+j*.15),4)
			spear(q,q+Vector2(1,5),1.5,HORN)
	var outline=PackedVector2Array()
	var skull_points=[Vector2(-.86,.19),Vector2(-.68,-.58),Vector2(-.24,-.91),Vector2(.37,-.84),Vector2(.79,-.56),Vector2(.66,.27),Vector2(.21,.64),Vector2(-.38,.54)]
	if carn:
		skull_points=[Vector2(-.91,.16),Vector2(-.72,-.63),Vector2(-.37,-.85),Vector2(.4,-.78),Vector2(.82,-.5),Vector2(.58,.34),Vector2(.04,.77),Vector2(-.61,.53)]
	if mask:
		skull_points=[Vector2(-.78,.13),Vector2(-.66,-.42),Vector2(-.2,-.71),Vector2(.43,-.65),Vector2(.89,-.34),Vector2(.67,.47),Vector2(.32,.68),Vector2(-.59,.48)]
	for v in skull_points: outline.append(p+v*r)
	draw_colored_polygon(outline,base)
	for j in [0,1,2,3,5,6,7]:
		draw_line(outline[j],outline[(j+1)%8],LINE,1.3,true)
	poly([outline[0],p+Vector2(.36*r,.12*r),outline[6],outline[7]],shade)
	poly([outline[1],outline[2],outline[3],p+Vector2(-r*.36,-r*.45)],base.lightened(.3))
	if not wing:
		draw_line(p+Vector2(.48*r,.36*r),nose+Vector2(-1,lip*.66),LINE,1.4,true)
		if m>r*1.35:
			poly([p+Vector2(.65*r,-.32*r),nose-Vector2(7,lip*.41),p+Vector2(r*.74,.08*r)],shade)
			draw_circle(nose-Vector2(4,lip*.38),1.6,LINE)
	for j in 3:
		draw_line(p+Vector2(-r*.63+j*3,r*.11),p+Vector2(-r*.52+j*3,r*.33),base.lightened(.23),1,true)
	if feature in ["three","horns"]:
		for side in [-1,1]:
			var q=brow+Vector2(side*7,1)
			barb(q,q+Vector2(27 if feature=="three" else side*10,-19),5,HORN)
	if feature in ["nose","crown","three","thorn"]: barb(nose-Vector2(4,3),nose+Vector2(5,-23),5,HORN)
	if specimen in [40,45,55,65,69,70,75,85]:
		for tuft in 4:
			spear(p+Vector2(-r*.36,-r*.52+tuft*3),p+Vector2(-r-10+tuft*2,-r+tuft*3),3,flash)
	if feature in ["boss","dome"]:
		oval(brow,r,10,LINE)
		oval(brow,r-1,9,HORN)
		oval(brow-Vector2(2,4),r*.52,3,Color.WHITE)
	if specimen==27:
		oval(brow,7,5,base)
		draw_circle(brow+Vector2(2,-2),1.6,LINE)
	if (feature in ["brow","mane","quill"] and specimen!=27) or specimen==35:
		barb(brow,brow+Vector2(-14,-9),6,flash)
	if feature in ["shard","thorn","geode"]: crystal(brow-Vector2(2,8),10,MINT)
	if feature=="tusk": draw_arc(nose+Vector2(9,-3),13,-.7,2.4,12,HORN,5,true)
	var eye=p+Vector2(r*.16,-r*.25)
	var size=6 if feature=="owl" else clampf(r*.23,2.7,4.7)
	draw_circle(eye,size+1,LINE)
	if fposmod(clock+specimen*.31,4.)>.12:
		draw_circle(eye,size-.7,MINT if wild else GOLD)
		oval(eye+Vector2(.7,0),size*.42,size*.74,LINE)
		draw_circle(eye+Vector2(1,-1.6),1.1,Color.WHITE)
	if carn: draw_line(eye-Vector2(size+2,size+1),eye+Vector2(size+2,-size*.42),LINE,2.6,true)

func dino(i,p,k,dir,act=0.,king=false,neon=false,wind=0.):
	var id=Bestiary.model(era_tint,i)
	var form=Bestiary.FORMS[id]
	var study=Bestiary.STUDIES[id]
	var gait=form[1]
	var w=form[2]
	var h=form[3]
	var span=form[9]
	var feature=form[10]
	var winged=form[0]=="F"
	var quad=gait in ["armor","giant","frill","plates"]
	var wild=era_tint%5==4
	var sweep=gait in ["armor","plates"]
	act=clampf(act,0.,1.)
	var t=clock*(4.2 if quad else 6.7)+i*1.93
	var stride=sin(t)
	var sway=sin(t*.53)
	var base=Color(HIDE[study[3]])
	if neon: base=base.lerp(evolved(i),.52)
	var shade=base.darkened(.44)
	var light=base.lightened(.32)
	var belly=Color("f9d99a").lerp(light,.25)
	var flash=Color(FLASH[study[3]])
	if wild: flash=flash.lerp(MINT,.54)
	var lean=(.26 if winged else (.15 if not sweep else -.23))*act-wind*.16
	k*=Bestiary.scale_for(era_tint,i)
	draw_set_transform(p+Vector2(0,1.3*stride+wind*5),dir*lean,Vector2(k*dir,k*(1.+sway*.018)))
	var neck=Vector2(form[4]+study[2]*.74+act*8,-form[5]+sway*2+wind*6)
	if gait=="frill": neck.y+=act*9
	var tail=Vector2(-form[8]+wind*13,-study[1]+sway*7)
	if sweep: tail.y+=wind*24-act*44
	if winged: tail.y+=stride*8
	if gait=="raptor": tail.y-=9
	if not winged: span+=10 if quad else 13
	var hip=Vector2(-w*.36,2)
	var radius=clampf(h*.316,3.7,9)
	if winged:
		flight_span(span,1,stride,act,gait=="bird",feature,shade,flash)
		for side in [-1,1]:
			var foot=Vector2(-22+side*9,20+stride*3)
			shaft(Vector2(-9,3),foot,3,1.6,shade)
			draw_arc(foot,4,.2,2.4,6,LINE,2)
			if feature=="four": barb(foot,foot+Vector2(-33,4),9,light)
	else:
		field_leg(hip+Vector2(-5,0),span+12,-stride,-1,quad,radius,shade,gait,feature)
		if quad: field_leg(Vector2(w*.59,1),span+12,stride,-1,true,radius*.9,shade,gait,feature)
	field_tail(w,h,tail,feature,gait,shade,base,belly,sway)
	dorsal(w,h,feature,gait,shade,base,flash)
	var origin=Vector2(w*.44,-3)
	if gait=="giant": neck.x+=7
	var bend=origin.lerp(neck,.55)+Vector2(2,2)
	if gait=="giant": bend+=Vector2(-8 if id in [27,77,87] else 5,1)
	var girth=clampf(h*.6,6,16)
	if gait=="giant": girth=h*.48
	shaft(origin,bend,girth*1.32,girth,base)
	shaft(bend,neck,girth,minf(girth,form[6]*.79),base)
	if gait=="giant":
		for j in 6:
			var spot=bend.lerp(neck,.14*j)
			spear(spot+Vector2(-girth*.55,0),spot+Vector2(-girth*.26,5),2,shade)
	var edge=(neck-bend).normalized().orthogonal()
	taper(bend+edge*girth*.68,neck+edge*form[6]*.42,girth*.24,1.5,belly)
	if feature in ["fork","branch","stars"]:
		for j in 8:
			var q=origin.lerp(neck,.14+j*.092)
			var tip=q+Vector2(-26,-15+j*2)
			barb(q,tip,3,HORN)
			if feature=="branch": spear(tip,tip+Vector2(5,-11),4,light)
			if feature=="stars": star(tip,5,flash)
	oval(Vector2.ZERO,w+1,h+1,LINE)
	oval(Vector2.ZERO,w,h,base)
	oval(Vector2(1,h*.36),w*.83,h*.59,belly)
	oval(Vector2(-2,-h*.23),w*.87,h*.74,base)
	for j in 6:
		var q=Vector2((-2.5+j)*w*.26,-h*.88+abs(j-2.5)*h*.104)
		match study[4]:
			0: oval(q+Vector2(0,5),4,5,shade)
			1: spear(q,q+Vector2(-5,h*.84+j%2*4),4,shade)
			2: barb(q,q+Vector2(-6,-5-j%3*3),3,flash)
			3: spear(q,q+Vector2(4,h*.8),4,shade)
			4: oval(q+Vector2(0,4),3,4,flash)
			5: spear(q,q+Vector2(-10,-j%3*3),4,light)
			6: oval(q+Vector2(0,4),5,4,shade)
		if j%2==0: draw_circle(q+Vector2(2,8),1.6,flash)
	if id in [69,70,72,93,98]:
		for j in 9:
			var fringe=Vector2((j-4)*w*.17,h*.65-abs(j-4)*2)
			spear(fringe,fringe+Vector2(-7,10+sin(j)*4),4,belly)
	if id in [11,25,45,55,72,85]:
		for j in 5:
			var plume=tail.lerp(Vector2.ZERO,.04*j)
			barb(plume,plume+Vector2(-15,8-j*4),3,flash)
	if gait=="armor":
		for row in 2:
			for j in 6:
				var q=Vector2((j-2.5)*w*.3,-h*.87+abs(j-2.5)*3+row*9)
				oval(q,7,6,shade)
				oval(q-Vector2(0,2),6,4,light)
				if feature=="geode" and not row: crystal(q-Vector2(0,7),8,flash)
				if feature=="spike": barb(q,q+Vector2(-9,-16),4,HORN)
	if feature=="ridge":
		for j in 7: oval(Vector2(-w*.72+j*w*.22,-h+abs(j-3)*2),4,4,light)
	if winged:
		flight_span(span,-1,stride,act,gait=="bird",feature,base,flash)
	else:
		field_leg(hip,span+12,stride,1,quad,radius,base,gait,feature)
		oval(hip,radius*1.39,radius*1.44,base)
		spear(hip-Vector2(2,radius),hip+Vector2(2,3),3,light)
		if quad:
			field_leg(Vector2(w*.53,3),span+12,-stride,1,true,radius*.95,base,gait,feature)
		else:
			var arm=8 if feature in ["tiny","horns"] else (32 if feature=="scythe" else 19)
			var hand=Vector2(w*.52+arm*.68+act*arm*.42,arm*.87-act*arm*.9)
			var elbow=Vector2(w*.4,arm*.52)
			shaft(Vector2(w*.54,-3),elbow,4.6,3.8,base)
			shaft(elbow,hand,3.8,2.3,light)
			for j in (3 if feature=="scythe" else 2):
				var start=hand+Vector2(2,j*4)
				if feature=="scythe":
					draw_arc(start+Vector2(0,19),21,-1.58,-.16,9,LINE,4.2,true)
					draw_arc(start+Vector2(0,19),21,-1.58,-.16,9,HORN,2.4,true)
				else: barb(start,start+Vector2(8,-9 if feature=="thumb" else 4),1.4,HORN)
			if gait=="raptor":
				for j in 5: spear(hand,hand+Vector2(-28+j*4,6+j*2),4,light)
	for l in 7:
		var dot_pos=Vector2(-w*.32+l*w*.14,-h*.18+sin(l*1.5)*2)
		draw_circle(dot_pos,1.1+l%2*.5,light)
		draw_line(dot_pos+Vector2(-1,4),dot_pos+Vector2(-3,6),shade,1,true)
	if feature=="shoulder":
		for j in 3: barb(Vector2(w*.5,j*5),Vector2(-17+j*4,25+j*5),5,HORN)
	skull_study(neck,form[6],form[7],gait,feature,act,base,shade,flash,belly,wild,id)
	if king:
		var cap=neck-Vector2(0,form[6]+16)
		limb(cap-Vector2(9,0),cap+Vector2(9,0),3,GOLD)
		for j in [-1,0,1]: spear(cap+Vector2(j*7,0),cap+Vector2(j*10,-10),4,GOLD)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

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
	for j in mini(6,ceili(fracture*6)):
		var a=j*2.4-.55+era_tint*.71
		var pts=PackedVector2Array()
		for q in mini(6,3+int(fracture*5)):
			var dir=Vector2.from_angle(a+(.08 if q%2 else -.05))
			pts.append(dir*Vector2(1.,1.23)*(52+q*12))
		draw_polyline(pts,Color("512d25"),4+fracture*6,true)
		if fracture>.45: draw_polyline(PackedVector2Array([pts[2],pts[2]+Vector2.from_angle(a+1.1)*27,pts[2]+Vector2.from_angle(a+.8)*39]),Color("693722"),4,true)
		if fracture>.3:
			draw_polyline(pts,Color(gem,.38),12,true)
			draw_polyline(pts,WHITE,3,true)
			star(pts[3],7+3*sin(clock*5+j),gem)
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
