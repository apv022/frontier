extends Node
var players={}
var stride_time=0.
var rng=RandomNumberGenerator.new()
func _ready():
	if AudioServer.get_driver_name()=="Dummy": return
	for sound in ["wind","step","splash","swing","build","hit"]:
		var player=AudioStreamPlayer.new()
		player.stream=load("res://sound/"+sound+".wav")
		add_child(player)
		players[sound]=player
		player.volume_db=-13
		if sound=="wind":
			player.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			player.stream.loop_end=int(player.stream.get_length()*player.stream.mix_rate)
			player.volume_db=-60
			player.play()
func cue(kind):
	if not players: return
	var p=players[kind]
	p.pitch_scale=rng.randf_range(.86,1.13)
	p.play()
func tick(g,dt):
	if not players: return
	var level=-45 if g.indoors or g.screen!="play" else (-18 if g.wing.visible else -28)
	players.wind.volume_db=move_toward(players.wind.volume_db,level,dt*23)
	stride_time-=dt
	if g.motion.length()>1 and (g.wet or g.grounded or g.aboard) and not g.climbing and stride_time<=0:
		if g.wet or g.aboard:
			cue("splash")
			stride_time=.61
		else:
			cue("step")
			stride_time=.35 if g.motion.length()<7 else .24
