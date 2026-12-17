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
func play(i,pitch=1.,db=-7.):
	if i>=clips.size(): return
	var player=pool[cursor]
	cursor=(cursor+1)%pool.size()
	player.stream=clips[i]
	player.pitch_scale=pitch*randf_range(.94,1.055)
	player.volume_db=db
	player.play()
func voice(i,force=false):
	var now=Time.get_ticks_msec()*.001
	if not force and (now<rest or (i==0 and randf()>.12)): return
	rest=now+5.
	play([5,4,5,4,5,5,4,5,4,4][i],[1.55,1.12,1.23,.81,.72,1.8,1.32,.56,1.04,.69][i],-10.)
