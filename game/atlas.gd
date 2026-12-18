extends RefCounted
# Game habitats, not chronological faunas. Final chapter is fictional.
const LIST=[["Coelophysis","Scelidosaurus","Eudimorphodon","Plateosaurus","Thecodontosaurus","Eoraptor","Isanosaurus","Riojasaurus","Herrerasaurus","Liliensternus","Zupaysaurus","Guaibasaurus","Peteinosaurus","Saturnalia","Mussaurus","Staurikosaurus","Lessemsaurus","Dimorphodon","Melanorosaurus","Lophostropheus"],
["Compsognathus","Scutellosaurus","Rhamphorhynchus","Camptosaurus","Dryosaurus","Ornitholestes","Kentrosaurus","Brachiosaurus","Dilophosaurus","Ceratosaurus","Torvosaurus","Heterodontosaurus","Cryolophosaurus","Pterodactylus","Stegosaurus","Allosaurus","Huayangosaurus","Diplodocus","Apatosaurus","Archaeopteryx"],
["Microraptor","Ankylosaurus","Pteranodon","Triceratops","Parasaurolophus","Velociraptor","Edmontonia","Amargasaurus","Spinosaurus","T. rex","Carnotaurus","Pachycephalosaurus","Oviraptor","Therizinosaurus","Styracosaurus","Utahraptor","Quetzalcoatlus","Argentinosaurus","Deinocheirus","Giganotosaurus"],
["Leaellynasaura","Antarctopelta","Ikrandraco","Pachyrhinosaurus","Edmontosaurus","Troodon","Minmi","Austrosaurus","Baryonyx","Nanuqsaurus","Yutyrannus","Stegoceras","Sinosauropteryx","Falcarius","Udanoceratops","Dromaeosaurus","Borealopelta","Mamenchisaurus","Nyctosaurus","Hatzegopteryx"],
["Reedskipper","Basaltback","Moonveil","Thornbastion","Echoheart","Wispclaw","Lanternspine","Cloudgrazer","Tidejaw","Ashmaw","Emberhorn","Glasswing","Sunhalo","Mossreaper","Goldentusk","Nightkite","Forgeback","Starwalker","Stormplume","Eclipse Tyrant"]]
# Role, gait, torso radii, neck reach/rise, skull radius, muzzle,
# tail length, leg height or wing span, anatomical feature.
const FORMS=[
["C","runner",23,12,41,33,11,22,96,24,"needle"],
["H","armor",38,20,48,9,10,13,83,7,"studs"],
["F","wing",21,11,30,18,10,23,87,70,"teeth"],
["H","grazer",33,23,45,53,11,13,99,26,"thumb"],
["H","grazer",24,15,38,40,9,12,89,29,"thumb"],
["O","runner",22,14,36,29,11,15,85,25,"hook"],
["H","giant",36,22,47,67,9,11,92,22,"ridge"],
["H","giant",39,24,54,46,12,15,102,18,"ridge"],
["C","hunter",30,19,41,27,16,22,90,18,"hook"],
["C","hunter",29,18,43,35,13,24,103,23,"twin"],
["C","hunter",28,16,39,32,14,25,94,18,"brow"],
["O","runner",25,15,34,31,9,15,91,28,"hook"],
["F","wing",18,10,27,13,9,12,94,59,"vane"],
["H","grazer",23,13,36,36,9,11,95,24,"thumb"],
["H","giant",34,22,47,51,10,11,88,17,"ridge"],
["C","runner",26,15,38,25,13,20,101,31,"needle"],
["H","giant",41,25,48,64,10,13,97,14,"ridge"],
["F","wing",24,13,34,19,17,20,85,77,"teeth"],
["H","giant",39,23,46,58,11,14,99,20,"ridge"],
["C","hunter",30,18,42,39,14,21,104,22,"crest"],
["C","runner",22,12,37,26,10,17,99,22,"needle"],
["H","armor",29,15,39,15,9,10,105,13,"studs"],
["F","wing",21,10,29,18,9,32,109,68,"vane"],
["H","grazer",34,23,42,31,13,16,92,18,"beak"],
["H","runner",27,17,35,32,11,13,98,32,"beak"],
["C","raptor",26,16,37,27,12,15,102,22,"quill"],
["H","plates",34,20,46,5,9,11,97,19,"shoulder"],
["H","giant",39,23,36,89,12,14,84,15,"brow"],
["C","hunter",29,19,42,32,14,25,98,19,"twin"],
["C","hunter",32,20,42,26,17,24,96,20,"nose"],
["C","hunter",35,23,43,29,18,27,103,15,"brow"],
["H","runner",24,16,33,24,13,12,81,27,"tusk"],
["C","hunter",32,19,44,31,15,23,91,24,"fan"],
["F","wing",19,10,38,23,9,32,33,63,"crest"],
["H","plates",39,24,51,1,9,12,102,14,"leaf"],
["C","hunter",33,21,44,29,16,25,104,18,"twin"],
["H","plates",35,22,46,8,11,12,90,14,"spike"],
["H","giant",34,20,65,45,8,13,123,22,"whip"],
["H","giant",41,24,58,54,11,13,112,18,"whip"],
["F","bird",22,13,31,22,10,14,87,54,"plume"],
["F","bird",23,13,33,20,11,14,98,48,"four"],
["H","armor",42,22,51,6,13,13,94,11,"club"],
["F","wing",24,12,39,27,11,43,35,80,"spear"],
["H","frill",37,23,43,16,19,19,81,10,"three"],
["H","duck",34,21,43,38,13,20,97,22,"tube"],
["C","raptor",25,14,36,27,11,24,105,23,"sickle"],
["H","armor",40,22,49,8,12,14,96,10,"shoulder"],
["H","giant",34,21,55,48,10,14,108,17,"fork"],
["C","hunter",36,19,46,23,12,35,106,18,"sail"],
["C","hunter",36,25,42,32,22,29,106,17,"tiny"],
["C","hunter",32,22,39,37,18,16,101,24,"horns"],
["H","runner",31,20,38,28,14,14,96,21,"dome"],
["O","raptor",24,17,32,32,14,10,74,25,"crest"],
["H","grazer",34,26,37,52,10,11,86,23,"scythe"],
["H","frill",35,21,42,15,17,15,78,12,"crown"],
["C","raptor",32,20,43,32,15,22,109,19,"sickle"],
["F","wing",25,13,44,53,10,45,38,84,"crest"],
["H","giant",42,26,54,75,11,13,116,14,"ridge"],
["O","duck",36,25,45,44,12,25,97,20,"hump"],
["C","hunter",35,23,43,30,18,33,112,18,"ridge"],
["H","runner",23,14,32,26,11,11,122,24,"beak"],
["H","armor",37,21,46,9,11,12,93,9,"spike"],
["F","wing",21,11,35,26,10,37,31,71,"keel"],
["H","frill",38,24,44,17,18,16,79,11,"boss"],
["H","duck",37,23,47,33,14,24,105,17,"comb"],
["O","raptor",23,15,34,32,13,14,98,30,"owl"],
["H","armor",30,18,41,9,10,11,79,12,"studs"],
["H","giant",40,24,52,65,11,12,102,15,"ridge"],
["C","hunter",31,18,44,28,12,34,101,23,"hook"],
["C","hunter",31,22,39,33,18,23,94,22,"mane"],
["C","hunter",34,23,42,33,17,24,102,20,"quill"],
["H","runner",26,17,34,27,12,12,89,26,"dome"],
["C","runner",22,13,34,26,10,16,111,27,"plume"],
["H","grazer",27,20,40,43,10,12,94,24,"scythe"],
["H","frill",33,23,40,15,19,14,74,13,"beak"],
["C","raptor",27,17,35,29,14,17,92,24,"sickle"],
["H","armor",41,22,50,7,12,14,91,11,"shoulder"],
["H","giant",34,21,53,92,8,10,108,16,"whip"],
["F","wing",20,10,35,25,9,35,28,76,"antler"],
["F","wing",30,16,42,39,16,39,43,85,"spear"],
["O","runner",20,12,36,34,9,18,102,35,"fan"],
["H","armor",41,25,47,6,13,12,91,12,"geode"],
["F","wing",21,12,35,23,11,22,83,83,"moon"],
["H","frill",38,22,42,17,17,17,80,13,"thorn"],
["H","duck",32,21,46,36,12,22,93,22,"loop"],
["C","raptor",25,16,38,31,12,19,110,29,"four"],
["H","plates",37,22,47,6,10,14,108,13,"lamp"],
["H","giant",38,22,43,81,11,12,105,19,"branch"],
["C","hunter",34,19,47,21,13,36,108,17,"fin"],
["C","hunter",37,26,43,30,21,27,109,17,"tusk"],
["C","hunter",32,22,40,39,17,18,104,22,"ram"],
["F","bird",22,12,33,20,10,18,96,69,"shard"],
["O","runner",25,17,34,34,13,13,88,26,"halo"],
["H","grazer",33,26,39,50,12,12,95,20,"scythe"],
["H","frill",40,24,43,15,20,18,78,11,"tusk"],
["F","wing",27,13,41,32,11,35,112,78,"forked"],
["H","armor",42,24,52,8,14,16,104,13,"hammer"],
["H","giant",41,25,59,74,10,13,119,14,"stars"],
["F","bird",26,15,35,27,13,19,107,80,"plume"],
["C","hunter",38,25,44,35,21,28,111,19,"eclipse"]
]
const ROLES={"H":"Herbivore","F":"Flyer","O":"Omnivore","C":"Carnivore"}
const ATTACKS={"wing":"Wing dive","bird":"Talon dive","armor":"Armored swing","plates":"Tail sweep","giant":"Ground tremor","frill":"Head charge","duck":"Resonant call","grazer":"Heavy stomp","hunter":"Jaw strike","runner":"Running strike","raptor":"Claw pounce"}
static func model(era,slot):
	return era%5*20+slot
static func form(era,slot):
	return FORMS[model(era,slot)]
static func flies(era,slot):
	return form(era,slot)[0]=="F"
static func swings(era,slot):
	return form(era,slot)[1] in ["plates","armor"]
static func zoom(era,slot):
	return .84 if form(era,slot)[1] in ["giant","wing","bird"] else 1.
const TARGETS=[30e12,75e12,160e12,350e12,750e12]
static func tempo(era,slot):
	if slot==0 and era%5==0: return 1.
	return 1.+.04*((slot*7+era%5*3)%5-2)

# Silhouette scale, tail lift, forward reach, hide, marking. Indexed by catalogue number.
const STUDIES=[
  [78,21,9,2,3], # Coelophysis
  [94,-7,0,4,2], # Scelidosaurus
  [82,-18,2,5,1], # Eudimorphodon
  [101,9,-14,3,6], # Plateosaurus
  [81,23,0,0,4], # Thecodontosaurus
  [75,4,16,6,0], # Eoraptor
  [110,-17,13,1,4], # Isanosaurus
  [106,1,11,4,5], # Riojasaurus
  [92,29,9,7,3], # Herrerasaurus
  [96,3,-8,2,1], # Liliensternus
  [90,-8,18,5,0], # Zupaysaurus
  [79,11,-7,1,5], # Guaibasaurus
  [70,13,2,0,2], # Peteinosaurus
  [82,-10,-10,3,4], # Saturnalia
  [96,22,17,6,1], # Mussaurus
  [82,35,6,4,3], # Staurikosaurus
  [114,-11,-3,0,2], # Lessemsaurus
  [96,22,4,2,5], # Dimorphodon
  [108,5,9,7,0], # Melanorosaurus
  [99,-6,-12,5,4], # Lophostropheus
  [68,32,12,3,0], # Compsognathus
  [82,2,4,1,2], # Scutellosaurus
  [84,-25,6,2,3], # Rhamphorhynchus
  [97,-12,-6,0,1], # Camptosaurus
  [83,15,0,6,5], # Dryosaurus
  [81,33,-2,5,4], # Ornitholestes
  [98,29,3,4,1], # Kentrosaurus
  [116,-13,-14,7,6], # Brachiosaurus
  [101,17,10,3,2], # Dilophosaurus
  [102,7,-4,2,3], # Ceratosaurus
  [106,-5,13,5,5], # Torvosaurus
  [75,16,-9,7,1], # Heterodontosaurus
  [99,27,3,1,0], # Cryolophosaurus
  [75,3,5,6,4], # Pterodactylus
  [105,12,0,0,3], # Stegosaurus
  [99,19,14,4,6], # Allosaurus
  [89,1,8,3,2], # Huayangosaurus
  [108,41,16,6,0], # Diplodocus
  [112,-4,5,5,4], # Apatosaurus
  [74,-28,6,7,5], # Archaeopteryx
  [77,-16,2,5,6], # Microraptor
  [106,13,2,1,3], # Ankylosaurus
  [97,7,2,0,1], # Pteranodon
  [109,2,8,4,3], # Triceratops
  [100,13,-4,2,2], # Parasaurolophus
  [83,22,17,3,5], # Velociraptor
  [97,-6,4,6,0], # Edmontonia
  [101,22,-6,7,1], # Amargasaurus
  [107,-11,15,0,3], # Spinosaurus
  [116,3,6,3,2], # T. rex
  [104,25,-4,2,5], # Carnotaurus
  [90,-8,2,6,3], # Pachycephalosaurus
  [80,30,-9,1,0], # Oviraptor
  [109,-9,-12,5,4], # Therizinosaurus
  [103,16,-4,7,1], # Styracosaurus
  [100,32,9,4,0], # Utahraptor
  [104,6,3,3,4], # Quetzalcoatlus
  [115,-18,2,1,5], # Argentinosaurus
  [105,6,17,0,6], # Deinocheirus
  [110,17,16,6,2], # Giganotosaurus
  [79,26,3,4,5], # Leaellynasaura
  [100,-4,2,5,1], # Antarctopelta
  [83,-26,2,7,6], # Ikrandraco
  [110,6,4,3,2], # Pachyrhinosaurus
  [101,-14,17,6,3], # Edmontosaurus
  [76,31,1,0,0], # Troodon
  [83,0,6,4,2], # Minmi
  [108,21,15,1,1], # Austrosaurus
  [101,1,17,6,5], # Baryonyx
  [97,-4,5,7,4], # Nanuqsaurus
  [109,15,7,5,3], # Yutyrannus
  [80,18,11,2,0], # Stegoceras
  [71,39,5,3,4], # Sinosauropteryx
  [90,13,-10,4,1], # Falcarius
  [91,-4,3,0,3], # Udanoceratops
  [87,4,17,1,2], # Dromaeosaurus
  [102,-10,6,7,2], # Borealopelta
  [109,-3,-12,5,5], # Mamenchisaurus
  [82,10,6,0,6], # Nyctosaurus
  [108,2,9,4,0], # Hatzegopteryx
  [71,38,-7,6,5], # Reedskipper
  [106,0,5,5,6], # Basaltback
  [93,-30,8,1,4], # Moonveil
  [112,14,1,0,2], # Thornbastion
  [94,-5,-11,7,6], # Echoheart
  [82,36,17,5,4], # Wispclaw
  [102,25,6,3,5], # Lanternspine
  [109,-1,-4,4,1], # Cloudgrazer
  [105,-18,16,6,0], # Tidejaw
  [114,-3,10,2,3], # Ashmaw
  [105,27,-9,7,2], # Emberhorn
  [78,20,-2,1,4], # Glasswing
  [82,-5,-11,3,5], # Sunhalo
  [105,1,-12,0,1], # Mossreaper
  [114,9,8,4,3], # Goldentusk
  [93,-20,9,5,6], # Nightkite
  [109,18,6,2,0], # Forgeback
  [113,32,6,6,4], # Starwalker
  [98,-30,7,7,1], # Stormplume
  [118,5,4,5,2], # Eclipse Tyrant
]
static func scale_for(era,slot):
	return STUDIES[model(era,slot)][0]*.01
