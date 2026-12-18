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
	var face=PEN if n>=24 else font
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
const PAGE=preload("res://leaf.jpg")
const SCENE=preload("res://field.jpg")
const PLATES=[preload("res://study0.jpg"),preload("res://study1.jpg"),preload("res://study2.jpg"),preload("res://study3.jpg"),preload("res://study4.jpg")]
const OVA=preload("res://shell.jpg")
# Pixel bounds of each study on its 1536 by 1024 plate.
const FIGURES=[
	[0,85,758,341],[776,40,760,400],[0,536,763,474],[772,541,764,440],
	[0,16,752,441],[772,44,761,405],[1,558,757,420],[776,467,750,542],
	[0,2,772,465],[773,43,763,419],[0,545,764,460],[765,530,771,465],
	[3,27,760,451],[766,0,759,493],[0,504,757,493],[762,564,774,421],
	[7,58,741,394],[761,87,775,345],[1,536,749,464],[755,570,781,412]
]
func figure(i,p,w,tone=Color.WHITE):
	var f=FIGURES[i]
	var size=Vector2(w,w*f[3]/f[2])
	draw_texture_rect_region(PLATES[int(i/4.)],Rect2(p-size*.5,size),Rect2(f[0],f[1],f[2],f[3]),tone)

# Skeletal skinning for the living figures. Each plate has its own hip,
# shoulder, skull and lower jaw pivots measured in normalized plate space.
const JOINTS=[
	[.46,.60,.77,.24],[.43,.68,.85,.39],[.5,.57,.65,.38],[.43,.63,.77,.60],
	[.43,.66,.85,.29],[.46,.62,.82,.22],[.42,.70,.85,.58],[.39,.64,.91,.10],
	[.43,.59,.78,.31],[.45,.63,.79,.34],[.43,.63,.83,.26],[.44,.68,.85,.30],
	[.44,.62,.82,.30],[.39,.58,.82,.14],[.37,.64,.75,.66],[.43,.59,.82,.31],
	[.41,.63,.82,.28],[.4,.62,.88,.17],[.4,.62,.80,.20],[.44,.63,.83,.36]
]
const NX=18
const NY=10
var triangles=PackedInt32Array()
var skins={}
func build_skin(i):
	var f=FIGURES[i]
	var size=Vector2(159.,159.*f[3]/f[2])
	var uv=PackedVector2Array()
	var rest=PackedVector2Array()
	var weights=PackedVector4Array()
	var bones=JOINTS[i]
	var make_faces=triangles.is_empty()
	for y in NY+1:
		for x in NX+1:
			var u=x/float(NX)
			var v=y/float(NY)
			var q=Vector2(u,v)
			rest.append((q-Vector2(.5,.5))*size)
			uv.append((Vector2(f[0],f[1])+q*Vector2(f[2],f[3]))/PLATES[0].get_size())
			var legs=smoothstep(.57,.98,v)
			var tail=1.-smoothstep(.10,bones[0],u)
			var neck=smoothstep(bones[1]-.12,bones[2]+.04,u)*(1.-legs)
			var jaw=smoothstep(bones[2],.99,u)*smoothstep(bones[3]-.04,bones[3]+.12,v)
			weights.append(Vector4(tail,neck,legs,jaw))
			if make_faces and x<NX and y<NY:
				var a=y*(NX+1)+x
				var b=a+NX+1
				triangles.append_array(PackedInt32Array([a,a+1,b,b,a+1,b+1]))
	skins[i]=[rest,uv,weights,size]

func pose(i,beat,act,wind):
	if not skins.has(i): build_skin(i)
	var skin=skins[i]
	var points=skin[0].duplicate()
	var size=skin[3]
	var j=JOINTS[i]
	var club=i in [1,6,16]
	var horn=i in [3,10,11,14]
	var long_neck=i in [7,17]
	var tail_joint=Vector2((j[0]-.5)*size.x,-.05*size.y)
	var shoulder=Vector2((j[1]-.5)*size.x,0)
	var hinge=(Vector2(j[2],j[3])-Vector2(.5,.5))*size
	var swing=sin(beat)*.14+(.47*act-.26*wind if club else .13*wind-.12*act)
	var nod=.085*sin(beat*.87)+(.42 if long_neck else (.27 if horn else .18))*act-.24*wind
	var bite=(.08+.06*sin(beat)+.26*wind-.08*act) if i in [0,5,8,9,10,12,15,16,19] else 0.
	var step=sin(beat*1.65)
	var flap=sin(beat*1.85)
	var breath=2.2*sin(beat*.65)
	for n in points.size():
		var p=points[n]
		var w=skin[2][n]
		if i==2:
			var reach=absf(p.y)/size.y*2.
			p.y*=1.+reach*(.32*flap-.14)
			p.x+=reach*reach*flap*14.
			points[n]=p
			continue
		var d=Vector2(0,breath*(1.-w.z))
		if w.x>0: d+=((p-tail_joint).rotated(swing)-(p-tail_joint))*w.x
		if w.y>0: d+=((p-shoulder).rotated(nod)-(p-shoulder))*w.y
		if bite and w.w>0: d+=((p-hinge).rotated(bite)-(p-hinge))*w.w
		if w.z>0:
			var stride=step*clampf((p.x-tail_joint.x-8.)/13.,-1.,1.)
			d+=Vector2(stride*6.,-maxf(0.,stride)*4.)*w.z
		points[n]=p+d
	return points

func dino(i,p,k,dir,act=0.,king=false,neon=false,wind=0.):
	var heavy=i in [1,3,6,7,9,14,17,19]
	var beat=clock*(5. if i==2 else (2.1 if heavy else 3.8))+i
	var pitch=sin(beat)*.016+wind*.09+act*(-.24 if i in [1,6,16] else .12)
	var tone=Color.WHITE.lerp(evolved(i),.31 if neon else (.18 if era_tint else 0.))
	draw_set_transform(p+Vector2(0,2*sin(beat)),pitch*dir,Vector2(dir*k,k))
	var points=pose(i,beat,act,wind)
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),triangles,points,PackedColorArray([tone]),skins[i][1],PackedInt32Array(),PackedFloat32Array(),PLATES[int(i/4.)].get_rid())
	if act>.3:
		if i in [1,6,16]:
			draw_arc(Vector2(-22,0),62,PI-.32,PI+act*.9,18,RUST,1.8,true)
		elif i in [5,13,18]:
			for claw in 3: draw_arc(Vector2(50,0),29+claw*5,-1.15,.85,16,RUST,1.8,true)
		else:
			for m in 3:
				var start=Vector2(84,-19+m*8)
				draw_line(start,start+Vector2(16*act,(m-1)*6),RUST,1.8,true)
	if king: label(-72,-38,"α",22,RUST)
	draw_set_transform(Vector2.ZERO)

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
func shell(center,angle,pulse,heat,charge,stage,fracture,mutation=0):
	var gem=JEWELS[stage] if not mutation else Color(["ffffff","30fcd0","ff5726","9fdfff","d68eff"][mutation])
	draw_set_transform(center,angle,Vector2.ONE*pulse)
	var zero=Vector2.ZERO
	draw_texture_rect(OVA,Rect2(-136,-169,272,338),false,Color.WHITE.lerp(gem,.38 if mutation else .0))
	if heat>.02:
		draw_arc(zero,183,-PI*.5,TAU*heat-PI*.5,90,Color("9e5221ba"),2,true)
	if charge>0: draw_arc(zero,176,-PI/2,TAU*charge-PI/2,100,RUST,4,true)
	for j in mini(6,ceili(fracture*6)):
		var a=j*2.4-.55+era_tint*.71
		var pts=PackedVector2Array()
		for q in mini(6,3+int(fracture*5)):
			var dir=Vector2.from_angle(a+(.08 if q%2 else -.05))
			pts.append(dir*Vector2(1.,1.23)*(52+q*12))
		draw_polyline(pts,Color("512d25"),4+fracture*6,true)
		if fracture>.45: draw_polyline(PackedVector2Array([pts[2],pts[2]+Vector2.from_angle(a+1.1)*27,pts[2]+Vector2.from_angle(a+.8)*39]),Color("693722"),4,true)
		if fracture>.3:
			draw_polyline(pts,Color("a75e2840"),9,true)
			draw_polyline(pts,Color("f7ce82"),1.8,true)
			star(pts[3],3+sin(clock*5+j),GOLD)
	if mutation:
		for i in 12:
			var v=Vector2.from_angle(i*TAU/12)
			var p=v*Vector2(91,125)+Vector2(0,12)
			if mutation==4: star(p,5+3*sin(clock*4+i),WHITE)
			elif mutation==3:
				for j in 3: limb(p-Vector2.from_angle(j*PI/3)*8,p+Vector2.from_angle(j*PI/3)*8,1,WHITE)
			else: poly([p-v.orthogonal()*7,p+v*17,p+v.orthogonal()*7,p-v*12],gem)
	draw_set_transform(zero)

func portrait(id,p,r):
	figure(id,p,minf(r*2.52,r*1.95*FIGURES[id][2]/FIGURES[id][3]))

func stamp(x,y,w,h,tone):
	for i in 2:
		var pts=PackedVector2Array()
		for j in 57:
			var a=j*TAU/56
			pts.append(Vector2(x+w*.5+cos(a)*(w*.48+2*i),y+h*.5+sin(a)*(h*.48-3*i)+sin(j*1.7)*.7+cos(a)*3*i))
		draw_polyline(pts,tone,1.7,true)

func hit_text(p,s,col,age,critical):
	var opacity=clampf((.88-age)*4.,0.,1.)
	var pulse=sin(minf(1.,age*5)*PI)
	var size=int((40 if critical else 29)+pulse*(12 if critical else 5))
	size=mini(size,int(610./maxi(1,s.length())))
	var at=Vector2(clampf(p.x,202,518),p.y-25)
	if critical:
		for side in [-1,1]:
			star(at+Vector2(side*(165+22*pulse),-15),12+8*pulse,Color(GOLD,opacity))
	draw_string_outline(PEN,at-Vector2(200,0),s,HORIZONTAL_ALIGNMENT_CENTER,400,size,6,Color(VELLUM,opacity))
	draw_string(PEN,at-Vector2(200,0),s,HORIZONTAL_ALIGNMENT_CENTER,400,size,Color(RUST if critical else INK,opacity))

const PEN=preload("res://ink.ttf")
const SEPIA=Color("634328")
const RUST=Color("913b1f")
const PINE=Color("245447")
const VELLUM=Color("f4e9d4")

func rule(x,y,w,col=SEPIA):
	var pts=PackedVector2Array()
	for i in 25:
		pts.append(Vector2(x+w*i/24.,y+sin(i*.46+x)*.8+cos(y+i*3.)*.45))
	draw_polyline(pts,col,1.4,true)

func paper_page():
	draw_texture_rect(PAGE,Rect2(0,0,720,1280),false)

func bough(a,b,bend,thick,alive):
	var ink=PINE if alive else Color("715b427d")
	for i in 3:
		var path=PackedVector2Array()
		for n in range(25):
			var t=n/24.
			var q=a.lerp(b,t)+Vector2(sin(t*PI)*bend+sin(t*TAU)*7,0)
			path.append(q+Vector2(i*thick*.3*(1.-t)+sin(n+i)*.6,0))
			if i==0 and n in [10,13,16]:
				var v=Vector2(30 if n%2 else -30,-29)
				draw_line(q,q+v,ink,1.3,true)
				for m in 5:
					var f=q+v*(.18+.16*m)
					draw_line(f,f+Vector2(v.x*.36,0),ink,1,true)
					draw_line(f,f+Vector2(0,-11),ink,1,true)
		draw_polyline(path,ink,1.5,true)

# Layered pigment with dry bristle edges. Stable marks stay still as the page redraws.
const JADE=Color("006b60")
const HONEY=Color("f6a615")
const POPPY=Color("df542f")
const IRIS=Color("7753bb")
const LAKE=Color("2483b7")
const PAINT=[JADE,HONEY,POPPY,IRIS,LAKE]
func wash(x,y,w,h,tone,strength=.35):
	for layer in 3:
		var pts=PackedVector2Array()
		for j in 34:
			var u=(j if j<17 else 33-j)/16.
			var v=-1 if j<17 else 1
			var grain=sin(j*3.71+x+layer*7)
			pts.append(Vector2(x+u*w+(1-2*u)*(layer*3+grain*2),y+h*(.5+v*(.38+.04*grain+.035*layer)+.075*(.5-u)+.03*sin(u*8+layer))))
		draw_colored_polygon(pts,Color(tone,strength*.46))
	for j in 7:
		var t=(j+.5)/7.
		var a=Vector2(x+8*sin(j*9),y+h*(t+.05))
		draw_line(a,a+Vector2(w+7*cos(j*4),-h*.08),Color(tone,strength*.48),1.6,true)
