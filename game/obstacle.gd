extends RefCounted
const S=preload("res://pack_controller.gd").Species
enum Kind { ALLY, HERD, ROCK, TAR, STRIKE }
enum Event { NONE, JOIN, HUNT, HIT, SMASH, ALARM, IMPACT }
var kind:int
var species:int
var pos:Vector2
var age=0.
var active=true
var flee=false
var call=-1.
var impact=3.
var warned=false
var radius=135.
func _init(type,point,dino=0):
	kind=type
	pos=point
	species=dino
func swinging():
	return fmod(age,2.6)<.92
func sticky(p):
	return kind==Kind.TAR and ((p-pos)/Vector2(radius,63)).length()<1
func hurt(pack):
	return Event.HIT if pack.lose() else Event.NONE
func update(dt,scroll,pack,field):
	age+=dt
	if kind==Kind.STRIKE:
		impact-=dt
		if impact<=0:
			active=false
			if pos.distance_to(pack.pos)<95:
				return hurt(pack)
			return Event.IMPACT
		return Event.NONE
	pos.x-=scroll*dt
	if kind==Kind.HERD:
		if species!=S.TRICERATOPS:
			pos.x+=dt*(98 if species==S.PARASAUROLOPHUS else 45)
		if flee:
			pos.x+=dt*(scroll+42)
			pos.y+=dt*(115 if pos.y>=380 else -115)
		else:
			pos.y+=dt*16*sin(age*3)
		if species==S.PARASAUROLOPHUS and call<0 and pos.distance_to(pack.pos)<285:
			call=age
			for member in field:
				if member.kind==Kind.HERD and member.pos.distance_to(pos)<405:
					member.flee=true
			return Event.ALARM
	active=pos.x> -250 and pos.y>80 and pos.y<655
	return contact(pack)
func contact(pack):
	var offset=pack.pos-pos
	var r=offset.length()
	match kind:
		Kind.ALLY:
			if r<65 and pack.team.size()<7:
				pack.team.append(species)
				active=false
				return Event.JOIN
		Kind.ROCK:
			if r<51:
				if pack.team.has(S.PACHYCEPHALOSAURUS):
					active=false
					return Event.SMASH
				if pack.flight<=0:
					return hurt(pack)
		Kind.HERD:
			if species==S.TRICERATOPS and r<114 and -offset.x>=.5*r:
				return hurt(pack)
			if species==S.ANKYLOSAURUS and swinging():
				if offset.x<0 and r<121:
					return hurt(pack)
				return Event.NONE
			if r<77 and pack.flight>0:
				active=false
				return Event.HUNT
	return Event.NONE
