extends RefCounted
enum Species { DEINONYCHUS, STENONYCHOSAURUS, PACHYCEPHALOSAURUS, MICRORAPTOR, TRICERATOPS, ANKYLOSAURUS, PARASAUROLOPHUS }
const NAMES=["Deinonychus","Stenonychosaurus","Pachycephalosaurus","Microraptor","Triceratops","Ankylosaurus","Parasaurolophus"]
const PALETTE=["56dfb7","ffd052","ff8152","bb92ff","de6445","81aabf","bbcf50"]
const ROLES=["Runner   /   Faster turns","Scout   /   Early warnings","Bruiser   /   Shatters rocks","Glider   /   Longer pounce","Flank the horns","Wait for the green arc","Alarm scatters the herd"]
var team=[Species.DEINONYCHUS,Species.DEINONYCHUS]
var pos=Vector2(350,375)
var aim=pos
var flight=0.
var duration=.72
var rest=0.
var tar=0.
var immune=0.
var stride=0.
func scout():
	return team.has(Species.STENONYCHOSAURUS)
func warning():
	return 2.45 if scout() else 1.18
func jump():
	if rest>0 or team.is_empty():
		return false
	duration=1.36 if team.has(Species.MICRORAPTOR) else .72
	flight=duration
	rest=duration+.62
	tar=0
	return true
func lift():
	return sin(PI*flight/duration)*54
func lose():
	if immune>0 or team.is_empty():
		return false
	team.pop_back()
	immune=1.05
	tar=0
	return true
func advance(dt,sticky):
	immune=maxf(0,immune-dt)
	flight=maxf(0,flight-dt)
	rest=maxf(0,rest-dt)
	tar=tar+dt if sticky and flight==0 else 0.
	if tar>=1.15:
		lose()
		tar=0
	var pace=405+team.count(Species.DEINONYCHUS)*34
	stride+=dt*(6 if tar>0 else 15)
	aim=aim.clamp(Vector2(148,205),Vector2(915,555))
	pos=pos.move_toward(aim,pace*dt*(.32 if tar>0 else 1.0))
