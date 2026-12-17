extends RefCounted
const NAMES=["Compsognathus","Ankylosaurus","Pterosaur","Triceratops","Parasaurolophus"]
const PRICES=[12,95,360,1250,4000]
const DELAY=[1.25,5.,3.,30.,6.]
const POWER=[1,38,51,1300,810]
const TRAITS=["Quick headbutts","Heavy tail crits","Catches amber flies","Crew speed ×2","Builds frenzy"]
const GENES=["Strong claws","Prime cuts","Amber focus"]
const RELICS=["Auto tap","Amber lure","Neon plumage"]
const RARE=["Suncrest","Moonwing","Starhorn"]
const SKILLS=["Hot streak","Pack bond","Amber eyes","Hammer claw","War drums","Fire rain","Deep cracks","Alpha instinct","Swift hatch"]
const PERKS=["Heat +50%","Crew +30%","Crit window +2s","Slam ×20","Stomp +5s","Meteor DNA ×3","Crit power ×2","Alpha ×40","Hatch in 8 taps"]
const COSTS=[60,180,360,1200,2400,3600,10000,18000,25000]
var skills=[0,0,0,0,0,0,0,0,0]
func learn(i):
	if skills[i] or (i>=3 and not skills[i-3]) or dna<COSTS[i]: return false
	dna-=COSTS[i]
	skills[i]=1
	return true
var dna=0.
var total=0.
var count=[0,0,0,0,0]
var alpha=[0,0,0,0,0]
var gene=[0,0,0]
var rare=[0,0,0]
var relic=[0,0,0]
var shards=0
var muted=false
var phase=[0.,0.,0.,0.,0.]
var mood=[0.,0.,0.,0.,0.]
var aura=0.
var rush=0.
var frenzy=0
var burst=0.
var auto=0.
var heat=0.
var idle=0.
var earned=0.
func price(i):
	return ceilf(PRICES[i]*pow(1.16,count[i]+10*alpha[i]))
func cost(i):
	return ceilf([30,130,220][i]*pow(2.15,gene[i]))
func active(i):
	return count[i]+alpha[i]>0
func strength(i):
	return (count[i]+alpha[i]*(25+15*skills[7]))*POWER[i]*pow(1.4,gene[1])*(1.+rare[1]*.2)*(1.+skills[1]*.3)
func tap():
	return pow(2.,gene[0])*(1.+rare[0]*.25)
func combo():
	return 4 if heat>=.99 else (2 if heat>=.45 else 1)
func speed(i):
	return (2 if mood[i]>0 else 1)*(2 if aura>0 else 1)*(3 if rush>0 else 1)*(1.5 if burst>0 else 1)
func rate(live=true):
	var r=relic[0]*tap()
	for i in 5: r+=strength(i)/DELAY[i]*(speed(i) if live else 1)
	return r
func gain(n):
	dna+=n
	total+=n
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
	return int(sqrt(total/50000.))
func reset():
	if reward()<1: return
	shards+=reward()
	dna=0.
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
	for k in ["dna","total","count","alpha","gene","rare","relic","shards","muted","skills"]:
		cfg.set_value("nest",k,get(k))
	cfg.set_value("nest","time",Time.get_unix_time_from_system())
	cfg.save("user://nest.cfg")
func restore():
	var cfg=ConfigFile.new()
	if cfg.load("user://nest.cfg")!=OK: return
	for k in ["dna","total","count","alpha","gene","rare","relic","shards","muted","skills"]:
		set(k,cfg.get_value("nest",k,get(k)))
	away(Time.get_unix_time_from_system()-cfg.get_value("nest","time",0))
func away(seconds):
	earned=floor(rate(false)*clampf(seconds,0.,28800.))
	gain(earned)
