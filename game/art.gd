extends Node2D
const INK=Color("123337")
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
	draw_string(font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT,w if w else -1,n,c)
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
func dino(i,p,k,dir,act=0.,king=false,neon=false):
	var skin=Color(SKIN[i]) if not neon else Color("4aefc5")
	var dark=skin.darkened(.38)
	var walk=sin(clock*9+p.x*.03)
	draw_set_transform(p+Vector2(0,-act*15),act*.22*dir,Vector2(k*dir,k))
	var wing=-30.-23*sin(clock*10)
	if i==2:
		poly([Vector2(-25,7),Vector2(-67,wing),Vector2(-12,wing+9),Vector2(14,0)],dark)
	else:
		for j in [-1,1]:
			var x=j*16+walk*4*j
			var y=29+walk*j*4
			draw_line(Vector2(j*12,6),Vector2(x,y),dark,12)
			oval(Vector2(x+4,y),10,5,INK)
	var tip=Vector2(-64,-9+walk*5-act*34)
	poly([Vector2(-10,-13),tip,Vector2(-34,10),Vector2(-8,15)],skin)
	if i==1:
		oval(tip,14,12,dark)
		for j in 5:
			var x=j*13-33
			poly([Vector2(x,-8),Vector2(x+5,-30),Vector2(x+17,-9)],WHITE)
	oval(Vector2.ZERO,36,21,skin)
	oval(Vector2(6,8),25,11,skin.lightened(.5))
	for j in 3: draw_circle(Vector2(j*12-23,-9),4,dark)
	if i==2:
		poly([Vector2(12,2),Vector2(-7,wing),Vector2(-59,wing-7),Vector2(-32,1)],skin.lightened(.25))
		poly([Vector2(49,-22),Vector2(88,-12),Vector2(45,-5)],GOLD)
	if i==3:
		for j in 7: draw_circle(Vector2(26,-15)+Vector2.from_angle(j*.52+1.6)*23,11,dark)
	if i==4: draw_line(Vector2(38,-24),Vector2(1,-48),dark,12,true)
	oval(Vector2(26,-7),15,21,skin)
	oval(Vector2(40,-18),22,20,skin)
	if i!=2: oval(Vector2(53,-10),18,12,skin)
	if i==3:
		for x in [29,47,61]: poly([Vector2(x,-23),Vector2(x+12,-46 if x<60 else -32),Vector2(x+10,-19)],WHITE)
	draw_circle(Vector2(43,-19),8,WHITE)
	draw_circle(Vector2(45,-19),5,INK)
	draw_circle(Vector2(46,-21),2,Color.WHITE)
	draw_line(Vector2(50,-6),Vector2(64,-7+act*5),INK,2,true)
	if king:
		poly([Vector2(24,-36),Vector2(19,-58),Vector2(33,-49),Vector2(40,-65),Vector2(47,-49),Vector2(60,-58),Vector2(55,-36)],GOLD)
		draw_circle(Vector2(40,-45),4,Color.TOMATO)
	draw_set_transform(Vector2.ZERO)
func valley(stage):
	var sky=[["218e96","ffec99"],["813f56","ffac52"],["382856","ef7890"]][stage]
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
func shell(center,angle,pulse,heat,charge):
	draw_set_transform(center,angle,Vector2.ONE*pulse)
	for i in 7: draw_circle(Vector2.ZERO,183-i*8,Color("ffce5216"))
	draw_arc(Vector2.ZERO,177,-PI/2,TAU-PI/2,100,Color("10323560"),9,true)
	if heat>0: draw_arc(Vector2.ZERO,177,-PI/2,TAU*heat-PI/2,100,GOLD,10,true)
	if charge>0: draw_arc(Vector2.ZERO,162,-PI/2,TAU*charge-PI/2,100,MINT,12,true)
	for j in 5:
		var points=[]
		for i in 96:
			var a=i*TAU/96
			points.append(Vector2(cos(a)*(119-j*6)*(1.+sin(a)*.18)-j*3,sin(a)*(151-j*7)-j*5))
		poly(points,Color(["fff194","ab6039","e9a348","ffdb7b","fff0b4"][j]))
	for i in 14:
		var p=Vector2(sin(i*14)*76,cos(i*4.3)*100)
		if p.length()<115: oval(p,8+i%4*4,7+i%4*3,Color("e9ab54") if i%2 else Color("cf894a"))
	oval(Vector2(-45,-81),15,24,Color("fffdf0"))
	for side in [-1,1]:
		var a=PackedVector2Array([Vector2(111*side,37),Vector2(75*side,16),Vector2(83*side,-4),Vector2(52*side,-26)])
		draw_polyline(a,Color("9e5735"),7,true)
		draw_polyline(a,GOLD,3,true)
	poly([Vector2(0,-53),Vector2(37,-3),Vector2(0,54),Vector2(-37,-3)],Color("a95c32"))
	poly([Vector2(0,-43),Vector2(29,-3),Vector2(0,44),Vector2(-29,-3)],Color("ff9828"))
	poly([Vector2(0,-43),Vector2(0,10),Vector2(-29,-3)],GOLD)
	star(Vector2(-8,-9),15,WHITE)
	draw_set_transform(Vector2.ZERO)
