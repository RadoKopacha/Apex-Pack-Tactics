extends RefCounted
const NAMES=["Compsognathus","Ankylosaurus","Pterosaur","Triceratops","Parasaurolophus","Velociraptor","Stegosaurus","Brachiosaurus","Spinosaurus","T. rex","Carnotaurus","Pachycephalosaurus","Dilophosaurus","Therizinosaurus","Styracosaurus","Allosaurus","Ankyloraptor","Diplodocus","Deinocheirus","Giganotosaurus"]
const PRICES=[30,165,560,1700,5200,16000,64000,250000,1000000,4000000,14e6,48e6,170e6,640e6,2.4e9,9e9,34e9,130e9,500e9,2e12]
const DELAY=[1.25,5.,3.,30.,6.,1.4,4.,7.,3.,5.,3.,4.,2.,3.,6.,3.,5.,4.,3.,6.]
const POWER=[1,38,51,1300,810,720,7400,49000,80000,510000,1e6,4e6,7e6,36e6,270e6,520e6,3100e6,9e9,27e9,195e9]
const TRAITS=["Quick headbutts","Heavy tail crits","Catches amber flies","Crew speed ×2","Builds frenzy","Leaping claw","Spiked tail swing","Towering stomp","Snapping jaws","Crushing bite","Horn rush","Dome smash","Crest dash","Scythe swipe","Frill charge","Bleeding bite","Armored pounce","Whip tail","Giant claws","Titan bite"]
const GENES=["Strong claws","Prime cuts","Amber focus"]
const RELICS=["Auto tap","Amber lure","Wild plumage"]
const RARE=["Suncrest","Moonwing","Starhorn"]
const SKILLS=["Hot streak","Pack bond","Amber eyes","Hard shell","War drums","Fire rain","Deep cracks","Alpha instinct","Swift hatch","Fault line","Deep sleep","Prospector","Echo call","Long feast","Lucky find","Aftershock","Migration","Starfall","Warm shell","Quick feet","Scent trail","Hard beak","Rich diet","Long dusk","Nest song","Big lungs","Gem veins","Sharp eye","Stampede","Bright sky","Hatch song","Drumbeat","Star dust","Sun crest","Great herd","Deep time","Sharp teeth", "Sure footing", "Deep lungs", "Open wound", "Thick hide", "Second wind", "Execution", "Counterstep", "Ambush", "Swift feet", "Pasture", "Long reach", "Fleet wings", "Drum circle", "Club strike", "Pack relay", "Chorus", "Apex jaws", "Deep fissure", "Sun dial", "Warm nest", "Resonance", "Echo chamber", "Afterglow", "Shatter", "Rally", "Defiance", "Trail map", "Night watch", "Sky reader", "Excavation", "Frontier", "Star catcher", "Prosperity", "Moonrise", "Solstice"]
const PERKS=["Heat +50%","Crew +30%","Crit window +2s","Slam ×20","Stomp +5s","Meteor DNA ×3","Crit power ×2","Alpha ×40","Hatch in 8 taps","Boss hits +1","Offline +50%","Extra fossil","Call DNA ×2","Mood +12s","Better loot","Tap +75%","Crew +75%","Boss shards ×2","Heat holds +2s","Crew speed +20%","Treks 20% faster","Slam ×30","Meals ×3 speed","Offline cap 12h","Calls charge twice","Frenzy +25","+2 trek shards","Critical DNA ×2","Rush lasts +5s","Meteor DNA ×2","Hatch in 5 taps","Aura lasts +6s","Boss DNA ×2","Tap DNA ×3","Crew DNA ×3","All DNA ×2","Volley damage +20%", "Dodge lasts +0.3s", "Stamina recovery +4/s", "Bleed damage ×2", "Incoming damage −20%", "Rush cooldown −1.5s", "Damage ×2 below 25% HP", "Perfect dodge deals 10 damage", "Pack rush breaks armor", "Small runners +30% speed", "Meals last +10s", "Giants +40% output", "Pterosaur +50% speed", "Stomp lasts +4s", "Armored hits +60%", "Amber boost ×2 speed", "Frenzy lasts +6s", "Large hunters +75% output", "Critical radius +25%", "Sun bloom lasts +5s", "Heat loss −40%", "Crit boost lasts +3s", "Shell echo DNA ×2", "Full combo ×5", "Slam shell damage ×2", "Herd call lasts +5s", "Guardian timer +6s", "Treks 15% shorter", "Offline cap +2 hours", "Shiny event lasts +4s", "Treks yield +1 fossil", "Territory DNA ×2", "Big meteor gives +2 shards", "Treks yield +3 shards", "Offline DNA +30%", "Golden bloom lasts +6s"]
const COSTS=[60,180,360,1200,2400,3600,10000,18000,25000,75e3,160e3,230e3,600e3,1e6,4e6,20e6,80e6,200e6,350e6,500e6,750e6,1e9,1.5e9,2e9,3e9,5e9,8e9,12e9,20e9,30e9,45e9,65e9,90e9,120e9,160e9,250e9,250, 400, 550, 8500, 12000, 18000, 1400000, 2300000, 3500000, 300, 450, 700, 11000, 15000, 23000, 2000000, 4000000, 6500000, 180, 320, 500, 7000, 14000, 24000, 1500000, 3000000, 5000000, 450, 600, 800, 12500, 21000, 28000, 2500000, 4500000, 9000000]
const NOTES=["Each pack attack hits harder", "Stay clear of incoming attacks", "Works even when poisoned", "Applies to rushes and bleeding bites", "Stacks with protective pack members", "Use Pack rush more often", "Finish wounded prey with pack attacks", "Evade an incoming blow to counter", "Strip one point from all three defenses", "Compsognathus, Velociraptor and Dilophosaurus", "Feed a hungry helper", "Brachiosaurus, Diplodocus and Deinocheirus", "More frequent aerial attacks", "Extends the Triceratops aura", "Ankylosaurus, Stegosaurus and Ankyloraptor", "Replaces the usual ×1.5 burst", "Extends Parasaurolophus stampedes", "T. rex, Spinosaurus, Carnotaurus, Allosaurus and Giganotosaurus", "Hit amber cracks more easily", "Swipe with the Sun bloom call", "Keep the combo longer between taps", "Helpers stay faster after critical hits", "Double the first call’s payout", "Replaces the ×4 maximum", "Break the shell in fewer charged hits", "Extends both rush and time freeze", "More time to defeat nest guardians", "Applies to newly started expeditions", "Earn for longer while away", "More time to tap the wobbling egg", "Extra bones become shards when complete", "Double the income from claimed lands", "Break the falling rock before impact", "Collect after returning to camp", "Multiplies your away earnings", "Extends the eightfold tap event"]
var skills=[]
func _init():
	skills.resize(SKILLS.size())
	skills.fill(0)
func prerequisite(i):
	if i<3 or (i>=36 and i%9<3): return -1
	return i-3
func locked(i):
	var parent=prerequisite(i)
	return parent>=0 and not skills[parent]
func learn(i):
	if i<0 or i>=skills.size() or skills[i] or locked(i) or dna<COSTS[i]: return false
	dna-=COSTS[i]
	skills[i]=1
	return true
var dna=0.
var total=0.
var count=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var alpha=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var gene=[0,0,0]
var rare=[0,0,0]
var relic=[0,0,0]
var shards=0.
var lifetime=0.
var prestige=0.
var mastery=[0,0,0]
const BASE=50000.
func owned(i):
	return count[i]+10*alpha[i]
func multiplier():
	return (1+skills[35])*(1.+prestige*.01)*(1.+bones.count(5)*.25+badges.count(true)*.05)
func milestone(i):
	return pow(2.,floor(owned(i)/25.))
func rank_cost(i):
	return ceilf(pow(1.65,mastery[i]))
func rank(i):
	if not skills[i+6] or shards<rank_cost(i): return false
	shards-=rank_cost(i)
	mastery[i]+=1
	return true
func threshold(level):
	return BASE*level*level*level
func available():
	var level=floor(pow(lifetime/BASE,1./3.))
	if threshold(level+1.)<=lifetime: level+=1.
	elif threshold(level)>lifetime: level-=1.
	return maxf(prestige,level)
func next_goal():
	var n=available()
	return threshold(maxf(n+1.,n*(1.+1e-14)))
func progress():
	var start=threshold(available())
	return clampf((lifetime-start)/maxf(1.,next_goal()-start),0.,1.)

var tool_id=0
var power=0
var muted=false
var phase=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0,0,0,0,0]
var mood=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0,0,0,0,0]
var aura=0.
var rush=0.
var frenzy=0
var burst=0.
var auto=0.
var heat=0.
var idle=0.
var earned=0.
func price(i):
	return ceilf(PRICES[i]*pow(1.15,owned(i)))
func cost(i):
	return ceilf([110,260,440][i]*pow([2.6,1.9,1.75][i],gene[i]))
func active(i):
	return count[i]+alpha[i]>0
func strength(i):
	var bonus=1.
	if i in [7,17,18]: bonus+=.4*skills[47]
	if i in [1,6,16]: bonus+=.6*skills[50]
	if i in [8,9,10,15,19]: bonus+=.75*skills[53]
	return bonus*(1.+meat*.01)*(1+2*skills[34])*(1.+loot[1]*.01+skills[16]*.75+(.3 if mutation==2 else 0.))*(count[i]+alpha[i]*(25+15*skills[7]))*POWER[i]*pow(1.4,gene[1])*(1.+rare[1]*.2)*(1.+skills[1]*.3)*milestone(i)*multiplier()*pow(1.1,mastery[1])
func tap():
	return (1+2*skills[33])*(1.+loot[0]*.01+skills[15]*.75+(.5 if mutation==1 else 0.))*pow(2.,gene[0])*(1.+rare[0]*.25)*multiplier()*pow(1.1,mastery[0])
func combo():
	return (4+skills[59]) if heat>=.99 else (2 if heat>=.45 else 1)
func speed(i):
	var pace=1.
	if i in [0,5,12]: pace+=.3*skills[45]
	if i==2: pace+=.5*skills[48]
	return pace*(1.+.2*skills[19])*(2+skills[22] if mood[i]>0 else 1)*(2 if aura>0 else 1)*(3 if rush>0 else 1)*(1.5+.5*skills[51] if burst>0 else 1)
func rate(live=true):
	var r=relic[0]*tap()+land_income()
	for i in 20: r+=strength(i)/DELAY[i]*(speed(i) if live else 1)
	return r
func gain(n):
	dna+=n
	total+=n
	lifetime+=n
func buy(i):
	var p=price(i)
	if dna<p: return false
	dna-=p
	count[i]+=1
	return true
func merge(i):
	if count[i]<10: return false
	count[i]-=10
	alpha[i]+=1
	return true
func upgrade(i):
	var p=cost(i)
	if dna<p: return false
	dna-=p
	gene[i]+=1
	return true
func reward():
	return available()-prestige
func reset():
	if reward()<1: return
	var claim=reward()
	shards+=claim
	prestige+=claim
	eras+=1
	egg=0
	wear=0
	dna=0.
	power=0
	total=0.
	count.fill(0)
	alpha.fill(0)
	gene.fill(0)
	phase.fill(0.)
	mood.fill(0.)
	heat=0.
	aura=0.
	rush=0.
	burst=0.
	frenzy=0
func save_game():
	var cfg=ConfigFile.new()
	for k in FIELDS:
		cfg.set_value("nest",k,get(k))
	cfg.set_value("nest","time",Time.get_unix_time_from_system())
	cfg.save("user://nest.cfg")
func restore():
	var cfg=ConfigFile.new()
	if cfg.load("user://nest.cfg")!=OK: return
	for k in FIELDS:
		set(k,cfg.get_value("nest",k,get(k)))
	while count.size()<20: count.append(0)
	while alpha.size()<20: alpha.append(0)
	while skills.size()<SKILLS.size(): skills.append(0)
	lifetime=maxf(lifetime,total)
	away(Time.get_unix_time_from_system()-cfg.get_value("nest","time",0))
func away(seconds):
	earned=floor((1.+.3*skills[70])*rate(false)*clampf(seconds,0.,28800.+14400*skills[23]+7200*skills[64])*(1.+skills[10]*.5+loot[2]*.01+(.6 if mutation==3 else 0.)))
	gain(earned)

const EGGS=["Fossil","Crystal","Volcanic","Frozen","Cosmic"]
const GIFTS=["Original shell","+50% tap DNA","+30% crew DNA","+60% offline DNA","Double boss loot"]
const FINDS=["Sun talon","Herd stone","Dream pearl","Sky lens"]
const TYPES=["Tap","Crew","Offline","Boss"]
const GRADES=["Missing","Common","Rare","Epic","Legendary"]
const MEDALS=["100 taps","First guardian","Full skeleton","Ten species","Three resets","1B DNA"]
var music=true
var bones=[0,0,0]
var loot=[0,0,0,0]
var grades=[0,0,0,0]
var badges=[false,false,false,false,false,false]
var eras=0
var mutation=0
var wins=0
var taps=0
var since=0
var lead=-1
var trip=-1
var day=-1
var due=0
func discover():
	var n=0
	for i in 20:
		if active(i): n+=1
	var checks=[taps>=100,wins>0,bones.has(5),n>=10,eras>=3,lifetime>=1e9]
	for j in 6:
		if not badges[j] and checks[j]:
			badges[j]=true
			return MEDALS[j]
	return ""
func dig(zone,n):
	for k in n:
		if bones.count(5)==3:
			shards+=1
			continue
		while bones[zone]>=5: zone=(zone+1)%3
		bones[zone]+=1
func roll():
	var idx=randi()%4
	var luck=randf()+skills[14]*.13
	var grade=1+int(luck>.54)+int(luck>.84)+int(luck>.965)
	var value=grade*10+randi_range(0,8)
	if value>loot[idx]:
		loot[idx]=value
		grades[idx]=grade
		return GRADES[grade]+" "+FINDS[idx]+" +"+str(value)+"%"
	shards+=1
	return "Spare "+FINDS[idx]+" traded for 1 shard"
func trek_seconds(zone):
	return int((1.-.15*skills[63])*(1.-.2*skills[20])*([900,3600,14400][zone] if eras<3 else [450,1800,7200][zone]))
func depart(zone,now):
	if trip>=0 or day==int(now/86400.): return false
	for i in 20:
		if active(i):
			lead=i
			day=int(now/86400.)
			trip=zone
			due=now+trek_seconds(zone)
			return true
	return false
func claim_trip(now):
	if trip<0 or now<due: return ""
	dig(trip,trip+1+skills[11]+skills[66])
	shards+=2*(trip+1)+2*skills[26]+3*skills[69]
	trip=-1
	lead=-1
	return roll()
func victory():
	wins+=1
	var n=2 if mutation==4 else 1
	shards+=n*2*(1+skills[17])
	dig((wins-1)%3,n+skills[11])
	gain((1+skills[32])*(rate(false)*90+tap()*180)*n*(1.+loot[3]*.01))
	return roll()
func fuse(i):
	if eras<5 or grades[i]==0 or shards<5: return false
	shards-=5
	loot[i]+=5
	return true

func early():
	return lifetime<500.
func slam_power():
	return 30 if skills[21] else (20 if skills[3] else (5 if early() else 10))
func hatch_hits():
	return 5 if skills[30] else (8 if skills[8] else 14)

const FIELDS=["dna","total","count","alpha","gene","rare","relic","shards","muted","tool_id","power","skills","lifetime","prestige","mastery","eras","bones","badges","loot","grades","mutation","wins","taps","trip","due","day","lead","music","since","egg","wear","lands","meat","scales","legend"]
var egg=0
var wear=0
var lands=0
var meat=0
var scales=0
var legend=false
func hardness():
	return 36+egg*9+eras*3
func land_income():
	return [0.,4.,29.,179.,1179.,8179.][lands]*multiplier()*(1+skills[67])
func stage(i):
	return int(owned(i)>=10)+int(owned(i)>=25)+int(owned(i)>=50)
func pack_save():
	var obj={}
	for k in FIELDS: obj[k]=get(k)
	var raw=JSON.stringify(obj)
	return "NEST6."+raw.sha256_text().left(16)+"."+Marshalls.utf8_to_base64(raw)
func unpack_save(code):
	if code.length()>26000: return false
	var pieces=code.strip_edges().split(".")
	if pieces.size()!=3 or pieces[0]!="NEST6": return false
	if pieces[2].length()%4!=0: return false
	var raw=Marshalls.base64_to_utf8(pieces[2])
	if raw.sha256_text().left(16)!=pieces[1]: return false
	var obj=JSON.parse_string(raw)
	if not obj is Dictionary: return false
	var limits={"lands":5,"mutation":4,"power":8,"tool_id":2,"trip":2,"lead":19,"skills":1,"relic":1,"grades":4,"bones":5,"gene":900,"mastery":1000,"alpha":420,"count":4200}
	for k in FIELDS:
		if not obj.has(k): return false
		var v=obj[k]
		var orig=get(k)
		if k=="skills" and v is Array and v.size()==36:
			while v.size()<SKILLS.size(): v.append(0)
		if orig is Array and (not v is Array or v.size()!=orig.size()): return false
		var values=v if orig is Array else [v]
		for idx in values.size():
			var x=values[idx]
			var ref=orig[idx] if orig is Array else orig
			if ref is bool:
				if not x is bool: return false
			else:
				if not (x is float or x is int) or not is_finite(x) or x<(-1 if k in ["lead","trip","day"] else 0) or x>limits.get(k,1e280): return false
				if ref is int:
					if x!=floor(x) or x>9e18: return false
					values[idx]=int(x)
		obj[k]=values if orig is Array else values[0]
	if obj.trip>=0 and obj.lead<0: return false
	for k in FIELDS: set(k,obj[k])
	return true

