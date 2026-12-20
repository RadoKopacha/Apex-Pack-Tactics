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
const PLATES=[preload("res://crew0.webp"),preload("res://crew1.webp"),preload("res://crew2.webp"),preload("res://crew3.webp"),preload("res://crew4.webp")]
const CELLS=[[2,4,337,155],[362,4,339,129],[722,4,345,154],[1082,4,339,163],[2,184,341,146],[362,184,338,145],[722,184,338,152],[1082,184,342,144],[2,364,346,152],[362,364,341,156],[722,364,344,153],[1082,364,343,146],[2,544,331,130],[362,544,335,136],[722,544,332,139],[1082,544,345,133],[2,724,343,157],[362,724,337,151],[722,724,341,162],[1082,724,347,166],[2,4,329,155],[362,4,324,137],[722,4,342,151],[1082,4,335,159],[2,184,334,163],[362,184,338,160],[722,184,338,162],[1082,184,333,167],[2,364,342,165],[362,364,339,157],[722,364,352,158],[1082,364,333,157],[2,544,348,156],[362,544,330,155],[722,544,344,158],[1082,544,344,154],[2,724,335,154],[362,724,341,153],[722,724,350,156],[1082,724,334,153],[2,4,332,160],[362,4,334,140],[722,4,322,169],[1082,4,333,157],[2,184,337,164],[362,184,331,152],[722,184,338,133],[1082,184,348,162],[2,364,345,160],[362,364,341,159],[722,364,334,158],[1082,364,335,156],[2,544,316,159],[362,544,317,158],[722,544,321,157],[1082,544,349,152],[2,724,346,171],[362,724,336,171],[722,724,328,171],[1082,724,349,164],[2,4,347,158],[362,4,337,142],[722,4,339,165],[1082,4,334,167],[2,184,349,156],[362,184,337,163],[722,184,334,124],[1082,184,349,162],[2,364,349,143],[362,364,338,152],[722,364,343,150],[1082,364,335,151],[2,544,345,143],[362,544,326,148],[722,544,334,143],[1082,544,346,144],[2,724,349,133],[362,724,341,161],[722,724,322,163],[1082,724,346,163],[2,4,333,165],[362,4,337,152],[722,4,335,163],[1082,4,340,169],[2,184,334,171],[362,184,337,168],[722,184,336,170],[1082,184,338,171],[2,364,345,152],[362,364,343,159],[722,364,329,160],[1082,364,348,156],[2,544,326,164],[362,544,334,159],[722,544,334,151],[1082,544,346,151],[2,724,338,163],[362,724,336,171],[722,724,341,165],[1082,724,342,171]]
const NX=16
const NY=10
static var rigs={}
static var indices=PackedInt32Array()
# Bind the illustrated silhouette to overlapping bone influences in local space.
static func bind_animal(id):
	if indices.is_empty():
		for y in NY:
			for x in NX:
				var v=y*(NX+1)+x
				indices.append_array(PackedInt32Array([v,v+1,v+NX+1,v+1,v+NX+2,v+NX+1]))
	var cell=CELLS[id]
	var family=Bestiary.FORMS[id][1]
	var pelvis=.54 if family in ["hunter","runner","raptor","duck"] else .46
	var shoulder=.64 if family=="giant" else .70
	var uv=PackedVector2Array()
	var joints=[]
	for y in NY+1:
		for x in NX+1:
			var u=float(x)/NX
			var v=float(y)/NY
			uv.append((Vector2(cell[0],cell[1])+Vector2(u*cell[2],v*cell[3]))/Vector2(1440,900))
			var head=smoothstep(shoulder-.12,shoulder+.18,u)*(1.-smoothstep(.48,.82,v))
			var tail=1.-smoothstep(.06,pelvis,u)
			var legs=smoothstep(.59,.98,v)*smoothstep(.18,.36,u)*(1.-smoothstep(.85,1.,u))
			var wing=(1.-smoothstep(.08,.52,v))*(1.-smoothstep(.53,.78,u))
			if id in [42,56,62,78,79,91,95]: wing+=smoothstep(.63,.98,v)*smoothstep(.55,.89,u)
			joints.append([Vector2(u-.5,v-.5),head,tail,legs,wing,smoothstep(pelvis-.07,pelvis+.07,u)*2.-1.])
	rigs[id]=[uv,joints]
func dino(i,p,k,dir,act=0.,king=false,neon=false,wind=0.):
	var id=Bestiary.model(era_tint,i)
	if not rigs.has(id): bind_animal(id)
	var rig=rigs[id]
	var cell=CELLS[id]
	var form=Bestiary.FORMS[id]
	var family=form[1]
	var air=form[0]=="F"
	var size=Vector2(cell[2],cell[3])
	var unit=Bestiary.scale_for(era_tint,i)*k
	var span=clampf((form[8]+form[4]+form[7]+19)*unit,105*k,216*k)
	var dim=size*minf(span/size.x,113*k/size.y)
	var foot=(form[9]*.6+30)*unit
	var center=p+Vector2(0,0 if air else foot-dim.y*.5)
	var phase=clock*(2.5+.17*(id%7))+id*2.7
	var rest=sin(phase)
	var flap=sin(clock*(6.+id%4)+id)
	var stride=sin(phase*1.95)
	var swing=sin(phase*.82)
	var a=clampf(act,0.,1.)
	var w=clampf(wind,0.,1.)
	var hit=Vector2(.05*a-.028*w,.03*rest+.048*a)
	var lash=.104*swing+.07*w
	match family:
		"armor","plates": lash+=.21*w-.37*a
		"frill": hit+=Vector2(.056*a,.13*w-.10*a)
		"giant": hit+=Vector2(.01,.18*a-.07*w)
		"duck": hit.y-=.15*a
		"runner","raptor": hit+=Vector2(.035*a,.12*a-.08*w)
		"hunter": hit+=Vector2(.046*a,.09*a-.08*w)
		"wing","bird": hit.y+=.14*a
	var out=PackedVector2Array()
	out.resize(rig[1].size())
	for j in out.size():
		var bone=rig[1][j]
		var base=bone[0]
		var q=base+hit*bone[1]
		q.y+=lash*bone[2]+(.025*rest+.075*w)*(1.-bone[3])
		if air:
			q.y+=bone[4]*(flap*.21-.06*a)
			q.x+=bone[4]*(.045*flap)
		else:
			var step=bone[5]*stride
			q.x+=bone[3]*step*(.022+.039*a)
			q.y-=bone[3]*maxf(0.,step)*(.048+.04*a)
			if family=="hunter" and base.x>.29:
				q.y+=smoothstep(-.32,-.05,base.y)*bone[1]*a*.088
		out[j]=q*dim
	draw_set_transform(center,dir*(.035*rest+.088*a-.085*w),Vector2(dir,1))
	var tone=Color(1.09,1.14,1.12) if neon else Color.WHITE
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,out,PackedColorArray([tone]),rig[0],PackedInt32Array(),PackedFloat32Array(),PLATES[era_tint%5].get_rid())
	if king:
		var b=Vector2(dim.x*.21,-dim.y*.49-5)
		poly([b+Vector2(-10,6),b+Vector2(-13,-7),b+Vector2(-5,0),b+Vector2(0,-12),b+Vector2(6,0),b+Vector2(12,-7),b+Vector2(10,6)],GOLD)
		draw_circle(b,3,LAVA)
	draw_set_transform(Vector2.ZERO)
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
