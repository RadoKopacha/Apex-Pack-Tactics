extends Node
var clips=[]
var pool=[]
var cursor=0
var rest=0.
func _ready():
	for i in 8:
		var player=AudioStreamPlayer.new()
		add_child(player)
		pool.append(player)
	var rng=RandomNumberGenerator.new()
	rng.seed=502
	for i in 4:
		var bytes=PackedByteArray()
		var n=[3500,7800,10800,9800][i]
		bytes.resize(n*2)
		var prev=0.
		for j in n:
			var t=j/22050.
			var noise=rng.randf_range(-1.,1.)
			var tick=(noise-prev)*.22*(exp(-340*t)+.64*exp(-600*absf(t-.012)))
			prev=noise
			var x=tick+(.43*sin(TAU*505*t)+.29*sin(TAU*871*t)+.15*sin(TAU*1620*t))*exp(-60*t)
			if i==2:
				x=tick+(.48*sin(TAU*(86+88*exp(-28*t))*t)+.19*noise*exp(-18*t)+.15*sin(TAU*236*t))*exp(-10*t)
			if i==1 or i==3:
				x=tick*.6
				for m in 3:
					var d=t-m*.056
					if d>=0: x+=.28*sin(TAU*[659,988,1319][m]*d*(1.2 if i==3 else 1.))*exp(-19*d)
			bytes.encode_s16(j*2,int(clampf(x,-1.,1.)*29500))
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		wav.data=bytes
		clips.append(wav)
	for path in ["res://bellow.wav","res://loon.wav"]:
		if ResourceLoader.exists(path): clips.append(load(path))
	if clips.size()==6: print("NEST_AUDIO")
	prepare_music()
func play(i,pitch=1.,db=-7.):
	if i>=clips.size(): return
	var player=pool[cursor]
	cursor=(cursor+1)%pool.size()
	player.stream=clips[i]
	player.pitch_scale=pitch*randf_range(.94,1.055)
	player.volume_db=db
	player.play()
func voice(i,force=false):
	if i>=10: i=[9,0,5,4,3,5,1,7,4,9,0,6,7,5,9][i-10]
	var now=Time.get_ticks_msec()*.001
	if not force and (now<rest or (i==0 and randf()>.12)): return
	rest=now+5.
	play([5,4,5,4,5,5,4,5,4,4][i],[1.55,1.12,1.23,.81,.72,1.8,1.32,.56,1.04,.69][i],-10.)

var tracks=[]
var music=AudioStreamPlayer.new()
var beat=0
var timer=0.
func score(stage,enabled,dt):
	if not music.get_parent():
		add_child(music)
		music.volume_db=-17
	if not enabled:
		if music.playing: music.stop()
		return
	if music.stream!=tracks[stage]:
		music.stream=tracks[stage]
		music.max_polyphony=5
	timer-=dt
	if timer>0: return
	timer=[.36,.24,.55][stage]
	var melody=[[0,7,12,16,14,7,9,4,5,12,17,16,12,9,7,4],[-5,2,-5,7,3,2,-2,2,-5,10,7,3,0,-2,-5,2],[0,12,7,19,15,12,10,7,3,15,10,22,19,15,12,7]][stage]
	music.pitch_scale=pow(2.,melody[beat%16]/12.)
	music.play()
	beat+=1

func prepare_music():
	if tracks.is_empty():
		for j in 3:
			var clip=AudioStreamWAV.new()
			clip.mix_rate=16000
			clip.format=AudioStreamWAV.FORMAT_16_BITS
			var decay=[8.,6.,4.][j]
			var buf=PackedByteArray()
			buf.resize(25600)
			for k in 12800:
				var t=k/16000.
				var a=t*TAU*220
				var sample=0.
				match j:
					0: sample=sin(a)+.38*sin(a*3.01)
					1: sample=.65*sin(a*.5)+.28*sin(a)+.1*sin(3*a)
					2: sample=sin(a)+.24*sin(a*2.005)
				buf.encode_s16(k*2,int(sample*14500*exp(-t*decay)*minf(1.,t*70)*(1.-t/.8)))
			clip.data=buf
			tracks.append(clip)
