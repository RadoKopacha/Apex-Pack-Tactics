extends RefCounted
const Atlas=preload("res://atlas.gd")
var NAMES:
	get: return Atlas.LIST[eras%5]
func attack_description(i):
	if i in [3,4]: return TRAITS[i]
	if Atlas.flies(eras,i): return "Dives for amber flies"
	return Atlas.ATTACKS[Atlas.form(eras,i)[1]]
func collector():
	for i in NAMES.size():
		if active(i) and Atlas.flies(eras,i): return i
	return -1
func interval(i):
	return DELAY[i]*Atlas.tempo(eras,i)
const PRICES=[30,165,560,1700,5200,16000,64000,250000,1000000,4000000,14e6,48e6,170e6,640e6,2.4e9,9e9,34e9,130e9,500e9,2e12,420,3200,32000,490000,2600000]
const DELAY=[1.25,5.,3.,30.,6.,1.4,4.,7.,3.,5.,3.,4.,2.,3.,6.,3.,5.,4.,3.,6.,1.2,3.,5.,1.5,4.]
const POWER=[1,38,51,1300,810,720,7400,49000,80000,510000,1e6,4e6,7e6,36e6,270e6,520e6,3100e6,9e9,27e9,195e9,21,299,5100,19000,164000]
const TRAITS=["Quick headbutts","Heavy tail crits","Catches amber flies","Crew speed ×2","Builds frenzy","Leaping claw","Spiked tail swing","Towering stomp","Snapping jaws","Crushing bite","Horn rush","Dome smash","Crest dash","Scythe swipe","Frill charge","Bleeding bite","Armored pounce","Whip tail","Giant claws","Titan bite","Needle bite","Shoulder spikes","Twin spine slam","Feathered pounce","Nasal horn strike"]
const GENES=["Strong claws","Prime cuts","Amber focus"]
const RELICS=["Auto tap","Amber lure","Wild plumage"]
const RARE=["Suncrest","Moonwing","Starhorn"]
const SKILLS=["Hot streak","Pack bond","Amber eyes","Hard shell","War drums","Fire rain","Deep cracks","Alpha instinct","Swift hatch","Fault line","Deep sleep","Prospector","Echo call","Long feast","Lucky find","Aftershock","Migration","Starfall","Warm shell","Quick feet","Scent trail","Hard beak","Rich diet","Long dusk","Nest song","Big lungs","Gem veins","Sharp eye","Stampede","Bright sky","Hatch song","Drumbeat","Star dust","Sun crest","Great herd","Deep time"]
const PERKS=["Heat +50%","Crew +30%","Crit window +2s","Slam ×20","Stomp +5s","Meteor DNA ×3","Crit power ×2","Alpha ×40","Hatch in 8 taps","Boss hits +1","Offline +50%","Extra fossil","Call DNA ×2","Mood +12s","Better loot","Tap +75%","Crew +75%","Boss shards ×2","Heat holds +2s","Crew speed +20%","Treks 20% faster","Slam ×30","Meals ×3 speed","Offline cap 12h","Calls charge twice","Frenzy +25","+2 trek shards","Critical DNA ×2","Rush lasts +5s","Meteor DNA ×2","Hatch in 5 taps","Aura lasts +6s","Boss DNA ×2","Tap DNA ×3","Crew DNA ×3","All DNA ×2"]
const BASE_SKILL_COSTS=[60,180,360,1200,2400,3600,10000,18000,25000,75e3,160e3,230e3,600e3,1e6,4e6,20e6,80e6,200e6,350e6,500e6,750e6,1e9,1.5e9,2e9,3e9,5e9,8e9,12e9,20e9,30e9,45e9,65e9,90e9,120e9,160e9,250e9]
var skills=[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
func skill_cost(i):
	return ceilf(BASE_SKILL_COSTS[i]*1.3)
func learn(i):
	if skills[i] or (i>=3 and not skills[i-3]) or dna<skill_cost(i): return false
	dna-=skill_cost(i)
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

func owned(i):
	return count[i]+10*alpha[i]
func multiplier():
	return (1.+.025*finds_mine.count(1))*(1.25 if eras%5==4 else 1.)*(1+skills[35])*(1.+prestige*.01)*(1.+cycle()*.1)*(1.+bones.count(5)*.25+badges.count(true)*.05)
func milestone(i,extra=0):
	var tier=floori((owned(i)+extra)/25.)
	return 1. if tier==0 else 2.*pow(1.25,tier-1)
func rank_cost(i):
	return ceilf(pow(1.65,mastery[i]))
func rank(i):
	if not skills[i+6] or shards<rank_cost(i): return false
	shards-=rank_cost(i)
	mastery[i]+=1
	return true
func cycle():
	return floori(eras/5.)
func collected():
	var found=0
	for i in NAMES.size():
		if active(i): found+=1
	return found
func next_goal():
	return Atlas.TARGETS[eras%5]
func progress():
	return minf(clampf(total/next_goal(),0.,1.),collected()/20.)
func available():
	return prestige+reward()
func threshold(level):
	return next_goal()*pow(level/10.,3.)
func ready_to_ascend():
	return total>=next_goal() and collected()==20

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
func price(i,extra=0):
	return ceilf(1.3*PRICES[i]*pow(1.15,owned(i)+extra))
func cost(i):
	return ceilf(1.3*[110,260,440][i]*pow([2.6,1.9,1.75][i],gene[i]))
func active(i):
	return count[i]+alpha[i]>0
func strength(i,extra=0):
	return (1.+meat*.01)*(1+2*skills[34])*(1.+loot[1]*.01+skills[16]*.75+(.3 if mutation==2 else 0.))*(count[i]+extra+alpha[i]*(25+15*skills[7]))*POWER[i]/pow(maxf(1.,PRICES[i]/10000.),0.4)*Atlas.tempo(eras,i)*pow(1.4,mini(3,gene[1]))*pow(1.05,maxi(0,gene[1]-3))*(1.+rare[1]*.2)*(1.+skills[1]*.3)*milestone(i,extra)*multiplier()*pow(1.1,mastery[1])
func tap():
	return (1.35 if eras%5==2 else 1.)*(1+2*skills[33])*(1.+loot[0]*.01+skills[15]*.75+(.5 if mutation==1 else 0.))*pow(2.,mini(4,gene[0]))*pow(1.32,maxi(0,gene[0]-4))*(1.+rare[0]*.25)*multiplier()*pow(1.1,mastery[0])
func combo():
	return 4 if heat>=.99 else (2 if heat>=.45 else 1)
func speed(i):
	return (1.2 if eras%5==1 else 1.)*(1.+.2*skills[19])*(2+skills[22] if mood[i]>0 else 1)*(2 if aura>0 else 1)*(3 if rush>0 else 1)*(1.5 if burst>0 else 1)
func rate(live=true):
	var r=relic[0]*tap()+land_income()
	for i in NAMES.size(): r+=strength(i)/interval(i)*(speed(i) if live else (1.2 if eras%5==1 else 1))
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
	if not ready_to_ascend(): return 0.
	var levels=floor(pow(total/next_goal(),1./3.)*10.)
	if threshold(levels+1.)<=total: levels+=1.
	elif threshold(levels)>total: levels-=1.
	return maxf(10.,levels)
func reset():
	if reward()<1: return
	var claim=reward()
	shards+=claim
	prestige+=claim
	eras+=1
	lead=-1 if trip<0 else lead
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
	# ConfigFile decimal text rounds large balances. Preserve every bit of these doubles.
	cfg.set_value("nest","exact",var_to_bytes([dna,total,lifetime,Time.get_unix_time_from_system()]))
	cfg.set_value("nest","time",Time.get_unix_time_from_system())
	cfg.save("user://nest.cfg")
func restore():
	var cfg=ConfigFile.new()
	if cfg.load("user://nest.cfg")!=OK: return
	for k in FIELDS:
		set(k,cfg.get_value("nest",k,get(k)))
	var stamp=cfg.get_value("nest","time",0)
	if cfg.has_section_key("nest","exact"):
		var exact=bytes_to_var(cfg.get_value("nest","exact"))
		if exact is Array and exact.size()==4:
			dna=exact[0]
			total=exact[1]
			lifetime=exact[2]
			stamp=exact[3]
	normalize_roster()
	while skills.size()<36: skills.append(0)
	lifetime=maxf(lifetime,total)
	away(Time.get_unix_time_from_system()-stamp)
func away(seconds):
	earned=floor(rate(false)*clampf(seconds,0.,28800.+14400*skills[23])*(1.+skills[10]*.5+loot[2]*.01+(.6 if mutation==3 else 0.)))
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
var trek_age=0
var trip=-1
var day=-1
var due=0
func discover():
	var n=0
	for i in NAMES.size():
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
func depart(zone,now):
	if trip>=0 or day==int(now/86400.): return false
	for i in NAMES.size():
		if active(i):
			lead=i
			trek_age=eras%5
			day=int(now/86400.)
			trip=zone
			due=now+int((1.-.2*skills[20])*([900,3600,14400][zone] if eras<3 else [450,1800,7200][zone]))
			return true
	return false
func claim_trip(now):
	if trip<0 or now<due: return ""
	dig(trip,trip+1+skills[11])
	shards+=2*(trip+1)+2*skills[26]
	trip=-1
	lead=-1
	return roll()
func victory():
	wins+=1
	var n=2 if mutation==4 else 1
	shards+=n*2*(1+skills[17])
	dig((wins-1)%3,n+skills[11])
	gain((1+skills[32])*(rate(false)*45+tap()*90)*n*(1.+loot[3]*.01))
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

const FIELDS=["dna","total","count","alpha","gene","rare","relic","shards","muted","tool_id","power","skills","lifetime","prestige","mastery","eras","bones","badges","loot","grades","mutation","wins","taps","trip","due","day","lead","music","since","egg","wear","lands","meat","scales","legend","depth","dig_end","dig_start","dig_zone","trek_age","stone","miners","shaft","stamp_mine","work_mine","finds_mine"]
var egg=0
var wear=0
var lands=0
var meat=0
var scales=0
var legend=false
func hardness():
	return 36+egg*9+eras*3
func land_income():
	return [0.,4.,29.,179.,1179.,8179.][lands]*multiplier()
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
	for key in mine_defaults:
		if not obj.has(key): obj[key]=mine_defaults[key]
	var limits={"miners":50,"shaft":100000000,"work_mine":1e9,"stamp_mine":1e11,"stone":1e15,"finds_mine":1,"lands":5,"mutation":4,"power":8,"tool_id":2,"trip":2,"lead":24,"trek_age":4,"dig_zone":2,"depth":100000000,"skills":1,"relic":1,"grades":4,"bones":5,"gene":900,"mastery":1000,"alpha":420,"count":4200}
	for k in ["depth","dig_end","dig_start","dig_zone","trek_age"]:
		if not obj.has(k): obj[k]=0
	for k in ["count","alpha"]:
		if obj.get(k) is Array and obj[k].size() not in [20,25]: return false
	for k in FIELDS:
		if not obj.has(k): return false
		var v=obj[k]
		var orig=get(k)
		if orig is Array and (not v is Array or (k not in ["count","alpha"] and v.size()!=orig.size())): return false
		var values=v if orig is Array else [v]
		for idx in values.size():
			var x=values[idx]
			var ref=0 if k in ["count","alpha"] else (orig[idx] if orig is Array else orig)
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
	normalize_roster()
	return true

const AGES=["Triassic","Jurassic","Cretaceous","Ice Age","Lost World"]
const ERA_PERKS=["+1 shard per dig","Crew speed +20%","Tap DNA +35%","Double dig shards","All DNA +25%"]
var depth=0
var dig_start=0
var dig_end=0
var dig_zone=0
func dig_time():
	return ceili((120.+86280.*depth/(depth+180.)+depth*15.))
func dig_shards():
	return (1+floori(depth/3.))*(2 if eras%5==3 else 1)+int(eras%5==0)
func excavate(stamp,zone):
	if dig_end==0:
		dig_start=stamp
		dig_end=stamp+dig_time()
		dig_zone=zone
		return "Hunters started digging"
	if stamp<dig_end: return ""
	var award=dig_shards()
	var before=bones.count(5)
	var full=before==3
	dig(dig_zone,1)
	shards+=award
	depth+=1
	dig_start=0
	dig_end=0
	return ("Spare fossil" if full else ("Skeleton complete!" if bones.count(5)>before else "Museum fossil"))+"   +"+str(award+int(full))+" shards"

func normalize_roster():
	# Older Wilds purchases move to the closest priced active tiers.
	var equivalents=[2,4,6,8,9]
	for units in [count,alpha]:
		while units.size()<20: units.append(0)
		for j in range(20,mini(25,units.size())):
			units[equivalents[j-20]]+=units[j]
		units.resize(20)
	if lead>=20: lead=equivalents[lead-20]
var mine_defaults={"stone":0,"miners":[1,1,1,1],"shaft":0,"stamp_mine":0,"work_mine":0.0,"finds_mine":[0,0,0,0,0,0]}
var stone=0
var miners=[1,1,1,1]
var shaft=0
var stamp_mine=0
var work_mine=0.
var finds_mine=[0,0,0,0,0,0]
const STRATA=[0,50,150,400,800,1500]
func strata():
	return STRATA.bsearch(shaft,false)-1
func cut_cost():
	return 6.+shaft*.28
func force_mine():
	return (1.+.28*(miners[0]-1))*(1.+.07*(miners[3]-1))
func stone_cost(i):
	return ceili([20,28,40,65][i]*pow(1.38,miners[i]-1))
func advance_mine(t):
	if not stamp_mine or t<=stamp_mine: return
	work_mine+=minf(t-stamp_mine,604800.)*force_mine()
	stamp_mine=t
	var start=shaft
	var a=cut_cost()-.14
	var steps=floori((sqrt(a*a+.56*work_mine)-a)/.28+.00000001)
	if steps<=0: return
	work_mine=maxf(0.,work_mine-steps*(a+.14*steps))
	shaft+=steps
	stone+=steps*(3+miners[1])
	var period=maxi(15,65-miners[1]*5)
	var fossils=floori(float(shaft)/period)-floori(float(start)/period)
	if fossils: dig(start%3,fossils)
	var rare=maxi(18,110-miners[2]*10)
	var amber=floori(float(shaft)/rare)-floori(float(start)/rare)
	if amber:
		shards+=amber
		gain(amber*maxf(100.,rate(false)*15.))
	for i in 6:
		if shaft>=STRATA[i]+10 and not finds_mine[i]:
			finds_mine[i]=1
			shards+=i+1
func train_mine(i,t):
	advance_mine(t)
	if miners[i]>=50 or stone<stone_cost(i): return false
	stone-=stone_cost(i)
	miners[i]+=1
	return true
