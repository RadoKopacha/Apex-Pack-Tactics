extends RefCounted

# Fossil-inspired fantasy habitats, arranged by recruitment tier.
const LIST=[["Coelophysis","Emausaurus","Eudimorphodon","Plateosaurus","Thecodontosaurus","Eoraptor","Isanosaurus","Riojasaurus","Herrerasaurus","Liliensternus","Zupaysaurus","Guaibasaurus","Daemonosaurus","Saturnalia","Mussaurus","Staurikosaurus","Lessemsaurus","Unaysaurus","Melanorosaurus","Lophostropheus"],
["Compsognathus","Scutellosaurus","Rhamphorhynchus","Camptosaurus","Dryosaurus","Ornitholestes","Kentrosaurus","Brachiosaurus","Dilophosaurus","Ceratosaurus","Torvosaurus","Heterodontosaurus","Cryolophosaurus","Megalosaurus","Stegosaurus","Allosaurus","Huayangosaurus","Diplodocus","Apatosaurus","Saurophaganax"],
["Microraptor","Ankylosaurus","Pterosaur","Triceratops","Parasaurolophus","Velociraptor","Edmontonia","Amargasaurus","Spinosaurus","T. rex","Carnotaurus","Pachycephalosaurus","Oviraptor","Therizinosaurus","Styracosaurus","Utahraptor","Euoplocephalus","Argentinosaurus","Deinocheirus","Giganotosaurus"],
["Leaellynasaura","Antarctopelta","Ikrandraco","Pachyrhinosaurus","Edmontosaurus","Troodon","Minmi","Austrosaurus","Baryonyx","Nanuqsaurus","Yutyrannus","Stegoceras","Sinosauropteryx","Falcarius","Udanoceratops","Dromaeosaurus","Borealopelta","Mamenchisaurus","Muttaburrasaurus","Albertosaurus"],
["Mononykus","Ankyloraptor","Quetzalcoatlus","Centrosaurus","Corythosaurus","Deinonychus","Dacentrurus","Bajadasaurus","Suchomimus","Tarbosaurus","Majungasaurus","Stygimoloch","Guanlong","Nothronychus","Pentaceratops","Carcharodontosaurus","Sauropelta","Patagotitan","Gigantoraptor","Mapusaurus"]]
const BODY=[[20,1,2,4,0,5,21,7,15,9,12,0,20,4,18,5,7,17,18,19],
[0,1,2,4,0,5,21,7,12,24,9,20,12,15,6,15,6,17,7,19],
[5,1,2,3,4,5,16,22,8,9,10,11,12,13,14,23,1,17,18,19],
[0,1,2,14,4,5,16,7,8,9,12,11,20,13,3,23,1,17,18,15],
[0,16,2,14,4,23,21,22,8,9,24,11,12,13,3,15,1,7,18,19]]
const TARGETS=[6e12,18e12,54e12,162e12,486e12]
const STYLES=["Stripe","Spots","Saddle","Quills","Rosettes"]
static func model(era,slot):
	return BODY[era%5][slot]
static func style(era,slot):
	return (slot*3+era%5)%5
static func tempo(era,slot):
	if slot==0 and era%5==0: return 1.
	return 1.+.04*((slot*7+era%5*3)%5-2)
