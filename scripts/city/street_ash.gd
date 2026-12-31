class_name MistbornStreetAsh
extends Node

## The ash of the day (director 2026-12-31): it falls until the mist rises and lies wherever nobody has
## swept since. The crews (crowd.gd) clear what they pass over; those you do not see have finished by
## nightfall. Where nobody cleans, the street already is ash (assets/city/ground.png). Only to be seen.
## The map keeps, for each place, how much had fallen when it was last swept; the shader subtracts.

const SIDE := 1024
const SPAN := 1704.0                       # as LAMP_SPAN and LAMP_CENTER in city_painted.gdshader
const CENTER := Vector2(-358.0, -98.0)
const BROOM := 2.4                         # (m) round each sweeper

var fallen := 0.0
var _paint: ShaderMaterial
var _smoke: ShaderMaterial
var _swept := Image.create(SIDE, SIDE, false, Image.FORMAT_R8)
var _sheet: ImageTexture
var _dirty := false
var _wait := 0.0
var _time: MistbornDayClock

func setup(paint: ShaderMaterial, smoke: ShaderMaterial) -> void:
	_paint = paint
	_smoke = smoke
	_sheet = ImageTexture.create_from_image(_swept)
	_paint.set_shader_parameter("swept", _sheet)

## Somebody passes the broom at `p`.
func sweep(p: Vector3) -> void:
	var c := ((Vector2(p.x, p.z) - CENTER) / SPAN + Vector2(0.5, 0.5)) * SIDE
	var r := BROOM * SIDE / SPAN
	for y in range(floori(c.y - r), ceili(c.y + r) + 1):
		for x in range(floori(c.x - r), ceili(c.x + r) + 1):
			if x >= 0 and y >= 0 and x < SIDE and y < SIDE and Vector2(x + 0.5, y + 0.5).distance_to(c) <= r:
				_swept.set_pixel(x, y, Color(fallen, 0.0, 0.0))
	_dirty = true

## How much new ash lies at `p`, 0..1.
func lying_at(p: Vector3) -> float:
	var c := ((Vector2(p.x, p.z) - CENTER) / SPAN + Vector2(0.5, 0.5)) * SIDE
	return maxf(fallen - maxf(_swept.get_pixel(clampi(int(c.x), 0, SIDE - 1), clampi(int(c.y), 0, SIDE - 1)).r, _done()), 0.0)

## What the other crews have finished by now.
func _done() -> float:
	return smoothstep(MistbornDayClock.AFTERNOON, 1300.0, _time.hour) if _time.hour < MistbornDayClock.STARTS[3] else 1.0

func _process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 1.0
	if _time == null:
		_time = MistbornDayClock.of(get_tree())
	if _time == null or not _time.running:
		return
	var h := _time.hour
	var now := smoothstep(-150.0, 1250.0, h) if h > 110.0 and h < 1500.0 else 0.0
	if now < fallen:  # a new day
		_swept.fill(Color.BLACK)
		_dirty = true
	fallen = now
	if _dirty:
		_dirty = false
		_sheet.update(_swept)
	_paint.set_shader_parameter("ash_fallen", fallen)
	_paint.set_shader_parameter("ash_done", _done())
	# The forges burn while there are hands to feed them.
	_smoke.set_shader_parameter("forges", 0.35 + 0.65 * smoothstep(120.0, 260.0, h) * (1.0 - smoothstep(1100.0, 1300.0, h)))
