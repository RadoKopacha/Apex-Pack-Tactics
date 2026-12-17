extends Node2D
var scroll=0.
var clock=0.
func poly(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)
func _draw():
	for i in 64:
		draw_rect(Rect2(0,i*8,1280,9),Color("3e838a").lerp(Color("ffdaa2"),smoothstep(0,39,i)))
	draw_circle(Vector2(965,159),104,Color("21ffeebf"))
	draw_circle(Vector2(965,159),80,Color("45ffeebf"))
	draw_circle(Vector2(965,159),66,Color("ffefbc"))
	for i in 9:
		var x=fposmod(i*247-clock*4,1600)-160
		var y=57+i*18
		poly([Vector2(x-130,y+4),Vector2(x,y-5),Vector2(x+120,y),Vector2(x+37,y+5)],Color("35fff3cf"))
	for layer in 3:
		var pts=[Vector2(0,480)]
		for i in 161:
			var u=i*8+scroll*(2+layer*3)
			var y=195+layer*58+sin(u*.011+layer)*42+cos(u*.029+layer)*14+sin(u*.057)*5+sin(u*.004)*26
			pts.append(Vector2(i*8,y))
		pts.append(Vector2(1280,480))
		poly(pts,Color(["979f89","667f71","365d55"][layer]))
		if layer>0:
			for i in range(1,161,2):
				var v=pts[i]
				var h=14+17*(1+sin(i*33.))
				poly([v+Vector2(-12,10),v-Vector2(0,h),v+Vector2(12,10)],Color(["979f89","667f71","365d55"][layer]))
	for i in 20:
		var x=fposmod(i*119-scroll*15,1540)-130
		var y=150+85*sin(i*11)
		var c=Color("314f47")
		draw_line(Vector2(x,429),Vector2(x+18,y),c,10)
		for j in 8:
			var a=Vector2(x+18-j*1.6,y+j*17)
			var w=(12+j*4)*(1 if j%2 else -1)
			poly([a,a+Vector2(w,-14),a+Vector2(w*1.6,-7),a+Vector2(w,1),a+Vector2(0,9)],c)
	for i in 38:
		draw_rect(Rect2(0,256+i*5,1280,6),Color(.97,.84,.59,i*.012))
	for i in 6:
		var x=fposmod(342+i*39+clock*19-scroll*4,1450)-80
		var y=137+sin(i*9)*30
		var flap=sin(clock*3+i)*8
		draw_polyline(PackedVector2Array([Vector2(x-13,y+flap),Vector2(x,y),Vector2(x+13,y+flap)]),Color("465958"),2)
