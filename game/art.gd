extends Node2D
const INK=Color("30251e")
const WHITE=Color("fff6d8")
const GOLD=Color("ffd060")
const MINT=Color("71ebaf")
const SKIN=["77cc65","ef9252","68cce1","b599ec","f5746a"]
var font=SystemFont.new()
var clock=0.
func box(x,y,w,h,r,c):
	var b=StyleBoxFlat.new()
	b.bg_color=c
	b.set_corner_radius_all(r)
	draw_style_box(b,Rect2(x,y,w,h))
func label(x,y,s,n,c=WHITE,w=0):
	var face=PEN if n>=25 else font
	if w>0:
		while n>12 and face.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w-4: n-=1
	draw_string(face,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT,w if w else -1,n,c)
func oval(p,w,h,c):
	var points=PackedVector2Array()
	for i in 24: points.append(p+Vector2(w,h)*Vector2.from_angle(i*TAU/24))
	draw_colored_polygon(points,c)
func poly(a,c):
	draw_colored_polygon(PackedVector2Array(a),c)
func star(p,r,c):
	var a=[]
	for i in 8: a.append(p+Vector2.from_angle(i*PI/4)*r*(.3 if i%2 else 1.))
	poly(a,c)
func limb(a,b,r,c):
	draw_line(a,b,c,r*2,true)
	draw_circle(a,r,c)
	draw_circle(b,r,c)
var era_tint=0
func evolved(i):
	var dye=Color(["94df38","ff9255","44e6ec","c6a6ff","ff689b","00cea1","cbdf5c","66aaff","ffbb34","e85737","ff576e","f6db86","4fde78","9593fa","ed8af2","ffba55","7297ff","c5df5a","57e4b7","dd609f"][i])
	return Color.from_hsv(fposmod(dye.h+maxi(0,era_tint-1)*.067,1.),dye.s,dye.v)
func dino(i,p,k,dir,act=0.,king=false,neon=false,wind=0.):
	var species=i
	if i>=10: i=[9,0,5,4,3,5,1,7,4,9][i-10]
	var base=Color(["70c963","db7948","41bcdc","a081d1","f16b52","50b4ae","85ad5d","76acd2","df8651","b85849","cc643a","bf9a5c","69a769","649bb9","c276a5","ed9a36","596eb2","94bf52","239f8e","a84376"][species]) if not neon else evolved(species)
	if neon: base=base.lightened(.08)
	elif era_tint>0: base=evolved(species)
	var shade=base.darkened(.42)
	var light=base.lightened(.32)
	var belly=Color("ffe3a1")
	var t=clock*8+p.x*.018
	var step=sin(t+act*PI)
	var breath=sin(clock*2.7+species)*.025
	var heavy=i in [1,3,6,7]
	var flying=i==2
	var tilt=[-.34,.06,.22,-.13,-.39,-.56,.18,-.12,.24,.31][i]*act+wind*.18
	draw_set_transform(p+Vector2(0,wind*8+step*1.6),dir*tilt,Vector2(k*dir*(1.-breath*.4),k*(1.+breath-wind*.14+act*.055)))
	var tail=Vector2(-74,-7+step*6+sin(clock*3+species)*5)
	if species==17: tail=Vector2(-124,-22+step*14-32*act)
	if i==1:
		tail=Vector2(-69+wind*39-act*12,-6-54*act+wind*26)
		limb(Vector2(-26,0),tail,6,shade)
		for j in 4: draw_circle(tail.lerp(Vector2(-26,0),j*.19),7,base)
		oval(tail,17,14,shade)
		oval(tail-Vector2(2,4),16,10,base)
		oval(tail-Vector2(6,7),7,4,light)
		if act>.18: draw_arc(Vector2(-20,0),75,PI+.05,PI+.88,16,GOLD,3,true)
	elif not flying:
		poly([Vector2(-13,-16),Vector2(-44,-6),tail,Vector2(-44,6),Vector2(-14,15)],base)
		poly([tail,Vector2(-39,1),Vector2(-20,8),Vector2(-16,14),Vector2(-45,6)],shade)
	var flap=sin(clock*10)*33-26-act*25
	if flying:
		poly([Vector2(-18,8),Vector2(-68,flap),Vector2(-16,flap-18),Vector2(16,0)],shade)
	else:
		for side in [-1,1]:
			for j in (2 if heavy else 1):
				var x=(-20 if j==0 else 21) if heavy else -9
				var hip=Vector2(x+side*5,6)
				var s=step*side*(1 if j else -1)
				var knee=hip+Vector2(6+s*6,11)
				var foot=hip+Vector2(-2+s*11,25-maxf(0,s)*7)
				var col=shade if side==-1 else base
				limb(hip,knee,8,col)
				var heel=knee.lerp(foot,.65)+Vector2(-6,0)
				limb(knee,heel,5,col)
				limb(heel,foot,3.8,col)
				draw_line(knee,heel,shade,1.7,true)
				oval(foot+Vector2(4,0),10,4,col)
				for m in 2: oval(foot+Vector2(10+m*3,1),2,3,belly)
	var h=22 if heavy or i==9 else (12 if flying else 16)
	oval(Vector2(0,1),38,h+2,shade)
	oval(Vector2(0,-2),38,h,base)
	oval(Vector2(3,5),29,h*.57,belly)
	oval(Vector2(-3,-6),31,h*.61,base)
	for j in 5:
		var x=j*11-24
		poly([Vector2(x,-h+1),Vector2(x+6,-h),Vector2(x+2,-3+j%2*4)],shade)
	for n in 9:
		var q=Vector2(-29+n*6,-1+sin(n*.9)*3)
		draw_arc(q,2.5,.1,2.7,6,shade,1,true)
		draw_line(q+Vector2(-1,4),q+Vector2(-4,7),light,1,true)
	if species in [0,5,13,18]:
		for j in 8:
			var a=Vector2(j*6-26,-11)
			var b=a+Vector2(-16,-9-sin(j*.7+t*.4)*4)
			poly([a,b,a+Vector2(6,-3)],shade)
			draw_line(b,a+Vector2(4,-3),light,1.4,true)
	if i==1:
		for j in 7:
			var a=Vector2(j*10-32,-20+abs(j-3)*3)
			poly([a-Vector2(6,0),a-Vector2(4,13),a+Vector2(7,0)],belly)
			oval(a,9,7,shade)
			oval(a-Vector2(1,3),7,4,light)
			draw_circle(a+Vector2(0,11),4,shade)
	if flying:
		var elbow=Vector2(-14,flap-10)
		var tip=Vector2(-81,flap+7)
		poly([Vector2(12,1),elbow,tip,Vector2(-47,flap*.55+7),Vector2(-25,13)],base)
		for j in 3: draw_line(elbow,tip.lerp(Vector2(-25,13),.24+j*.26),shade,2,true)
		limb(Vector2(12,1),elbow,3,light)
		limb(elbow,tip,2,light)
	elif not heavy:
		limb(Vector2(15,3),Vector2(24,14),4,shade)
		limb(Vector2(24,14),Vector2(32,12),3,light)
	if i==5:
		for j in 6:
			limb(Vector2(-44+j*4,0),Vector2(-77+j*6,7+j*2),3,shade)
			limb(Vector2(17+j*2,8),Vector2(4+j*4,23+act*5),2,light)
		poly([Vector2(5,31),Vector2(17,21),Vector2(14,32)],WHITE)
	if i==6:
		for j in 8:
			var x=j*11-46
			var h1=13+20*sin(j*PI/8.)
			var b=Vector2(x,-19+absf(x)*.28)
			poly([b-Vector2(7,0),b-Vector2(11,h1*.5),b-Vector2(6,h1),b+Vector2(7,-h1*.5),b+Vector2(5,0)],Color("e78044"))
			limb(b,b-Vector2(5,h1*.8),1,GOLD)
		for j in 3:
			var root=tail+Vector2(5+j*7,1)
			poly([root,root-Vector2(14,21+act*19),root+Vector2(5,1)],WHITE)
	if i==8:
		for j in 11:
			var x=j*6-32
			var q=Vector2(x,-10)
			var high=30+12*sin(j*PI/10.)-absf(x)*.44
			poly([q,q+Vector2(0,-high),q+Vector2(7,-high-1),q+Vector2(7,0)],Color("a33229") if j%2 else Color("ffbc50"))
	var head=Vector2(38,[-23,-5,-16,-11,-32,-26,-4,-74,-22,-25][i]+sin(t*.6)*2)
	head+=Vector2(act*9,sin(t*.4)*2+act*4)
	if species==17: head=Vector2(70,-38+step*4)
	if species==18: oval(Vector2(-9,-12),31,24,base)
	if i==7:
		head.x+=act*14
		limb(Vector2(16,-5),head,12,base)
		limb(Vector2(26,-5),head+Vector2(7,0),4,belly)
	if i==9:
		head.x+=7
		oval(head,26,23,shade)
		box(head.x-15,head.y-19,54,30,10,base)
		oval(head+Vector2(21,12+act*11),20,7,shade)
	if i==8:
		limb(head,head+Vector2(49,4),7,base)
		limb(head+Vector2(7,6),head+Vector2(49,10+act*17),4,belly)
		draw_circle(head+Vector2(49,0),3,shade)
	limb(Vector2(18,-3),head,11 if not heavy else 15,base)
	if i==3:
		for j in 9:
			var pt=head+Vector2.from_angle(1.7+j*.44)*24
			draw_circle(pt,10,shade)
			draw_circle(pt,6,light)
		oval(head-Vector2(9,4),20,25,base)
	if (i==4 and species==4) or flying:
		var end=head+Vector2(-39,-17 if flying else -22)
		limb(head-Vector2(5,9),end,6,shade)
		limb(head-Vector2(6,12),end-Vector2(0,3),3,GOLD)
	if flying:
		poly([head,head+Vector2(49,4+10*act),head+Vector2(9,12)],Color("e07936"))
		poly([head-Vector2(0,8),head+Vector2(51,1),head+Vector2(8,5)],GOLD)
	else:
		oval(head+Vector2(14,9+act*8),17,6+act*3,shade)
		oval(head+Vector2(16,11+act*11),15,4,belly)
		oval(head+Vector2(17,2),18,10,base)
		draw_circle(head+Vector2(28,0),2,shade)
		if i in [0,5,8,9]:
			for m in (6 if i==9 or i==8 else 3): poly([head+Vector2(13+m*5,9),head+Vector2(17+m*5,9),head+Vector2(15+m*5,14)],WHITE)
	oval(head,19,17,base)
	if i==3:
		for x in [-10,4,23]:
			var q=head+Vector2(x,-9)
			poly([q-Vector2(5,0),q+Vector2(18,-24 if x<20 else -13),q+Vector2(7,1)],WHITE)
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
	var eye=head+Vector2(6,-4)
	draw_arc(head,18,1.1,3.8,22,shade,1.7,true)
	for j in 5:
		var q=head+Vector2(-12+j*4,4+j%2*4)
		limb(q,q+Vector2(-3,4),.75,shade)
	if fmod(clock+species*.43,3.7)<.13:
		draw_arc(eye,6,.1,3.,10,INK,2,true)
	else:
		draw_circle(eye,7,INK)
		draw_circle(eye,5.6,GOLD)
		oval(eye+Vector2(1,0),2.6,5,INK)
		draw_circle(eye+Vector2(2,-2),1.6,WHITE)
	limb(eye-Vector2(8,10+act*3),eye+Vector2(6,-8),2,shade)
	if king:
		var q=head-Vector2(2,16)
		poly([q-Vector2(14,0),q-Vector2(20,21),q-Vector2(7,12),q-Vector2(0,28),q+Vector2(8,-12),q+Vector2(20,-21),q+Vector2(14,0)],GOLD)
		draw_circle(q-Vector2(0,8),4,Color.TOMATO)
	draw_set_transform(Vector2.ZERO)
func valley(stage):
	var sky=[["218e96","ffec99"],["813f56","ffac52"],["382856","ef7890"]][stage]
	if era_tint>0: sky=[["218e96","ffec99"],["285448","bcc87e"],["456ea8","e4fcff"],["702131","ff962d"],["332146","fb7075"],["141b53","307779"]][era_tint%6]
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
		poly([Vector2(x-160,546),Vector2(x-29,y),Vector2(x+26,y),Vector2(x+194,546)],Color("518777") if not stage else Color("803b48"))
		poly([Vector2(x-29,y),Vector2(x-84,546),Vector2(x+194,546),Vector2(x+26,y)],Color("173f495a"))
		if stage: poly([Vector2(x-29,y),Vector2(x+26,y),Vector2(x+62,y+67),Vector2(x+10,y+25),Vector2(x-20,y+94)],Color("ff7044"))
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
func emblem(i,p,size,angle):
	draw_set_transform(p,angle,Vector2.ONE*size)
	if i==0:
		for j in 3:
			draw_arc(Vector2.ZERO,19+10*j,-1.2,1.2,22,GOLD,4,true)
		oval(Vector2(-9,0),17,25,WHITE)
		star(Vector2(-8,0),13,Color("d28536"))
	elif i==1:
		for j in 8:
			var v=Vector2.from_angle(j*PI/4.)
			poly([v*14+v.orthogonal()*10,v*43,v*14-v.orthogonal()*10],Color("f27a39"))
		draw_circle(Vector2.ZERO,21,GOLD)
		star(Vector2.ZERO,16,WHITE)
	else:
		oval(Vector2(0,12),20,19,MINT)
		for j in [-1,0,1]:
			var q=Vector2(22*j,-16+abs(j)*9)
			oval(q,9,16,MINT)
			poly([q+Vector2(-5,-12),q+Vector2(0,-25),q+Vector2(5,-12)],WHITE)
	draw_set_transform(Vector2.ZERO)
func landscape():
	var biome=era_tint%6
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
		draw_arc(zero,177,a+.025,a+.232,9,GOLD if heat>j/24. else Color("30251e78"),6,true)
	if charge>0: draw_arc(zero,164,-PI/2,TAU*charge-PI/2,100,WHITE,9,true)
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


const FACES=preload("res://portraits.jpg")
func portrait(id,p,r):
	draw_arc(p,r+3,-2.9,2.4,48,SEPIA,1.5,true)
	draw_arc(p+Vector2(1,-1),r+5,1.8,4.2,28,RUST,1,true)
	var verts=PackedVector2Array()
	var uv=PackedVector2Array()
	for n in 48:
		var v=Vector2.from_angle(n*TAU/48.)
		verts.append(p+v*r*(1.+.017*sin(n*14.)))
		uv.append((Vector2(id%4,floori(id/4.))+Vector2(.5,.47)+v*.468)/Vector2(4,5))
	draw_polygon(verts,PackedColorArray([Color("fff5dd")]),uv,FACES)
	draw_arc(p,r,-PI,-.3,36,SEPIA,1,true)

func relief(x,y,w,h,tone,wood=false):
	var b=minf(h*.19,15.)
	var path=PackedVector2Array([Vector2(x+b,y),Vector2(x+w-b,y),Vector2(x+w,y+b),Vector2(x+w,y+h-b),Vector2(x+w-b,y+h),Vector2(x+b,y+h),Vector2(x,y+h-b),Vector2(x,y+b),Vector2(x+b,y)])
	draw_polyline(path,Color("32251d"),7,true)
	draw_colored_polygon(path,tone)
	draw_polyline(path.slice(2,7),tone.darkened(.42),6,true)
	draw_polyline(path.slice(0,3),tone.lightened(.33),4,true)
	if wood:
		for n in 6:
			var line=PackedVector2Array()
			for m in 17:
				line.append(Vector2(x+b+(w-2*b)*m/16.,y+h*(n+1)/7.+sin(m*.7+n+x)*2))
			draw_polyline(line,Color("34160227"),1.8,true)
		for edge in [x+10,x+w-10]:
			draw_circle(Vector2(edge,y+h*.5),4,Color("402317"))
			draw_circle(Vector2(edge,y+h*.5-1),2,Color("e1b572"))
	else:
		for anchor in [Vector2(x+b,y+2),Vector2(x+w-b,y+h-2)]:
			var sign_x=1 if anchor.x<x+w/2 else -1
			draw_polyline(PackedVector2Array([anchor,anchor+Vector2(11,8)*sign_x,anchor+Vector2(7,11)*sign_x,anchor+Vector2(19,19)*sign_x]),tone.darkened(.35),2,true)

func hit_text(p,s,col,age,critical):
	var opacity=clampf((.88-age)*4.,0.,1.)
	var pulse=sin(minf(1.,age*5)*PI)
	var size=int((40 if critical else 29)+pulse*(12 if critical else 5))
	size=mini(size,int(610./maxi(1,s.length())))
	var at=Vector2(clampf(p.x,202,518),p.y-25)
	if critical:
		for side in [-1,1]:
			star(at+Vector2(side*(165+22*pulse),-15),12+8*pulse,Color(GOLD,opacity))
	draw_string_outline(PEN,at-Vector2(200,0),s,HORIZONTAL_ALIGNMENT_CENTER,400,size,10 if critical else 7,Color(Color("832911" if critical else "132b29"),opacity))
	draw_string(PEN,at-Vector2(200,0),s,HORIZONTAL_ALIGNMENT_CENTER,400,size,Color(GOLD if critical else col,opacity))

const PEN=preload("res://ink.ttf")
const SEPIA=Color("634328")
const RUST=Color("913b1f")
const PINE=Color("245447")
const VELLUM=Color("eed49e")
var grain:NoiseTexture2D
func rule(x,y,w,col=SEPIA):
	var pts=PackedVector2Array()
	for i in 25:
		pts.append(Vector2(x+w*i/24.,y+sin(i*.46+x)*.8+cos(y+i*3.)*.45))
	draw_polyline(pts,col,1.4,true)

func paper_page(y=0):
	if not grain:
		grain=NoiseTexture2D.new()
		var noise=FastNoiseLite.new()
		noise.frequency=.026
		noise.fractal_octaves=5
		grain.noise=noise
		var ramp=Gradient.new()
		ramp.colors=PackedColorArray([Color("bb8243"),Color("f1d59f"),Color("ffefc9")])
		ramp.offsets=PackedFloat32Array([0.,.39,1.])
		grain.color_ramp=ramp
	var rect=Rect2(0,y,720,1280-y)
	draw_rect(rect,VELLUM)
	if grain.get_rid().is_valid():
		draw_texture_rect(grain,rect,false,Color(1,1,1,.75))
	for i in 14:
		draw_rect(rect.grow(-i),Color("6539140d"),false,2)
	for i in 150:
		var q=Vector2(10+i*173%700,y+(i*i*31+57*i)%(1280-y))
		draw_circle(q,.45+i%3*.38,Color("59280a30"))
	rule(14,y+11,692)
	rule(17,y+15,686)
	draw_line(Vector2(19,y+18),Vector2(19,1277),Color("90482560"),1.4)
	draw_line(Vector2(700,y+18),Vector2(700,1277),Color("90482560"),1.4)
	for i in range(y+61,1279,105):
		draw_circle(Vector2(13,i),5,INK)
		limb(Vector2(0,i+5),Vector2(12,i),2.7,Color("945122"))

func bough(a,b,bend,thick,alive):
	var prev=a
	var ink=PINE if alive else SEPIA
	for n in range(1,25):
		var t=n/24.
		var q=a.lerp(b,t)+Vector2(sin(t*PI)*bend+sin(t*TAU)*7,0)
		var radius=thick*(1.-t*.52)
		limb(prev,q,radius,ink)
		draw_line(prev-Vector2(radius*.55,0),q-Vector2(radius*.55,0),VELLUM,1,true)
		if n in [8,11,14,16]:
			var wind=sin(clock*1.7+n)*3
			var tip=q+Vector2((37+wind)*(1 if n%3 else -1),-26+wind)
			var mid=q.lerp(tip,.55)
			var off=(tip-q).orthogonal()*.17
			poly([q,mid-off,tip,mid+off],ink)
			draw_line(q,tip,VELLUM,1,true)
		prev=q
