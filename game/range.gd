extends Node3D
var tiles={}
var cache={}
var rng=RandomNumberGenerator.new()
func part(parent,p,sz,color,shape=0,rot=Vector3.ZERO):
	var key=[shape,color]
	if not cache.has(key):
		var m
		if shape==0:
			m=SphereMesh.new()
			m.radial_segments=8
			m.rings=4
		elif shape==1:
			m=BoxMesh.new()
		else:
			m=CylinderMesh.new()
			m.radial_segments=6
			m.top_radius=.01
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(color)
		mat.roughness=1.
		m.material=mat
		cache[key]=m
	var n=MeshInstance3D.new()
	n.mesh=cache[key]
	parent.add_child(n)
	n.position=p
	n.scale=sz
	n.rotation=rot
	return n
func tile(idx):
	var root=Node3D.new()
	add_child(root)
	tiles[idx]=root
	root.position.x=idx*12.
	rng.seed=1234+abs(idx*37+5)
	part(root,Vector3(0,-.17,2),Vector3(12.01,.32,16),"89794b",1)
	for i in 47:
		var x=rng.randf_range(-6.,6.)
		var z=rng.randf_range(-5.,5.)
		part(root,Vector3(x,.002,z),Vector3(rng.randf_range(.28,2.1),.012,.23),["776a45","a79058","97834e"][i%3])
	for i in 12:
		var x=rng.randf_range(-6,6)
		var z=-4.75 if i<7 else 4.85
		var s=rng.randf_range(.45,1.22)
		part(root,Vector3(x,-.06,z),Vector3(3.2,.37,2.8),"657037")
		if i%4==0:
			part(root,Vector3(x,.12,z),Vector3(1.6,.89,1.55)*s,"554f3d")
		for j in 6:
			var a=j*1.04
			var offset=Vector3(cos(a),0,sin(a))
			part(root,Vector3(x,.18*s,z)+offset*.29*s,Vector3(.32,.54,.19)*s,["415c32","798432","98a541"][j%3],2,Vector3(.9*sin(a),0,-.9*cos(a)))
	for i in 3:
		var x=rng.randf_range(-6,6)
		var h=rng.randf_range(1.8,4.7)
		part(root,Vector3(x,0,-5),Vector3(.38,h,.38),"55422c",2)
		for j in 8:
			var a=j*PI*.25
			part(root,Vector3(x+cos(a)*.64,h*.89,-5+sin(a)*.68),Vector3(2.16,.22,.59),["314f35","507139","709238"][j%3],0,Vector3(0,-a,.14*sin(j)))
func follow(x):
	var idx=roundi(x/12.)
	for i in tiles.keys():
		if abs(i-idx)>1:
			tiles[i].queue_free()
			tiles.erase(i)
	for i in range(idx-1,idx+2):
		if not tiles.has(i): tile(i)
