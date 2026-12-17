extends RefCounted
const Obj=preload("res://obstacle.gd")
const S=preload("res://pack_controller.gd").Species
const K=Obj.Kind
const LANES=[237,378,519]
var field=[]
var row=0
var remaining=0.
var meteor=9.
var elapsed=0.
var ash=0.
func _init():
	populate(815)
	remaining=180
func populate(x):
	var lanes=LANES.duplicate()
	lanes.shuffle()
	match row%8:
		0,4:
			var types=[S.DEINONYCHUS,S.STENONYCHOSAURUS,S.PACHYCEPHALOSAURUS,S.MICRORAPTOR]
			if row==0: types.pop_front()
			else: types.shuffle()
			for i in 3:
				field.append(Obj.new(K.ALLY,Vector2(x,LANES[i]),types[i]))
		1,6:
			for i in 2:
				field.append(Obj.new(K.ROCK,Vector2(x,lanes[i])))
		2:
			field.append(Obj.new(K.HERD,Vector2(x,lanes[0]),S.TRICERATOPS))
		3,7:
			var pit=Obj.new(K.TAR,Vector2(x,lanes[0]))
			pit.radius=184 if row%8==7 else 116
			field.append(pit)
		5:
			field.append(Obj.new(K.HERD,Vector2(x,lanes[0]),S.ANKYLOSAURUS))
			field.append(Obj.new(K.HERD,Vector2(x-120,lanes[1]),S.PARASAUROLOPHUS))
	row+=1
func tick(dt,p):
	elapsed+=dt
	var phase=fmod(elapsed,21.)
	ash=smoothstep(14.,15.,phase)*(1.-smoothstep(18.,19.,phase))
	var speed=(273+minf(125,elapsed*1.65))*(.36 if p.tar>0 else 1.)
	remaining-=speed*dt
	if remaining<=0:
		populate(1640)
		remaining+=maxf(460,635-elapsed*1.5)
	meteor-=dt
	if meteor<=0:
		field.append(Obj.new(K.STRIKE,p.pos))
		meteor=7.
	return speed
