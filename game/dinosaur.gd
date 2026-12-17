extends Node3D
# Longitudinal sections: centre x, centre height, vertical and lateral radii.
const NAMES=["Compsognathus","Deinonychus","Carnotaurus","Tyrannosaurus rex","Hypsilophodon","Parasaurolophus","Triceratops"]
const SKIN=["958851","834333","9b5535","5b6449","9f7441","476d64","89553d"]
const BELLY=["ffdda1","e2bb8a","dbaf7a","c5af81","ffe4a3","e2c482","bf9674"]
const DARK=["443b29","302e33","41281d","252c26","57372b","233f43","472e22"]
var kind=0
var frame=Node3D.new()
var jaw=Node3D.new()
var skull=Node3D.new()
var tail=Node3D.new()
var legs=[]
var phase=0.
var hip=1.05
var mouth=1.8
var skin:Color
var underside:Color
var dark:Color
var body_mat=StandardMaterial3D.new()
var cache={}
var bite_time=0.
var hit=0.
var plates=[]
func pivot(parent,p):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n
func surface(parent,mesh,color):
	var n=MeshInstance3D.new()
	n.mesh=mesh
	parent.add_child(n)
	if color==null:
		n.material_override=body_mat
	else:
		if not cache.has(color):
			var mat=StandardMaterial3D.new()
			mat.albedo_color=color
			mat.roughness=.85
			cache[color]=mat
		n.material_override=cache[color]
	return n
func egg(parent,p,sz,c):
	var m=SphereMesh.new()
	m.radial_segments=12
	m.rings=6
	var n=surface(parent,m,c)
	n.position=p
	n.scale=sz*2.
	return n
func bone(parent,a,b,r1,r2,c):
	var m=CylinderMesh.new()
	m.radial_segments=9
	m.top_radius=r2
	m.bottom_radius=r1
	m.height=a.distance_to(b)
	var n=surface(parent,m,c)
	n.position=(a+b)*.5
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return n
func sheath(parent,rows,seed_value):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng=RandomNumberGenerator.new()
	rng.seed=1234+seed_value
	var count=22
	for i in rows.size()-1:
		var a=rows[i]
		var b=rows[i+1]
		for k in 4:
			var u=k*.25
			var x=lerpf(a[0],b[0],u)
			var y=lerpf(a[1],b[1],u)
			var h=lerpf(a[2],b[2],u)
			var w=lerpf(a[3],b[3],u)
			for j in count:
				var t=j*TAU/count
				var sy=cos(t)
				var sz=sin(t)
				var shade=skin.lerp(underside,smoothstep(.22,.85,-sy))
				var stripe=sin(x*15.+sy*3.+seed_value)+.32*sin(x*26.-sy*7.)
				shade=shade.lerp(dark,smoothstep(.36,1.,stripe)*smoothstep(-.28,.72,sy)*.92)
				shade=shade.lerp(dark,.28*smoothstep(.58,1.,sy))
				if seed_value==3 and absf(sy)<.28: shade=shade.lerp(dark,.48)
				tool.set_color(shade*rng.randf_range(.85,1.12))
				tool.add_vertex(Vector3(x,y+h*sy,w*sz))
	var last=rows[-1]
	for j in count:
		var t=j*TAU/count
		tool.set_color(skin)
		tool.add_vertex(Vector3(last[0],last[1]+last[2]*cos(t),last[3]*sin(t)))
	for i in (rows.size()-1)*4:
		for j in count:
			var a=i*count+j
			var b=i*count+(j+1)%count
			for idx in [a,a+count,b,b,a+count,b+count]: tool.add_index(idx)
	tool.generate_normals()
	return surface(parent,tool.commit(),null)
func build(s):
	kind=s
	skin=Color(SKIN[s])
	underside=Color(BELLY[s])
	dark=Color(DARK[s])
	body_mat.vertex_color_use_as_albedo=true
	body_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	body_mat.roughness=.88
	add_child(frame)
	hip=[1.03,1.04,1.17,1.14,.92,1.09,.84][s]
	frame.position.y=hip
	var bulk=[.72,.88,1.13,1.26,.83,1.23,1.32][s]
	var height=[.46,.39,.39,.31,.36,.78,.02][s]
	var reach=[1.15,1.08,1.04,1.07,1.02,1.45,1.12][s]
	var neck=[.115,.15,.235,.29,.145,.165,.29][s]
	sheath(frame,[[-.70,.015,.15*bulk,.135*bulk],[-.43,.04,.268*bulk,.22*bulk],[-.14,.02,.329*bulk,.262*bulk],[.20,-.02,.36*bulk,.284*bulk],[.49,-.048,.33*bulk,.263*bulk],[.72,-.02,.255*bulk,.203*bulk],[.83,height*.25,neck*1.14,neck],[reach-.11,height*.79,neck,neck*.85],[reach+.08,height,neck*.82,neck*.72]],1)
	frame.add_child(tail)
	tail.position=Vector3(-.49,.03,0)
	var length=[2.5,2.4,1.93,2.16,1.77,1.95,1.18][s]
	sheath(tail,[[-length,.11,.008,.008],[-length*.82,.045,.045*bulk,.027*bulk],[-length*.57,-.025,.082*bulk,.065*bulk],[-length*.28,-.06,.139*bulk,.107*bulk],[-.17,-.018,.205*bulk,.174*bulk],[.12,.0,.24*bulk,.186*bulk]],2)
	frame.add_child(skull)
	skull.position=Vector3(reach,height,0)
	var size=[.67,.88,1.08,1.37,.68,.94,1.18][s]
	skull.scale=Vector3.ONE*size
	var depth=[.133,.15,.254,.215,.158,.17,.22][s]
	var snout=[.64,.7,.465,.735,.46,.7,.52][s]
	mouth=reach+snout*size
	sheath(skull,[[-.16,.015,depth*.72,.126],[.015,.042,depth,.181],[.17,.041,depth*.98,.175],[snout*.62,.018,depth*.77,.138],[snout*.88,-.003,depth*.67,.123],[snout,-.032,depth*.47,.081],[snout+.012,-.06,.014,.025]],3)
	skull.add_child(jaw)
	jaw.position=Vector3(.028,-depth*.69,0)
	sheath(jaw,[[-.05,0,.065,.115],[.15,-.04,.081,.132],[snout*.8,-.036,.058,.099],[snout-.03,-.01,.035,.06],[snout,0,.006,.02]],4)
	if s==5:
		bone(skull,Vector3(.14,.155,0),Vector3(-.66,.47,0),.126,.067,dark)
		bone(skull,Vector3(.13,.21,.03),Vector3(-.65,.51,.03),.058,.035,Color("d68648"))
	if s==6:
		var frill=egg(skull,Vector3(-.19,.25,0),Vector3(.105,.57,.51),skin)
		frill.rotation.z=.38
		bone(skull,Vector3(.39,.13,0),Vector3(.58,.4,0),.083,.004,underside)
	for side in [-1,1]:
		var eye=Vector3(.111,depth*.53,.171*side)
		egg(skull,eye,Vector3(.06,.046,.023),dark)
		egg(skull,eye+Vector3(.01,0,side*.016),Vector3(.029,.03,.014),Color("ffb735"))
		egg(skull,eye+Vector3(.014,.001,side*.029),Vector3(.012,.024,.006),Color("1a1210"))
		egg(skull,Vector3(snout*.86,.02,.121*side),Vector3(.034,.016,.009),dark)
		bone(skull,Vector3(.03,depth*.85,side*.15),Vector3(.205,depth*.69,side*.17),.043,.022,skin)
		if s<4:
			for i in 8:
				var x=lerpf(.18,snout*.94,i/7.)
				var y=-depth*lerpf(.62,.56,i/7.)
				var z=side*lerpf(.13,.092,i/7.)
				bone(skull,Vector3(x,y,z),Vector3(x-.011,y-.07-(i%3)*.008,z),.018,.001,Color("f6e5bb"))
		if s==2:
			bone(skull,Vector3(.09,.21,.115*side),Vector3(.06,.385,.31*side),.093,.008,underside)
		if s==6:
			bone(skull,Vector3(.1,.19,.16*side),Vector3(.79,.48,.235*side),.095,.003,underside)
			for i in 4: egg(skull,Vector3(-.15-i*.05,.21+i*.13,side*(.48-i*.06)),Vector3(.055,.078,.044),underside)
		var upper=pivot(frame,Vector3(-.065,-.035,.166*bulk*side))
		var knee=Vector3(.224,-hip*.406,.046*side)
		var ankle=Vector3(-.295,-hip*.304,0)
		var foot=Vector3(.112,-hip*.21,0)
		var calf=pivot(upper,knee)
		var shin=pivot(calf,ankle)
		var toes=pivot(shin,foot)
		legs.append([upper,calf,shin,toes,side])
		var col=skin if side==1 else skin.darkened(.24)
		bone(upper,Vector3.ZERO,knee,.203*bulk,.11*bulk,col)
		egg(upper,knee*.41,Vector3(.206,.29,.16)*bulk,col).rotation.z=.39
		bone(calf,Vector3.ZERO,ankle,.119*bulk,.064*bulk,col.darkened(.12))
		bone(shin,Vector3.ZERO,foot,.065*bulk,.049*bulk,dark)
		for j in [-1,0,1]:
			var tip=Vector3(.21-abs(j)*.04,-.015,.068*j)
			bone(toes,Vector3.ZERO,tip,.042*bulk,.023,dark)
			if s==1 and j==1:
				bone(toes,tip,tip+Vector3(.025,.107,0),.036,.015,underside)
				bone(toes,tip+Vector3(.025,.107,0),tip+Vector3(.092,.088,0),.021,.001,underside)
			else: bone(toes,tip,tip+Vector3(.062,-.017,0),.025,.001,underside)
		var arm=pivot(frame,Vector3(.615,-.108,.185*bulk*side))
		if s>=5:
			bone(arm,Vector3.ZERO,Vector3(-.09,-.36,0),.127,.092,col)
			bone(arm,Vector3(-.09,-.36,0),Vector3(.09,-hip+.17,0),.092,.075,col)
			egg(arm,Vector3(.12,-hip+.16,0),Vector3(.12,.07,.09),dark)
			legs.append([arm,null,null,null,-side])
		else:
			arm.scale=Vector3.ONE*[.81,1.18,.34,.58,.69][s]
			bone(arm,Vector3.ZERO,Vector3(-.129,-.281,.04*side),.077,.046,col)
			bone(arm,Vector3(-.129,-.281,.04*side),Vector3(.128,-.36,.06*side),.05,.03,col)
			for i in (2 if s==3 else 3):
				bone(arm,Vector3(.128,-.36,.06*side),Vector3(.175+i*.04,-.494+i*.025,.083*side),.021,.005,dark)
			if s==1:
				for i in 9:
					var v=Vector3(i*.031-.13,-.30-i*.007,.052*side)
					bone(arm,v,v+Vector3(-.30,-.18+i*.009,0),.047,.002,dark.lerp(skin,i*.08))
	if s==1:
		for i in 14:
			bone(tail,Vector3(-2.31+i*.053,.065,0),Vector3(-2.66+i*.06,.155-i*.018,0),.052,.001,dark)
	for i in 9:
		var x=i*.154-.56
		plates.append(egg(frame,Vector3(x,(.315-x*x*.26)*bulk,0),Vector3(.13,.107,.174)*bulk,dark))
		plates[-1].visible=false
func armor(level):
	for i in plates.size(): plates[i].visible=i<level*3
func animate(dt,pace,t):
	phase+=dt*pace*3.35
	var stride=minf(1,pace*.27)
	frame.position.y=hip+sin(t*3)*.014+absf(cos(phase))*.048*stride
	tail.rotation.z=.042*sin(t*2.7)+.035*stride*sin(phase)
	tail.rotation.y=.108*sin(phase)*stride
	for chain in legs:
		var a=phase+PI*(1 if chain[4]<0 else 0)
		var swing=sin(a)*stride
		if chain[1]==null:
			chain[0].rotation.z=.34*swing
			continue
		var raised=maxf(0,cos(a))*stride
		chain[0].rotation.z=swing*.51+.22*raised
		chain[1].rotation.z=-.42*swing-.54*raised
		chain[2].rotation.z=.32*swing+.58*raised
		chain[3].rotation.z=-.41*swing-.26*raised
	bite_time=maxf(0,bite_time-dt)
	var snap=sin(bite_time*PI/.36)
	jaw.rotation.z=-.055-.72*snap
	skull.rotation.z=sin(t*2)*.033-.15*snap
	frame.rotation.z=-.13*snap+.013*sin(phase*2)*stride
	hit=maxf(0,hit-dt)
	body_mat.albedo_color=Color.WHITE.lerp(Color("ff5348"),clampf(hit*5.,0,1))
