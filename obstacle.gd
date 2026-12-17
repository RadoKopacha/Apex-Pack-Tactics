extends RefCounted
const S = preload("res://pack_controller.gd").Species
enum Kind { RECRUIT, PREY, BOULDER, TAR, METEOR }
var kind:int
var species:int
var pos:Vector2
var age := 0.0
var alarm := -1.0
var fleeing := false
var dead := false
var impact := 3.0
var facing := 0.0

func _init(k,p,s=0):
	kind=k
	pos=p
	species=s
	if s==S.TRICERATOPS:
		facing=PI

func swing() -> bool:
	return fmod(age,2.4)<0.85

func in_tar(p) -> bool:
	return kind==Kind.TAR and ((p-pos)/Vector2(113,131)).length()<1

func step(dt,speed,pack,others):
	age+=dt
	if kind==Kind.METEOR:
		impact-=dt
		if impact<=0:
			if pos.distance_to(pack.pos)<85:
				pack.hurt()
			dead=true
		return
	pos.y+=dt*speed
	if kind==Kind.PREY:
		pos.x+=sin(age*3)*dt*33
		if species==S.PARASAUROLOPHUS and alarm<0 and pos.distance_to(pack.pos)<295:
			alarm=age
			for other in others:
				if other.kind==Kind.PREY and other.pos.distance_to(pos)<360:
					other.fleeing=true
		if fleeing:
			pos.x+=dt*185*(-1 if pos.x<270 else 1)
			pos.y-=dt*120
		elif species==S.PARASAUROLOPHUS:
			pos.y-=dt*26
	dead=pos.y>1100 or pos.x < -70 or pos.x>610

func resolve(pack) -> int:
	var v:Vector2=(pack.pos-pos).rotated(-facing)
	var r=v.length()
	if kind==Kind.RECRUIT and r<53 and pack.units.size()<7:
		pack.units.append(species)
		dead=true
	elif kind==Kind.BOULDER and r<47:
		if pack.units.has(S.PACHYCEPHALOSAURUS):
			dead=true
		elif pack.air<=0:
			pack.hurt()
	elif kind==Kind.PREY:
		if species==S.TRICERATOPS and r<87 and -v.y>r*0.5:
			pack.hurt()
		elif species==S.ANKYLOSAURUS and swing():
			if r<96 and v.y>0:
				pack.hurt()
		elif r<57 and pack.air>0:
			dead=true
			return 1
	return 0


