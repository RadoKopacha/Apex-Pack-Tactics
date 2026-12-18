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
func point_tip(a,b,w,tone):
	var n=(b-a).normalized().orthogonal()*w
	poly([a+n,b,a-n],tone)

func dino(i,p,k,dir,act=0.,king=false,neon=false,wind=0.):
	var form=Bestiary.form(era_tint,i)
	var gait=form[1]
	var w=form[2]
	var h=form[3]
	var skull=form[6]
	var muzzle=form[7]
	var span=form[9]
	var feature=form[10]
	var winged=form[0]=="F"
	var quad=gait in ["armor","giant","frill","plates"]
	var sweep=gait in ["armor","plates"]
	var wild=era_tint%5==4
	act=clampf(act,0.,1.)
	var t=clock*(4.2 if quad else 6.7)+i*1.93
	var stride=sin(t)
	var sway=sin(t*.53)
	var base=Color(["8eb563","55acbc","cf7551","b39a63"][["H","F","C","O"].find(form[0])])
	if neon: base=evolved(i)
	var shade=base.darkened(.42)
	var deep=shade.darkened(.32)
	var light=base.lightened(.32)
	var ivory=Color("f7dda4")
	var flare=Color("ffba47") if not wild else Color("85f8da")
	var lean=(.26 if winged else (.17 if not sweep else -.26))*act-wind*.16
	draw_set_transform(p+Vector2(0,2*stride+wind*5),dir*lean,Vector2(k*dir,k*(1.+sway*.019)))
	var neck=Vector2(form[4]+act*7,-form[5]+sway*2+wind*7)
	if gait=="frill": neck.y+=act*9
	var tail=Vector2(-form[8]+wind*13,-10+sway*7)
	if sweep: tail.y+=wind*24-act*47
	if winged: tail.y+=stride*8
	if gait=="raptor": tail.y-=10
	var joint=Vector2(-w*.86,1)
	var mid=joint.lerp(tail,.49)+Vector2(0,6)
	limb(joint,mid,h*.42,shade)
	point_tip(mid,tail,h*.44,base)
	if feature in ["club","hammer"]:
		oval(tail,16,11,deep)
		oval(tail-Vector2(0,3),14,9,light)
		if wild:
			for side in [-1,1]: point_tip(tail,tail+Vector2(-7,side*27),9,flare)
	elif feature in ["vane","plume","four","forked","moon"]:
		for side in [-1,1]:
			point_tip(tail.lerp(mid,.55),tail+Vector2(-9,side*(21 if feature=="forked" else 10)),6,light)
	elif gait=="plates" or feature=="spike":
		for j in 4:
			var q=tail.lerp(mid,j*.25)
			point_tip(q,q+Vector2(-12,-19 if j%2 else 16),5,ivory)
	elif feature in ["sail","fin","quill","shard"]:
		for j in 7:
			var q=mid.lerp(tail,j*.13)
			point_tip(q,q+Vector2(-13,-16+j),5,light)
	if winged:
		for side in [-1,1]:
			var wrist=Vector2(side*span*.51,-22-stride*span*.29+act*13)
			var tip=wrist+Vector2(side*span*.53,-span*.39-stride*12+act*28)
			var root_pos=Vector2(side*9,2)
			var tone=shade if side>0 else base
			var edge=tip+Vector2(-side*6,16)
			if absf((wrist-root_pos).cross(edge-root_pos))>1.: poly([root_pos,wrist,edge],tone)
			point_tip(wrist,tip,8,tone)
			limb(root_pos,wrist,4,light)
			if gait=="bird" or feature=="moon":
				for j in 7:
					var f=wrist.lerp(tip,j*.13)
					point_tip(f,f+Vector2(-side*12,32-j*2),6,light if j%2 else shade)
			else:
				limb(wrist,tip,2,ivory)
				point_tip(wrist,wrist+Vector2(side*7,-12),3,ivory)
			var foot=Vector2(-22+side*9,22+stride*3)
			limb(Vector2(-9,3),foot,3,shade)
			if feature=="four": point_tip(foot,foot+Vector2(-33,4),9,light)
	else:
		for leg in (4 if quad else 2):
			var side=1 if leg%2 else -1
			var x=(-w*.57 if leg<2 else w*.6) if quad else -w*.28
			var phase=stride*side*(-1 if leg>=2 else 1)
			var knee=Vector2(x+side*5+(4 if quad else 12),span*.53+7)
			var ankle=Vector2(x+phase*10+side*6,span+12-maxf(0.,phase)*6)
			var r=clampf(h*.36,4,10)
			var tone=shade if side<0 else base
			limb(Vector2(x,0),knee,r*1.27,tone)
			limb(knee,ankle,r*.74,tone)
			limb(ankle,ankle+Vector2(10,0),r*.62,deep)
			if feature=="sickle": draw_arc(ankle+Vector2(12,-7),7,-1.3,1.8,8,ivory,3)
	var origin=Vector2(w*.48,-3)
	var bend=origin.lerp(neck,.55)+Vector2(5,2)
	var girth=clampf(h*.55,6,14)
	limb(origin,bend,girth,base)
	limb(bend,neck,minf(girth,skull*.88),base)
	if feature in ["fork","branch","stars"]:
		for j in 7:
			var q=bend.lerp(neck,j/7.)
			var end=q+Vector2(-21,-15+j*2)
			limb(q,end,2,ivory)
			if feature=="branch": point_tip(end,end+Vector2(5,-11),4,light)
			if feature=="stars": star(end,5,flare)
	if gait=="plates" or feature in ["sail","fin","hump","mane","quill","eclipse"]:
		for j in 9:
			var a=Vector2(-w+j*w*.22,-h*.5)
			var height=(14+sin(j*PI/9.)*(31 if feature=="sail" else 20))
			if feature in ["mane","quill"]: height*=.62
			var b=a+Vector2(-6,-height)
			point_tip(a,b,13 if feature in ["sail","hump"] else 7,shade if j%2 else light)
			if feature=="leaf": oval(b+Vector2(2,7),7,10,base)
			if feature in ["lamp","eclipse"]: crystal(b,6,flare)
	oval(Vector2.ZERO,w,h,deep)
	oval(Vector2(0,-2),w-1,h-1,base)
	oval(Vector2(3,h*.48),w*.73,h*.35,light)
	if gait=="armor":
		for row in 2:
			for j in 6:
				var q=Vector2((j-2.5)*w*.3,-h*.87+abs(j-2.5)*3+row*9)
				oval(q,7,6,shade)
				oval(q-Vector2(0,2),6,4,light)
				if feature=="geode" and not row: crystal(q-Vector2(0,7),8,flare)
				if feature=="spike": point_tip(q,q+Vector2(-9,-16),4,ivory)
	if feature=="shoulder":
		for j in 3: point_tip(Vector2(w*.5,j*5),Vector2(-17+j*4,25+j*5),6,ivory)
	if feature=="ridge":
		for j in 7: oval(Vector2(-w*.72+j*w*.22,-h+abs(j-3)*2),5,5,light)
	if not quad and not winged:
		var arm=8 if feature in ["tiny","horns"] else (32 if feature=="scythe" else 19)
		var hand=Vector2(w*.52+arm*.68+act*arm*.42,arm*.87-act*arm*.9)
		limb(Vector2(w*.46,-2),hand,4,shade)
		for j in (3 if feature=="scythe" else 2):
			var start=hand+Vector2(2,j*4)
			if feature=="scythe": draw_arc(start+Vector2(0,19),21,-1.58,-.16,9,ivory,3)
			else: point_tip(start,start+Vector2(8,-9 if feature=="thumb" else 4),2,ivory)
		if gait=="raptor":
			for j in 5: point_tip(hand,hand+Vector2(-28+j*4,6+j*2),4,light)
	if gait=="frill":
		var fan=neck-Vector2(skull*.7,6)
		oval(fan,skull*1.25,skull*1.57,shade)
		oval(fan,skull,skull*1.33,light)
		for j in 7:
			var ray=Vector2.from_angle(2.1+j*.48)
			var q=fan+ray*skull*1.16
			if feature in ["crown","thorn"]: point_tip(q,q+ray*(17 if wild else 13),5,ivory)
			else: draw_circle(q,3,ivory)
	var jaw=act*10+wind*3+maxf(0.,sway)*2
	var snout=neck+Vector2(muzzle,2)
	var chin=neck+Vector2(muzzle-1,skull*.5+jaw)
	limb(neck+Vector2(0,skull*.48),chin,skull*.32,shade)
	if winged:
		point_tip(neck,snout+Vector2(7,2),skull*.8,ivory)
		if feature=="keel": point_tip(neck+Vector2(16,3),neck+Vector2(12,21),7,ivory)
	else:
		limb(neck,snout,skull*(.43 if feature in ["needle","sail","hook"] else .57),base)
	if form[0]=="C" or feature=="teeth":
		for j in 4:
			var tooth=neck+Vector2(muzzle*(.45+j*.16),skull*.37)
			point_tip(tooth,tooth+Vector2(-1,5),2,ivory)
	oval(neck,skull,skull,base)
	var brow=neck-Vector2(0,skull*.68)
	match feature:
		"three","horns":
			for side in [-1,1]:
				var q=brow+Vector2(side*8,0)
				point_tip(q,q+Vector2(23 if feature=="three" else side*9,-19),6,ivory)
		"boss","dome": oval(brow,skull*.98,skull*.82,ivory)
		"tube","spear":
			limb(brow,brow+Vector2(-35,-16),5,light)
			limb(brow,brow+Vector2(-29,-14),2,shade)
		"antler","forked":
			var stem=brow+Vector2(-12,-27)
			limb(brow,stem,3,light)
			limb(stem,stem+Vector2(-22,5),2,ivory)
			limb(stem,stem+Vector2(-5,-17),2,ivory)
		"twin","fan","crest","comb":
			for j in (2 if feature=="twin" else 1):
				oval(brow+Vector2(j*12-3,-5),6 if feature=="twin" else 12,12,shade)
				oval(brow+Vector2(j*12-3,-6),4 if feature=="twin" else 10,10,light)
		"brow","mane","quill":
			point_tip(brow,brow+Vector2(-14,-9),6,light)
		"halo","loop","ram","eclipse","moon":
			draw_arc(brow-Vector2(5,9),16,0,TAU,22,flare,5)
		"shard","thorn","geode":
			crystal(brow-Vector2(2,7),11,flare)
		"tusk":
			draw_arc(snout+Vector2(8,-6),12,-.9,2.4,14,ivory,4)
	if feature in ["nose","crown","three","thorn"]: point_tip(snout,snout+Vector2(4,-22),5,ivory)
	if feature in ["beak","hook"] or gait=="duck":
		point_tip(snout-Vector2(4,1),snout+Vector2(9,6),6,ivory)
	var eye=neck+Vector2(skull*.3,-skull*.24)
	draw_circle(eye,7 if feature=="owl" else 5,deep)
	if fposmod(clock+i*.31,4.)>.13:
		draw_circle(eye,3.8,flare if wild else ivory)
		draw_circle(eye+Vector2(1,0),2,INK)
	if king:
		var cap=neck-Vector2(0,skull+12)
		limb(cap-Vector2(9,0),cap+Vector2(9,0),3,GOLD)
		for j in [-1,0,1]: point_tip(cap+Vector2(j*7,0),cap+Vector2(j*10,-10),4,GOLD)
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
const TILE=Vector2i(224,160)
const EGG_SIZE=Vector2i(432,504)
var enamel_key=Vector3i(-1,-1,-1)
var portrait_key=Vector2i(-1,-1)
var cache_neon=false
const PORTRAIT_SCALE=.79

func cache_surface(dimensions,paint):
	var viewport=SubViewport.new()
	viewport.size=dimensions
	viewport.transparent_bg=true
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(viewport)
	viewport.add_child(paint)
	return viewport

func refresh_art(stage,mutation,era,neon):
	var key=Vector2i(era,int(neon))
	if portrait_key!=key:
		portrait_key=key
		var paint=portrait_cache.get_child(0)
		paint.era_tint=era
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
		dino(id,Vector2(TILE*Vector2i(id%5,int(id/5.)))+Vector2(128,112),PORTRAIT_SCALE,1,0.,false,cache_neon)
func thumbnail(id,p,k,king=false):
	if portrait_cache==null:
		dino(id,p,k,1,0.,king,portrait_key.y==1)
		return
	var unit=k/PORTRAIT_SCALE
	var origin=Vector2(TILE*Vector2i(id%5,int(id/5.)))
	var anchor=p+Vector2(0,sin(clock*2.7+id)*1.25)
	draw_texture_rect_region(portrait_cache.get_texture(),Rect2(anchor-Vector2(128,112)*unit,Vector2(TILE)*unit),Rect2(origin,Vector2(TILE)))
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
