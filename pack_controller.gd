extends RefCounted
enum Species { DEINONYCHUS, STENONYCHOSAURUS, PACHYCEPHALOSAURUS, MICRORAPTOR, TRICERATOPS, ANKYLOSAURUS, PARASAUROLOPHUS }
const NAMES = ["Deinonychus","Stenonychosaurus","Pachycephalosaurus","Microraptor","Triceratops","Ankylosaurus","Parasaurolophus"]
var units = [0,0]
var pos = Vector2(270,610)
var target = pos
var air := 0.0
var cooldown := 0.0
var sinking := 0.0
var grace := 0.0

func warning() -> float:
	return 2.4 if units.has(Species.STENONYCHOSAURUS) else 1.15

func jump():
	if cooldown <= 0 and units.size():
		air = 1.22 if units.has(Species.MICRORAPTOR) else 0.68
		cooldown = air + 0.65
		sinking = 0

func hurt():
	if grace <= 0 and units.size():
		units.pop_back()
		grace = 0.85
		sinking = 0

func step(dt, tar):
	air = maxf(0,air-dt)
	cooldown = maxf(0,cooldown-dt)
	grace = maxf(0,grace-dt)
	sinking = sinking+dt if tar and air<=0 else 0.0
	if sinking >= 1.05:
		hurt()
	var speed = 440 + units.count(Species.DEINONYCHUS)*25
	pos = pos.move_toward(target.clamp(Vector2(36,260),Vector2(504,722)),dt*speed*(0.37 if sinking>0 else 1.0))


