extends Node2D
const Pack=preload("res://pack_controller.gd")
const S=Pack.Species
const INK=Color("10272b")
const CREAM=Color("fff0c8")
const SUN=Color("ffc653")
const FIRE=Color("ff6846")
const JADE=Color("60ebbd")
func poly(points,c):
	var path=PackedVector2Array()
	for i in range(0,points.size(),2):
		path.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(path,c)
func oval(p,w,h,c):
	var a=PackedVector2Array()
	for i in 20:
		a.append(p+Vector2(cos(i*PI/10)*w,sin(i*PI/10)*h))
	draw_colored_polygon(a,c)
func line(x,y,u,v,c,r=3):
	draw_line(Vector2(x,y),Vector2(u,v),c,r,true)
func reset_pen():
	draw_set_transform(Vector2.ZERO)
func animal(p,s,z,t,air=false,flip=false,tail=0.):
	var c=Color(Pack.PALETTE[s])
	var shadow=c.darkened(.38)
	var light=c.lightened(.38)
	var heavy=s in [4,5]
	var w=[28,22,32,21,49,54,42][s]
	var h=[14,11,21,11,29,25,23][s]
	var bounce=sin(t*2)*2 if not air else -3.
	var scale2=Vector2(-z if flip else z,z)
	draw_set_transform(p+bounce*Vector2.DOWN*z,0,scale2)
	if s==5:
		var club=Vector2(-100+absf(tail)*.18,tail)
		draw_line(Vector2(-28,0),club,shadow,13)
		oval(club,15,12,light)
		oval(club+Vector2(-3,2),11,9,shadow)
	else:
		var tip=-w*(2.1 if heavy else 3.15)
		poly([-w*.4,-h*.8,tip,-14,tip+17,-9,-w*.45,h*.55],shadow)
		if s==0 or s==3:
			for i in 4:
				poly([-w-12-i*7,-10,tip-i*4,-20+i*4,-w-14,-4],c)
	for i in (4 if heavy else 2):
		var a=t+i*PI+floori(i/2.)*1.5
		var x=w*(.6 if i>=2 else -.44)
		var knee=Vector2(x+cos(a)*9,h*.62+6)
		var foot=Vector2(x+sin(a)*14,h+14-maxf(0,cos(a))*9-bounce)
		if air: foot=Vector2(x-15,h+4)
		var shade=shadow if i%2==0 else c
		draw_line(Vector2(x,0),knee,shade,14 if heavy else 9)
		draw_line(knee,foot,shade,10 if heavy else 5)
		draw_line(foot,foot+Vector2(11,0),shade,5)
		if s==0:
			draw_arc(foot+Vector2(11,-4),4,-1.7,1.55,9,CREAM,2)
	oval(Vector2.ZERO,w,h,c)
	oval(Vector2(2,h*.46),w*.72,h*.33,light)
	for i in 5:
		var x=(i-2)*w*.29
		poly([x-4,-h*.76,x+5,-h*.8,x-3,h*.17],shadow)
	var neck=Vector2(w+9,-h-9)
	if s==6: neck+=Vector2(4,-17)
	if heavy: neck=Vector2(w+8,-2)
	draw_line(Vector2(w*.48,0),neck,c,18 if not heavy else 25)
	if s in [0,1,2,6]:
		line(w*.52,0,w*.7,15,shadow,5)
		line(w*.7,15,w,13,shadow,4)
	if s==0:
		for i in 5:
			poly([3,-6,-29-i*3,i*4-7,1,9],c.lerp(shadow,i*.16))
	if s==3:
		for k in 2:
			for j in [-1,1]:
				for i in 5:
					var x=12-k*26
					var span=41 if air else 17+4*sin(t)
					poly([x,0,x-23+i*6,j*(span-i*.9),x+10,0],c.lerp(shadow,i*.16))
	if s==5:
		for i in 7:
			var x=(i-3)*13
			var y=-h+absf(x)*.25
			poly([x-9,y+7,x,y-9,x+9,y+9],light)
			oval(Vector2(x,y+9),6,5,shadow)
	if s==4:
		oval(neck+Vector2(-17,-8),22,35,shadow)
		for i in 6:
			var v=Vector2.LEFT.rotated((i-2.5)*.51)
			draw_circle(neck+Vector2(-17,-8)+v*Vector2(21,34),4,CREAM)
		for j in [-1,1]:
			var y=neck.y-17+j*6
			poly([neck.x-7,y,neck.x+43,y-17,neck.x+5,y+9],CREAM)
	if s==6:
		draw_line(neck,neck+Vector2(-43,-19),shadow,12)
		draw_line(neck,neck+Vector2(-42,-21),SUN,6)
	var r=16 if heavy or s==2 else 11
	oval(neck,r,r,c)
	oval(neck+Vector2(12,4),r+1,r*.55,c)
	if s==2:
		oval(neck+Vector2(-3,-8),16,13,CREAM)
		oval(neck+Vector2(-3,-10),13,9,SUN)
	if s==4:
		poly([neck.x+13,neck.y,neck.x+33,neck.y-14,neck.x+23,neck.y+4],CREAM)
	draw_circle(neck+Vector2(4,0),7 if s==1 else 3.6,INK)
	draw_circle(neck+Vector2(5,-1),1.6,CREAM)
	draw_line(neck+Vector2(10,6),neck+Vector2(20,5),INK,1.5)
	reset_pen()

func valley(d,t):
	draw_rect(Rect2(0,0,1280,720),Color("ffb36b"))
	draw_circle(Vector2(933,112),86,Color("ffe8a6"))
	for i in 14:
		var x=fposmod(i*135-d*.045,1580)-150
		poly([x-138,194,x,64+45*sin(i),x+154,194],Color("c36d53"))
	poly([476,175,666,31,741,31,912,175],Color("674752"))
	poly([541,143,666,31,741,31,788,79,723,49,750,93,690,44,631,97,648,53],FIRE)
	for i in 14:
		draw_circle(Vector2(694+fmod(i*11+t*19,110),23-i*4),18+i,Color("aa725b5b"))
	for j in 2:
		for i in 39:
			var x=fposmod(i*39-d*(.13+j*.16),1500)-95
			var y=126+sin(i*4.2)*18+27*j
			var c=Color("54504a") if j==0 else Color("22433d")
			line(x,y,x,201,c,9)
			oval(Vector2(x,y),43,25,c)
	draw_rect(Rect2(0,180,1280,540),Color("406355"))
	for i in 4:
		draw_rect(Rect2(0,183+i*132,1280,130),Color("38594e") if i%2 else Color("406355"))
	for i in 155:
		var x=fposmod(i*167-d,1360)-45
		var y=192+(i*79)%410
		line(x,y,x+8+i%17,y,Color("57806a") if i%3 else Color("294c43"),2)
	for i in 29:
		var x=fposmod(i*55-d,1500)-62
		var y=605+sin(i)*10
		for j in 7:
			var v=Vector2.UP.rotated((j-3)*.51)
			var tip=Vector2(x,y)+v*(28+15*sin(i+j))
			poly([x-9,y+4,tip.x,tip.y,x+9,y+4],Color("213f36") if j%2 else Color("2a4c3a"))
