extends Node
var g
var l
var s
var cycle=-1
const TYPES=["clear","clear","rain","clear","storm","clear","rain","clear"]
func init(game):
	g=game
	l=g.land
	s=g.state
	if not s.has("weather_mode"): s.weather_mode="auto"
	if not s.has("relics"): s.relics={}
	update()
func update():
	var block=floori(s.time/4.)
	if cycle!=block:
		cycle=block
		s.weather=TYPES[absi(hash(Vector2i(block,l.map_seed)))%TYPES.size()] if s.weather_mode=="auto" else s.weather_mode
		if block<3 and s.weather_mode=="auto": s.weather="clear"
func set_weather(mode):
	s.weather_mode=mode
	cycle=-1
	update()
func light():
	var h=fmod(s.time,24.)
	var angle=(h-6.)*TAU/24
	var daylight=smoothstep(-.26,.29,sin(angle))
	l.sun.light_energy=.18+.51*daylight
	l.sun.rotation_degrees.x=-18-28*maxf(0,sin(angle))
	l.sun.light_color=Color("7485d5").lerp(Color("ffdda6"),daylight)
	l.env.ambient_light_energy=.29+.28*daylight
	l.env.background_energy_multiplier=.52+.48*daylight
	var mat=l.env.sky.sky_material
	mat.set_shader_parameter("daylight",daylight)
	mat.set_shader_parameter("solar_angle",angle)
