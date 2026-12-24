class_name MistbornBlows

## Blows and what they do to a man: the clips of assets/characters/combate.res (made by tools/golpes)
## and what each one says about itself.
## A blow: `contact`, the second its fist lands; `far`, metres between the two bodies then; `hand`;
## `spot`, where on him (x to his left, z towards you); `against`, the clip he answers with; `stays`,
## seconds the fist rests there. What it does to him (Hit_*): `speed`, m/s at which it moves him.
const LIBRARY := preload("res://assets/characters/combate.res")

static func about(clip: StringName, what: StringName, otherwise: Variant = 0.0) -> Variant:
	return LIBRARY.get_animation(clip).get_meta(what, otherwise) if LIBRARY.has_animation(clip) else otherwise

## Weight (director 2026-12-24, measured on God of War Ragnarök): where a blow lands the two bodies
## almost stop for an instant and pick up their pace again, while the rest of the world goes on.
const DRAG_PACE := 0.08
const DRAG_OUT := 0.058

## How fast a body goes with `left` seconds of drag to go.
static func drag_rate(left: float) -> float:
	return lerpf(1.0, DRAG_PACE, smoothstep(0.0, DRAG_OUT, left))
