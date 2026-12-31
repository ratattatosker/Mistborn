class_name CityLandmarks
extends CityGothic

## The buildings of Luthadel that are one of a kind or nearly: the keeps of the Great Houses, the halls
## of the Ministry, the tower of each quarter, bridges, gates and the wall; and House Venture's
## grounds, where the heist happens (scripts/mission/), in fixed coordinates.

const BREAKABLE := preload("res://scripts/metals/breakable_prop.gd")
const SIGNS := preload("res://assets/paint/signs.png")
## The river is waded, not swum: its bed is a little over a metre down.
const RIVER_BED := -1.1
const WALL_HEIGHT := 26.0
const WALL_THICK := 9.0
const DESK := Vector3(-33.0, 0.95, -372.0)  # of the counting house

var _lamp_base := {}  # small lamps: less than a street lantern from the start
var _lamp_scale := {}
var oak_chamber: MistbornOakChamber
var sky_watches: Array[MistbornSkyWatch] = []
## Director 2026-12-18: the only restricted zone for now, House Venture's walled grounds.
var venture_zone: MistbornRestrictedZone

# ===================================================================== squares

## The fountain where the Lord Ruler's justice is done: the water ran red more than once.
func _fountain(c: Vector3) -> void:
	var mass := _mass_at(c)
	var stone := Color(0.50, 0.47, 0.43)
	_drum(mass, c, 9.0, 9.0, 0.3, stone.darkened(0.1), 24)
	for k in 16:
		var out := Vector3.BACK.rotated(Vector3.UP, TAU * float(k) / 16.0)
		_block(mass, c + out * 7.2 + Vector3.UP * 0.75, Vector3(2.95, 0.9, 0.6), stone, atan2(out.x, out.z))
	mass.cylinder(c + Vector3.UP * 0.3, 7.0, 7.0, 0.45, 24, Color(0.20, 0.13, 0.12), KIND_GLASS)
	_drum(mass, c, 1.5, 1.1, 4.2, stone, 10)
	mass.cylinder(c + Vector3.UP * 3.6, 0.6, 3.4, 0.9, 16, stone.lightened(0.06), KIND_PAINT, true)
	_col_cylinder(c + Vector3.UP * 3.9, 3.2, 0.6)
	mass.cylinder(c + Vector3.UP * 4.5, 0.45, 0.3, 4.0, 8, IRON, KIND_METAL)
	mass.pyramid(c + Vector3.UP * 8.5, 0.0, 1.1, 1.1, 2.2, IRON, KIND_METAL)
	_new_anchor("Fuente", "Surtidor de hierro", c + Vector3.UP * 7.2, Vector3(1.2, 6.4, 1.2), Vector3(0.7, 6.0, 0.7)).carries = MistbornTargetable.MOST_CARRIES

## Iron obelisk on a stepped plinth, with four braziers.
func _obelisk(c: Vector3) -> void:
	var mass := _mass_at(c)
	_block(mass, c + Vector3.UP * 0.6, Vector3(12, 1.2, 12), Color(0.52, 0.48, 0.43))
	_block(mass, c + Vector3.UP * 1.8, Vector3(8, 1.2, 8), Color(0.48, 0.44, 0.40))
	mass.box(c + Vector3.UP * 9.4, Vector3(3.2, 14.0, 3.2), Color(0.20, 0.20, 0.22), KIND_METAL)
	mass.pyramid(c + Vector3.UP * 16.4, 0.0, 3.2, 3.2, 3.2, Color(0.22, 0.22, 0.24), KIND_METAL)
	_col_box(c + Vector3.UP * 9.4, Vector3(3.2, 14.0, 3.2))
	_new_anchor("Monumento", "Obelisco de hierro", c + Vector3.UP * 13.0, Vector3(3.6, 7.0, 3.6))
	_new_anchor("Monumento", "Base del obelisco", c + Vector3.UP * 4.5, Vector3(3.6, 3.0, 3.6))
	for corner: Vector3 in [Vector3(5, 1.2, 5), Vector3(-5, 1.2, 5), Vector3(5, 1.2, -5), Vector3(-5, 1.2, -5)]:
		_brazier(c + corner)

var _ink: ShaderMaterial = null

## The heavy black line of what stands out: statues and whatever can be pushed.
func _outline() -> ShaderMaterial:
	if _ink == null:
		_ink = ShaderMaterial.new()
		_ink.shader = preload("res://scripts/characters/outline.gdshader")
	return _ink

const COPPER := Color(0.42, 0.22, 0.12)

## The Fourwell crossroads (director 2026-12-31, from the books): four wells, and a copper fountain with the
## Lord Ruler in armour and the Deepness dead at his feet. Its copper can be pushed and pulled.
func _four_wells(c: Vector3) -> void:
	for k in 4:
		_courtyard_well(c + Vector3(0.0, 0.0, -10.1).rotated(Vector3.UP, -PI * 0.25 - PI * 0.5 * float(k)))
	var mass := _mass_at(c)
	var stone := Color(0.50, 0.47, 0.44)
	_drum(mass, c, 5.2, 5.2, 0.25, stone.darkened(0.1), 24)
	for k in 12:
		var out := Vector3.BACK.rotated(Vector3.UP, TAU * float(k) / 12.0)
		_block(mass, c + out * 4.1 + Vector3.UP * 0.65, Vector3(2.3, 0.8, 0.45), stone, atan2(out.x, out.z))
	mass.cylinder(c + Vector3.UP * 0.25, 3.95, 3.95, 0.4, 20, Color(0.05, 0.05, 0.06), KIND_GLASS)
	_drum(mass, c, 1.7, 1.5, 2.2, COPPER, 12, KIND_METAL)
	mass.cylinder(c + Vector3.UP * 2.2, 1.9, 1.75, 0.35, 12, COPPER, KIND_METAL)
	_lord_ruler(c + Vector3.UP * 2.55, 0.0)
	_col_cylinder(c + Vector3.UP * 2.5, 0.9, 5.0)
	_new_anchor("Estatua", "Lord Legislador de cobre", c + Vector3.UP * 5.0, Vector3(1.8, 5.0, 1.8), Vector3(1.2, 4.6, 1.2)).carries = MistbornTargetable.MOST_CARRIES

func _lord_ruler(p: Vector3, yaw: float, size := 1.0) -> void:
	var statue: Node3D = preload("res://assets/props/lord_ruler.glb").instantiate()
	for m: MeshInstance3D in statue.find_children("*", "MeshInstance3D", true, false):
		m.material_override = _material
		m.material_overlay = _outline()
		m.visibility_range_end = 260.0 * size
	statue.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), p)
	add_child(statue)

func _brazier(p: Vector3) -> void:
	var mass := _mass_at(p)
	mass.cylinder(p, 0.25, 0.25, 1.4, 6, IRON, KIND_METAL)
	mass.cylinder(p + Vector3.UP * 1.4, 0.3, 0.75, 0.5, 8, IRON, KIND_METAL)
	mass.cylinder(p + Vector3.UP * 1.75, 0.55, 0.55, 0.1, 8, Color(0.62, 0.16, 0.05), KIND_GLOW)
	_fires.append(p + Vector3.UP * 1.8)
	_new_anchor("Brasero", "Brasero de hierro", p + Vector3.UP * 1.2, Vector3(1.4, 2.0, 1.4), Vector3(0.6, 1.9, 0.6))
	_lamp_positions.append(p + Vector3.UP * 2.6)

const METAL_NAMES := {"Acero": 0, "Hierro": 1, "Peltre": 2, "Estaño": 3, "Cinc": 4, "Latón": 5, "Cobre": 6, "Bronce": 7}

## A standing stone with the symbol of the metal that names the square, in iron.
func _metal_stone(c: Vector3, metal: String) -> void:
	var mass := _mass_at(c)
	_drum(mass, c, 5.0, 5.0, 0.4, Color(0.46, 0.43, 0.39), 16)
	_block(mass, c + Vector3.UP * 0.9, Vector3(4.6, 1.0, 2.6), Color(0.42, 0.39, 0.36))
	_block(mass, c + Vector3.UP * 4.4, Vector3(3.6, 6.0, 1.0), Color(0.34, 0.32, 0.31))
	mass.gable(c + Vector3.UP * 7.4, 0.0, 3.8, 1.2, 0.8, IRON, IRON)
	for side: float in [-1.0, 1.0]:
		_metal_sign(metal, c + Vector3(0.0, 4.9, side * 0.56), Vector3(0.0, 0.0, side), 1.5)
	_new_anchor("Estela", "Símbolo de hierro", c + Vector3.UP * 5.2, Vector3(3.2, 4.4, 1.4), Vector3.ZERO)

## The symbol of a metal, wrought in iron on a wall that faces `n`.
func _metal_sign(metal: String, p: Vector3, n: Vector3, radius: float) -> void:
	if not METAL_NAMES.has(metal):
		return
	var sign_quad := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * radius * 2.0
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = SIGNS
	paint.albedo_color = Color(0.72, 0.70, 0.66)
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.alpha_scissor_threshold = 0.45
	paint.uv1_scale = Vector3(1.0 / 8.0, 1.0 / float(SIGNS.get_height() * 8 / SIGNS.get_width()), 1.0)
	paint.uv1_offset = Vector3(float(METAL_NAMES[metal]) / 8.0, 0.0, 0.0)
	paint.metallic = 0.5
	paint.roughness = 0.5
	quad.material = paint
	sign_quad.mesh = quad
	sign_quad.position = p
	sign_quad.rotation.y = atan2(n.x, n.z)
	sign_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign_quad.visibility_range_end = 220.0
	add_child(sign_quad)

# ===================================================================== bridges

## A deck from bank to bank. Over the river it stands on stone piers, with an iron arch on each side of
## every span: on foot it is the way across, and in the air its arches are nearly all the metal there is.
func _bridge(from: Vector2, to: Vector2, width: float) -> void:
	var length := from.distance_to(to) + 8.0
	var along := (to - from).normalized()
	var yaw := atan2(-along.y, along.x)
	var b := Basis(Vector3.UP, yaw)
	var c := LuthadelPlan.on_ground((from + to) * 0.5)
	var spans := maxi(1, roundi(length / 26.0))
	var span := length / float(spans)
	var stone := Color(0.42, 0.39, 0.36)
	for i in spans:
		var s := c + b.x * (-length * 0.5 + span * (float(i) + 0.5))
		var mass := _mass_at(s)
		var detail := _detail_at(s)
		_block(mass, s + Vector3.UP * 0.25, Vector3(span + 0.05, 0.5, width), Color(0.36, 0.32, 0.28), yaw)
		mass.box(s + Vector3.UP * 0.52, Vector3(span, 0.06, width - 2.4), Color(0.33, 0.30, 0.28), KIND_PAINT, yaw)
		if i > 0:
			_block(mass, s - b.x * span * 0.5 + Vector3.UP * (RIVER_BED * 0.5 - 0.1), Vector3(3.0, -RIVER_BED + 0.2, width + 3.0), stone, yaw)
		for side: float in [-1.0, 1.0]:
			var edge := s + b.z * (side * (width * 0.5 + 0.1))
			_col_box(edge + Vector3.UP * 0.95, Vector3(span, 0.9, 0.3), b)
			detail.box(edge + Vector3.UP * 1.4, Vector3(span, 0.12, 0.12), IRON, KIND_METAL, yaw)
			for k in 8:
				var x0 := (float(k) / 8.0 - 0.5) * span
				var x1 := (float(k + 1) / 8.0 - 0.5) * span
				var y0 := 0.5 + sin(PI * float(k) / 8.0) * span * 0.2
				var y1 := 0.5 + sin(PI * float(k + 1) / 8.0) * span * 0.2
				var slope := Vector2(x1 - x0, y1 - y0)
				detail.box_basis(edge + b.x * ((x0 + x1) * 0.5) + Vector3.UP * (y0 + y1) * 0.5, b * Basis(Vector3.BACK, slope.angle()), Vector3(slope.length() + 0.1, 0.35, 0.35), IRON, KIND_METAL)
				detail.box(edge + b.x * x0 + Vector3.UP * (y0 * 0.5 + 0.25), Vector3(0.18, maxf(y0 - 0.5, 0.9), 0.18), IRON, KIND_METAL, yaw)
			_new_anchor("Puente", "Arco del puente de hierro", edge + Vector3.UP * (0.5 + span * 0.17), Vector3(span * 0.5, 2.0, 0.8), Vector3.ZERO, false, yaw)
	for end: float in [-1.0, 1.0]:
		for side: float in [-1.0, 1.0]:
			_lamp(c + b.x * (end * (length * 0.5 + 1.0)) + b.z * (side * (width * 0.5 + 1.2)), b.z * side)
	_guard_post(c + b.x * (length * 0.5), yaw + PI * 0.5, width * 0.5 - 1.6, 1.0)

# ===================================================================== keeps and halls


## The square tower in the middle of a keep: the lookout of its quarter, flat, with a fire on top.
func _keep_tower(c: Vector3, yaw: float, s: float, keep_name: String) -> void:
	var b := Basis(Vector3.UP, yaw)
	var stone := house_stone(keep_name)
	var stone_dark := stone.darkened(0.2)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var tw := 22.0 * s
	var th := 74.0 * s
	mass.box(c + Vector3.UP * (th * 0.5), Vector3(tw, th, tw), _vary(stone), KIND_CLEAN, yaw, 0.8)
	_col_box(c + Vector3.UP * (th * 0.5), Vector3(tw, th, tw), b)
	mass.box(c + Vector3.UP * (th + 0.5), Vector3(tw + 1.6, 1.0, tw + 1.6), stone_dark, KIND_PAINT, yaw)
	_col_box(c + Vector3.UP * (th + 0.5), Vector3(tw + 1.6, 1.0, tw + 1.6), b)
	var deck := c + Vector3.UP * (th + 1.0)
	for side in range(4):
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
		_block(mass, deck + n * (tw * 0.5 + 0.4) + Vector3.UP * 0.3, Vector3(tw + 1.5, 0.6, 0.7), stone_dark, atan2(n.x, n.z))
		for k in 5:
			detail.box(deck + n * (tw * 0.5 + 0.4) + n.cross(Vector3.UP) * ((float(k) - 2.0) * tw * 0.24) + Vector3.UP * 0.7, Vector3(2.0, 1.4, 0.7), stone_dark, KIND_PAINT, atan2(n.x, n.z))
	_brazier(deck + b * Vector3(-tw * 0.3, 0.0, -tw * 0.3))
	_spire(deck + b * Vector3(tw * 0.34, 0.0, tw * 0.34), 12.0 * s, keep_name)
	for side in range(4):
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
		var right := n.cross(Vector3.UP)
		for x: float in [-0.25, 0.25]:
			_lancet(c + n * (tw * 0.5 + 0.05) + right * tw * x + Vector3.UP * th * 0.83, n, Vector2(1.9, 8.6 * s), house_glass(keep_name, side), stone.lightened(0.08))
		for x: float in [-1.0, 1.0]:
			_buttress(c + n * tw * 0.5 + right * (x * (tw * 0.5 - 1.0)), n, 1.7, 1.9, th - 1.0, stone, 0.0)
		for level in range(3, 5):
			var wc := c + n * (tw * 0.5) + Vector3.UP * (9.0 * float(level) + 4.0) + n * 0.06
			var lit := _rng.randf() < 0.45
			for x: float in ([-3.2 * s, 3.2 * s] if level % 2 == 0 else [0.0]):
				detail.arch(wc + right * x, right, 1.0, 2.5, n, Color(0.82, 0.78, 0.70))
				(mass if lit else detail).arch(wc + right * x + n * 0.04, right, 0.75, 2.15, n, _window_color(lit), BUILDER.KIND_LEAD_GLOW if lit else BUILDER.KIND_LEAD_GLASS)
		# Iron balcony half way up: an anchor on every face of the tower.
		_iron_balcony(c + n * (tw * 0.5) + Vector3.UP * (th * 0.62), atan2(n.x, n.z), keep_name)
		if side == 0:
			_vial(c + n * (tw * 0.5 + 1.0) + Vector3.UP * (th * 0.62 + 0.15))
		# Iron gargoyles under the roof: the step between the balconies and the spire
		# (director 2026-12-23: the top "se siente que falta muy poco").
		_gargoyle(c + n * (tw * 0.5 + 0.8) + Vector3.UP * (th + 0.7), n, keep_name)
		_gargoyle(c + (n + right) * (tw * 0.5 + 0.5) + Vector3.UP * (th + 0.7), (n + right).normalized(), keep_name)

## A noble keep: walled forecourt, square main block, central tower and four corner towers with iron
## spires, stained-glass windows, iron gate. Its front looks to local +Z.
const WICKET := Vector2(1.8, 2.6)
func _keep(c: Vector3, yaw: float, s: float, keep_name: String, wicket: bool = false) -> void:
	_building_count += 1
	var b := Basis(Vector3.UP, yaw)
	var stone := house_stone(keep_name)
	var stone_dark := stone.darkened(0.2)
	var slate := house_roof(keep_name)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var bw := 56.0 * s
	var bh := 28.0 * s
	# Main block.
	if wicket:
		_hollow_block(mass, detail, stone)
	else:
		mass.box(c + Vector3.UP * (bh * 0.5), Vector3(bw, bh, bw), stone, KIND_CLEAN, yaw, 0.72)
		_col_box(c + Vector3.UP * (bh * 0.5 + 0.6), Vector3(bw, bh + 1.2, bw), b)  # up to the top of the parapet slab
	_landmark(c, yaw, bw, bw, bh)
	_landmark(c, yaw, 22.0 * s, bw if wicket else 22.0 * s, (52.0 if wicket else 74.0) * s)
	mass.box(c + Vector3.UP * (bh + 0.6), Vector3(bw + 1.2, 1.2, bw + 1.2), stone_dark, KIND_PAINT, yaw)
	# Battlements.
	for side in range(4):
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
		var right := n.cross(Vector3.UP)
		var count := int(bw / 3.0)
		for i in range(count):
			if i % 2 == 0:
				var p := c + n * (bw * 0.5 + 0.2) + right * (-bw * 0.5 + 3.0 * (float(i) + 0.5)) + Vector3.UP * (bh + 1.8)
				detail.box(p, Vector3(1.6, 1.4, 0.8), stone_dark, KIND_PAINT, atan2(n.x, n.z))
		# Tall stained-glass windows on every side.
		var face := c + n * (bw * 0.5)
		var real := wicket and n.x < -0.5  # the wall of the Oak Chamber (oak_chamber.gd)
		var rose := keep_name == "Fortaleza Urbain"
		for i in range(5):
			var wc := face + right * (-bw * 0.32 + bw * 0.16 * float(i)) + Vector3.UP * (bh * 0.55) + n * 0.06
			if real and i in [1, 2, 3]:  # those three can be broken
				detail.hood(wc + n * 0.1, right, 1.7, 5.9 * s, n, 0.2, Color(0.80, 0.76, 0.68))
			elif not rose or i in [0, 4]:
				_lancet(wc, n, Vector2(1.3, 5.2 * s) if real else Vector2(1.8, bh * 0.29), house_glass(keep_name, i + side))
		if rose:
			mass.rose(face + Vector3.UP * (bh * 0.58) + n * 0.1, right, bh * 0.27, n, stone.lightened(0.08), [house_glass(keep_name, 0), house_glass(keep_name, 1)])
			detail.hood(face + Vector3.UP * (bh * 0.56) + n * 0.2, right, bh * 0.34, bh * 0.42, n, 0.22, stone.lightened(0.1), 1.2, true)
		if not real:
			for i in 6:
				if not rose or not i in [2, 3]:
					_buttress(face + right * (bw * (-0.40 + 0.16 * float(i))), n, 1.5 * sqrt(s), 1.9 * s, bh + 1.0, stone, 5.0 * s)
	if wicket:
		_long_nave(c, yaw, keep_name)
	else:
		_keep_tower(c, yaw, s, keep_name)
	# Corner towers.
	for i in range(4):
		var corner := c + b.x * (bw * 0.5 * (1.0 if i % 2 == 0 else -1.0)) + b.z * (bw * 0.5 * (1.0 if i < 2 else -1.0))
		var cr := 6.0 * s
		var ch := 46.0 * s
		mass.cylinder(corner, cr, cr * 0.92, ch, 12, _vary(stone), KIND_CLEAN, true, 0.75)
		_col_cylinder(corner, cr, ch)
		_landmark(corner, yaw, cr * 2.0, cr * 2.0, ch)
		mass.cylinder(corner + Vector3.UP * ch, cr + 0.8, cr + 0.8, 1.2, 12, stone_dark, KIND_PAINT)
		_col_cylinder(corner + Vector3.UP * ch, cr + 0.8, 1.2)
		_cone(mass, corner + Vector3.UP * (ch + 1.2), cr + 0.6, 12.0 * s, slate)
		_spire(corner + Vector3.UP * (ch + 1.2 + 12.0 * s), 6.0 * s, keep_name)
		for level in range(3):
			var dir := (corner - c).normalized()
			var wc := corner + dir * (cr * 0.96) + Vector3.UP * (ch * (0.35 + 0.22 * float(level)))
			detail.arch(wc + dir * 0.02, dir.cross(Vector3.UP), 0.9, 2.3, dir, stone.lightened(0.1))
			detail.arch(wc + dir * 0.07, dir.cross(Vector3.UP), 0.65, 1.95, dir, Color(1.0, 0.7, 0.4) if level == 1 else Color(0.12, 0.12, 0.14), BUILDER.KIND_LEAD_GLOW if level == 1 else BUILDER.KIND_LEAD_GLASS)
		if wicket:
			_watch_post(corner, cr, b.x * (1.0 if i % 2 == 0 else -1.0), stone_dark)
	# Forecourt wall with the iron gate facing the boulevard (local -Z).
	var front := b.z
	var fc := c + front * (bw * 0.5 + 18.0 * s)
	var wall_len := bw + 20.0 * s
	for side: float in [-1.0, 1.0]:
		var seg_c := fc + b.x * (side * (wall_len * 0.25 + 4.0))
		mass.box(seg_c + Vector3.UP * 3.5, Vector3(wall_len * 0.5 - 8.0, 7.0, 2.0), stone_dark, KIND_CLEAN, yaw)
		_col_box(seg_c + Vector3.UP * 3.5, Vector3(wall_len * 0.5 - 8.0, 7.0, 2.0), b)
		_landmark(seg_c, yaw, wall_len * 0.5 - 8.0, 2.0, 7.0)
		var side_c := c + b.x * (side * (wall_len * 0.5)) + front * (bw * 0.5 + 9.0 * s)
		mass.box(side_c + Vector3.UP * 3.5, Vector3(2.0, 7.0, 18.0 * s + 2.0), stone_dark, KIND_CLEAN, yaw)
		_col_box(side_c + Vector3.UP * 3.5, Vector3(2.0, 7.0, 18.0 * s + 2.0), b)
		_landmark(side_c, yaw, 2.0, 18.0 * s + 2.0, 7.0)
	if wicket:
		# The gate stays shut; the wicket in it stands open for the relief, between two sentries.
		for side: float in [-1.0, 1.0]:
			var leaf := fc + b.x * (side * (WICKET.x + 15.6) * 0.25) + Vector3.UP * 4.0
			detail.box(leaf, Vector3((15.6 - WICKET.x) * 0.5, 8.0, 0.4), IRON, KIND_METAL, yaw)
			_col_box(leaf, Vector3((15.6 - WICKET.x) * 0.5, 8.0, 0.4), b)
			detail.box(fc + b.x * (side * (WICKET.x * 0.5 + 0.12)) + Vector3.UP * WICKET.y * 0.5, Vector3(0.24, WICKET.y + 0.2, 0.6), stone_dark, KIND_PAINT, yaw)
		var over := fc + Vector3.UP * (4.0 + WICKET.y * 0.5)
		detail.box(over, Vector3(WICKET.x, 8.0 - WICKET.y, 0.4), IRON, KIND_METAL, yaw, 0.82, false)
		_col_box(over, Vector3(WICKET.x, 8.0 - WICKET.y, 0.4), b)
		_portcullis("Postigo", fc, WICKET, -front)
		_wall_lantern(fc + Vector3.UP * 4.2 + front * 0.2, front)
	else:
		detail.box(fc + Vector3.UP * 4.0, Vector3(15.6, 8.0, 0.4), IRON, KIND_METAL, yaw)
	for k in range(15):
		detail.box(fc + b.x * (-7.0 + float(k)) + Vector3.UP * 8.4, Vector3(0.12, 0.9, 0.12), IRON, KIND_METAL, yaw)
	if not wicket:  # House Venture has its own men (LuthadelDistrict)
		_guard_post(fc, yaw, 6.0, 3.0)
	_new_anchor("Porton", "Portón de hierro (%s)" % keep_name, fc + Vector3.UP * 4.0, Vector3(15.8, 8.0, 0.8), Vector3.ZERO if wicket else Vector3(15.6, 8.0, 0.4), false, yaw)
	# Lamps flanking the gate.
	for side: float in [-1.0, 1.0]:
		_lamp(fc + b.x * (side * 10.5) + front * 3.0, front)

## A keep like a crown: a great round tower and, around it, lesser ones joined by a wall you can walk.
func _ring_keep(c: Vector3, yaw: float, s: float, keep_name: String, towers: int) -> void:
	_building_count += 1
	var stone := house_stone(keep_name)
	var slate := house_roof(keep_name)
	var mass := _mass_at(c)
	var r := 11.0 * s
	var tall := 60.0 * s
	# House Hasting dances at the top of its tower, over the whole city.
	var ballroom := keep_name == "Fortaleza Hasting"
	_drum(mass, c, r, r * 0.92, tall, stone, 16, KIND_CLEAN)
	_landmark(c, yaw, r * 1.8, r * 1.8, tall)
	_crown(c + Vector3.UP * tall, r * 1.2 if ballroom else r, 19.0 * s, stone, slate, keep_name)
	if ballroom:
		_ballroom(c, r, tall, stone, keep_name)
	for level in (0 if ballroom else 4):
		for k in 8:
			var n := Vector3.BACK.rotated(Vector3.UP, yaw + TAU * (float(k) + 0.5 * float(level % 2)) / 8.0)
			if level == 1:
				if k % 2 == 0 or keep_name == "Fortaleza Buvidas":
					_lancet(c + n * (r * 0.975) + Vector3.UP * tall * 0.5, n, Vector2(1.5, 5.6 * s), house_glass(keep_name, k / 2))
			else:
				_slit(c + n * (r * (0.985 - 0.02 * float(level))) + Vector3.UP * tall * (0.3 + 0.2 * float(level)), n, Vector2(0.7, 2.2), stone)
	for k in 4:
		_iron_balcony(c + Vector3.BACK.rotated(Vector3.UP, yaw + PI * 0.25 + PI * 0.5 * float(k)) * r * 0.95 + Vector3.UP * tall * 0.66, yaw + PI * 0.25 + PI * 0.5 * float(k), keep_name)
	var ring := 32.0 * s
	for k in towers:
		var a := yaw + TAU * (float(k) + 0.5) / float(towers)
		var p := c + Vector3.BACK.rotated(Vector3.UP, a) * ring
		var next := c + Vector3.BACK.rotated(Vector3.UP, a + TAU / float(towers)) * ring
		var high := (27.0 + 5.0 * float(k % 2)) * s
		_drum(_mass_at(p), p, 4.8 * s, 4.4 * s, high, _vary(stone), 10, KIND_CLEAN)
		_landmark(p, a, 9.0 * s, 9.0 * s, high)
		_crown(p + Vector3.UP * high, 4.5 * s, 9.0 * s, stone, slate, keep_name)
		var from_heart := (p - c).normalized()
		_lancet(p + from_heart * 4.62 * s + Vector3.UP * high * 0.62, from_heart, Vector2(0.8, 3.2 * s), house_glass(keep_name, k))
		if ballroom:
			var way_in := p - from_heart * 4.3 * s + Vector3.UP * high * 0.80
			var far_end := c + from_heart * r * 0.95 + Vector3.UP * (high * 0.80 + 3.0)
			_hanging_bridge(way_in, far_end, 1.8, keep_name)
			for door: Array in [[way_in, -from_heart], [far_end, from_heart]]:
				_detail_at(door[0]).arch((door[0] as Vector3) + (door[1] as Vector3) * 0.45 + Vector3.UP * 1.5, (door[1] as Vector3).cross(Vector3.UP), 0.9, 1.6, door[1], Color(0.10, 0.09, 0.09))
		var mid := (p + next) * 0.5
		var out := (mid - c).normalized()
		var face := atan2(out.x, out.z)
		var length := p.distance_to(next) - 8.0 * s
		if k == towers - 1:
			_iron_gate(mid, face, length, stone.darkened(0.2), keep_name)
		else:
			_block(_mass_at(mid), mid + Vector3.UP * 6.0 * s, Vector3(length + 1.5, 12.0 * s, 2.6), stone.darkened(0.12), face, 0.75, true, KIND_CLEAN)
			_landmark(mid, face, length, 2.6, 12.0 * s)
			for m in int(length / 3.0):
				if m % 2 == 0:
					_detail_at(mid).box(mid + out * 1.0 + Vector3.UP * (12.0 * s + 0.6) + out.cross(Vector3.UP) * (-length * 0.5 + 3.0 * (float(m) + 0.5)), Vector3(1.6, 1.2, 0.6), stone.darkened(0.2), KIND_PAINT, face)

## Parapet, cone and iron spire on top of a round tower, with gargoyles to pull yourself up by.
func _crown(top: Vector3, r: float, height: float, stone: Color, slate: Color, keep_name: String) -> void:
	var mass := _mass_at(top)
	_drum(mass, top, r + 0.9, r + 0.9, 1.1, stone.darkened(0.2), 12)
	_cone(mass, top + Vector3.UP * 1.1, r + 0.4, height, slate)
	_spire(top + Vector3.UP * (1.1 + height), clampf(height * 0.5, 4.0, 9.0), keep_name)
	var points := 8 if r > 7.0 else 5
	for k in points:
		var way := Vector3.BACK.rotated(Vector3.UP, TAU * (float(k) + 0.5) / float(points))
		_pinnacle(mass, top + way * (r + 0.3) + Vector3.UP * 1.0, 0.1 * r + 0.25, 0.42 * r + 1.4, atan2(way.x, way.z), stone, KIND_CLEAN)
	if r > 7.0:
		for k in 6:
			var out := Vector3.BACK.rotated(Vector3.UP, TAU * float(k) / 6.0)
			_gargoyle(top + out * (r + 0.7) + Vector3.UP * 0.7, out, keep_name)

## A keep like a stair for giants: blocks one on another, each a terrace to land on.
func _step_keep(c: Vector3, yaw: float, s: float, keep_name: String) -> void:
	_building_count += 1
	var stone := house_stone(keep_name)
	var mass := _mass_at(c)
	var b := Basis(Vector3.UP, yaw)
	var foot := 0.0
	for i in 4:
		var side: float = [58.0, 43.0, 29.0, 16.0][i] * s
		var rise: float = [13.0, 14.0, 15.0, 20.0][i] * s
		_block(mass, c + Vector3.UP * (foot + rise * 0.5), Vector3(side, rise, side), _vary(stone, 0.03), yaw, 0.76, true, KIND_CLEAN)
		_landmark(c, yaw, side, side, foot + rise)
		foot += rise
		mass.box(c + Vector3.UP * (foot - 0.2), Vector3(side + 1.0, 0.7, side + 1.0), stone.darkened(0.2), KIND_PAINT, yaw)
		_col_box(c + Vector3.UP * (foot - 0.2), Vector3(side + 1.0, 0.7, side + 1.0), b)
		for k in 4:
			var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
			var right := n.cross(Vector3.UP)
			for m in 5 - i:
				var off := side * ((float(m) + 0.5) / float(5 - i) - 0.5) * 0.86
				_lancet(c + n * (side * 0.5 + 0.05) + right * off + Vector3.UP * (foot - rise * 0.48), n, Vector2(1.1, rise * 0.30), house_glass(keep_name, k + m + i), stone.lightened(0.16))
			for m in 6 - i:
				if m > 0 and m < 5 - i:
					_buttress(c + n * side * 0.5 + right * side * ((float(m)) / float(5 - i) - 0.5) * 0.86 + Vector3.UP * (foot - rise), n, 1.7, 1.7, rise + 0.6, stone.darkened(0.12), 3.2)
			# An iron torch-holder at each corner of each terrace: the steps of whoever flies.
			var corner := c + (n + right) * (side * 0.5 - 0.6) + Vector3.UP * (foot + 0.15)
			var out := _detail_at(corner)
			out.cylinder(corner, 0.3, 0.12, 3.0, 6, IRON, KIND_METAL)
			out.cylinder(corner + Vector3.UP * 3.0, 0.2, 0.5, 0.4, 6, IRON, KIND_METAL)
			_new_anchor("Pebetero", "Pebetero de hierro (%s)" % keep_name, corner + Vector3.UP * 1.8, Vector3(1.0, 3.4, 1.0), Vector3(0.4, 3.4, 0.4))
	mass.pyramid(c + Vector3.UP * (foot + 0.15), yaw, 13.0 * s, 13.0 * s, 13.0 * s, Color(0.24, 0.25, 0.28))
	_col_pyramid(c + Vector3.UP * (foot + 0.15), yaw, 13.0 * s, 13.0 * s, 13.0 * s)
	_spire(c + Vector3.UP * (foot + 13.0 * s), 9.0 * s, keep_name)
	_iron_gate(c + b.z * (58.0 * s * 0.5 + 0.6), yaw, 12.0, stone.darkened(0.25), keep_name)

## A hall of the Steel Ministry: long, dark and lit from inside, with its bell tower.
func _canton(c: Vector3, yaw: float, title: String) -> void:
	_building_count += 1
	var b := Basis(Vector3.UP, yaw)
	var stone := Color(0.46, 0.44, 0.42)
	var slate := Color(0.20, 0.20, 0.22)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var hall := c + b.x * 5.0
	_block(mass, hall + Vector3.UP * 8.0, Vector3(38, 16, 24), stone, yaw, 0.75)
	mass.gable(hall + Vector3.UP * 16.0, yaw, 39.0, 25.0, 9.0, slate, stone)
	_col_gable(hall + Vector3.UP * 16.0, yaw, 38.0, 24.0, 9.0)
	_landmark(hall, yaw, 38.0, 24.0, 16.0)
	for side: float in [-1.0, 1.0]:
		for i in 6:
			var n := b.z * side
			_lancet(hall + n * 12.05 + b.x * (-15.0 + 6.0 * float(i)) + Vector3.UP * 8.5, n, Vector2(1.0, 4.6), Color(0.95, 0.50, 0.26), stone.lightened(0.12))
			if i < 5:
				_buttress(hall + n * 12.0 + b.x * (-12.0 + 6.0 * float(i)), n, 1.2, 1.5, 15.0, stone.darkened(0.15), 4.0)
	mass.rose(hall + b.x * 19.7 + Vector3.UP * 17.5, b.x.cross(Vector3.UP), 3.4, b.x, stone.lightened(0.1), [Color(0.95, 0.50, 0.26), Color(0.90, 0.30, 0.18)])
	for i in 3:
		_roof_metal(hall + b.x * (-13.0 + 13.0 * float(i)) + Vector3.UP * 25.0, yaw, "finial", detail)
	var t := c - b.x * 19.0
	_bell_tower(t, yaw, 9.0, 40.0, stone, slate, title)
	_guard_post(hall + b.z * 13.6, yaw, 3.0, 2.0)

## A square tower with an open belfry, and a flat deck over it where you can stand.
func _bell_tower(t: Vector3, yaw: float, side: float, height: float, stone: Color, slate: Color, title: String) -> Vector3:
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(t)
	var detail := _detail_at(t)
	_block(mass, t + Vector3.UP * height * 0.5, Vector3(side, height, side), stone, yaw, 0.74)
	_landmark(t, yaw, side, side, height + 7.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_block(mass, t + b * Vector3(sx, 0.0, sz) * (side * 0.5 - 0.6) + Vector3.UP * (height + 2.6), Vector3(1.2, 5.2, 1.2), stone.darkened(0.08), yaw)
	var deck := t + Vector3.UP * (height + 6.0)
	_block(mass, deck - Vector3.UP * 0.4, Vector3(side + 1.4, 0.8, side + 1.4), slate.lightened(0.08), yaw)
	for k in 4:
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(k))
		detail.box(deck + n * (side * 0.5 + 0.5) + Vector3.UP * 0.3, Vector3(side + 1.4, 0.6, 0.3), stone, KIND_PAINT, atan2(n.x, n.z))
		for y: float in [0.35, 0.62, 0.86]:
			var lit := _rng.randf() < 0.35
			detail.arch(t + n * (side * 0.5 + 0.03) + Vector3.UP * height * y, n.cross(Vector3.UP), 0.75, 2.2, n, stone.lightened(0.12))
			detail.arch(t + n * (side * 0.5 + 0.07) + Vector3.UP * height * y, n.cross(Vector3.UP), 0.55, 1.9, n, _window_color(lit), BUILDER.KIND_LEAD_GLOW if lit else BUILDER.KIND_LEAD_GLASS)
		var corner := (n + n.cross(Vector3.UP)) * (side * 0.5 + 0.4)
		_pinnacle(mass, deck + corner, 0.7, 3.6, yaw, stone)
	detail.cylinder(t + Vector3.UP * (height + 1.4), 1.5, 0.9, 2.5, 10, Color(0.35, 0.28, 0.18), KIND_METAL)
	detail.box(t + Vector3.UP * (height + 4.3), Vector3(side - 1.0, 0.3, 0.3), IRON, KIND_METAL, yaw)
	var bell := _new_anchor("Campana", "Campana de bronce (%s)" % title, t + Vector3.UP * (height + 2.7), Vector3(1.8, 3.0, 0), Vector3(1.4, 2.6, 0), true)
	bell.carries = MistbornTargetable.MOST_CARRIES
	_spire(deck + b * Vector3(side * 0.34, 0.0, side * 0.34), 6.5, title)
	# Half way up, for whoever climbs: two rings of iron round the shaft.
	for y: float in [0.42, 0.78]:
		detail.box(t + Vector3.UP * height * y, Vector3(side + 0.3, 0.35, side + 0.3), IRON, KIND_METAL, yaw)
		_new_anchor("Zuncho", "Zuncho de hierro (%s)" % title, t + Vector3.UP * height * y, Vector3(side + 0.6, 0.9, side + 0.6), Vector3.ZERO, false, yaw)
	return deck

## Barracks of the Garrison round their yard: three long houses, a watch tower and a gate.
func _garrison(c: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var style: Dictionary = STYLES["fabrica"]
	for q: Array in [[Vector3(0, 0, -22), 0.0, 44.0], [Vector3(-26, 0, 2), PI * 0.5, 30.0], [Vector3(26, 0, 2), -PI * 0.5, 30.0]]:
		_building(c + b * (q[0] as Vector3), yaw + float(q[1]) + PI, q[2], 9.0, 2, style, 1 | 4 | 8, 2, "dos aguas")
	for side: float in [-1.0, 1.0]:
		_block(_mass_at(c), c + b * Vector3(side * 16.0, 3.0, 22.0), Vector3(20.0, 6.0, 1.6), Color(0.42, 0.40, 0.38), yaw)
		_landmark(c + b * Vector3(side * 16.0, 0.0, 22.0), yaw, 20.0, 1.6, 6.0)
	_iron_gate(c + b * Vector3(0.0, 0.0, 22.0), yaw, 12.0, Color(0.36, 0.34, 0.33), "Guarnición")
	_bell_tower(c + b * Vector3(-14.0, 0.0, -10.0), yaw, 6.0, 26.0, Color(0.42, 0.40, 0.38), Color(0.24, 0.24, 0.26), "Guarnición")

# ===================================================================== the tower of each quarter

## Every quarter has a tower that can be seen over its roofs, with a fire on top and a deck to stand
## on: from there it is drawn on the map (director 2026-12-24: "se dibuja desde las torres").
func _clock_tower(t: Vector3, yaw: float, title: String) -> Vector3:
	var b := Basis(Vector3.UP, yaw)
	var stone := Color(0.60, 0.52, 0.42)
	var mass := _mass_at(t)
	var detail := _detail_at(t)
	_building_count += 1
	_block(mass, t + Vector3.UP * 24.0, Vector3(12, 48, 12), stone, yaw, 0.72)
	_block(mass, t + Vector3.UP * 48.5, Vector3(13.6, 1.0, 13.6), Color(0.48, 0.42, 0.36), yaw)
	_landmark(t, yaw, 12.0, 12.0, 48.0)
	_block(mass, t + Vector3.UP * 51.5, Vector3(4.0, 5.0, 4.0), stone.darkened(0.1), yaw)
	mass.pyramid(t + Vector3.UP * 54.0, yaw, 5.2, 5.2, 6.0, Color(0.36, 0.22, 0.18))
	_col_pyramid(t + Vector3.UP * 54.0, yaw, 5.2, 5.2, 6.0)
	_spire(t + Vector3.UP * 60.0, 5.0, title)
	for side in 4:
		var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
		var right := n.cross(Vector3.UP)
		var face := t + n * 6.05 + Vector3.UP * 40.0
		mass.wall_rect(face, right, 3.0, 3.0, n, Color(0.95, 0.85, 0.62), KIND_GLOW)
		detail.wall_rect(face + n * 0.04 + Vector3.UP * 0.9, right, 0.12, 1.6, n, IRON, KIND_METAL)
		detail.wall_rect(face + n * 0.05 + right * 0.7, right, 1.2, 0.1, n, IRON, KIND_METAL)
		_new_anchor("Reloj", "Esfera del reloj", face + n * 0.3, Vector3(6.4, 6.4, 0.6), Vector3.ZERO, false, atan2(n.x, n.z))
		detail.box(t + n * 6.7 + Vector3.UP * 49.4, Vector3(13.6, 0.8, 0.2), stone, KIND_PAINT, atan2(n.x, n.z))
		for level: float in [10.0, 20.0, 30.0]:
			detail.wall_rect(t + n * 6.05 + Vector3.UP * level, right, 0.6, 1.5, n, _window_color(level > 25.0), KIND_GLOW if level > 25.0 else KIND_GLASS)
	_brazier(t + b * Vector3(4.6, 49.0, 4.6))
	return t + Vector3.UP * 49.0

## What is left of the first wall of the city: a drum of black stone bound in iron.
func _old_tower(t: Vector3, title: String) -> Vector3:
	var stone := Color(0.36, 0.34, 0.32)
	var mass := _mass_at(t)
	var detail := _detail_at(t)
	_building_count += 1
	_drum(mass, t, 9.0, 8.0, 40.0, stone, 14)
	_drum(mass, t + Vector3.UP * 40.0, 9.4, 9.4, 1.0, stone.darkened(0.12), 14)
	_landmark(t, 0.0, 17.0, 17.0, 40.0)
	for k in 14:
		var out := Vector3.BACK.rotated(Vector3.UP, TAU * float(k) / 14.0)
		if k % 2 == 0:
			_block(mass, t + out * 9.0 + Vector3.UP * 41.8, Vector3(2.0, 1.6, 0.7), stone, atan2(out.x, out.z))
		if k % 4 == 1:
			_gargoyle(t + out * 9.2 + Vector3.UP * 40.6, out, title)
	for y: float in [11.0, 21.0, 31.0]:
		var r := lerpf(9.0, 8.0, y / 40.0) + 0.12
		detail.cylinder(t + Vector3.UP * (y - 0.4), r, r, 0.8, 14, IRON, KIND_METAL, false)
		_new_anchor("Zuncho", "Zuncho de hierro (%s)" % title, t + Vector3.UP * y, Vector3(r + 0.3, 1.1, 0), Vector3.ZERO, true)
	_brazier(t + Vector3.UP * 41.0)
	return t + Vector3(3.0, 41.0, 0.0)

## The big crane of the southern docks: four legs of iron, a cabin and a jib over the river.
func _harbour_crane(t: Vector3, yaw: float, title: String) -> Vector3:
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(t)
	var detail := _detail_at(t)
	var tall := 42.0
	_building_count += 1
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			mass.box(t + b * Vector3(sx, 0.0, sz) * 2.6 + Vector3.UP * tall * 0.5, Vector3(0.6, tall, 0.6), IRON, KIND_METAL, yaw)
	for i in 6:
		var y := tall * float(i) / 6.0
		var rung := Vector2(5.2, tall / 6.0)
		for side in 4:
			var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
			var tilt := Basis(Vector3.UP, atan2(n.x, n.z)) * Basis(Vector3.BACK, rung.angle() * (1.0 if i % 2 == 0 else -1.0))
			detail.box_basis(t + n * 2.6 + Vector3.UP * (y + rung.y * 0.5), tilt, Vector3(rung.length(), 0.3, 0.3), IRON, KIND_METAL)
			detail.box(t + n * 2.6 + Vector3.UP * (y + rung.y), Vector3(5.2, 0.35, 0.35), IRON, KIND_METAL, atan2(n.x, n.z))
	_col_box(t + Vector3.UP * tall * 0.5, Vector3(5.6, tall, 5.6), b)
	_landmark(t, yaw, 5.8, 5.8, tall)
	_block(mass, t + Vector3.UP * (tall + 0.3), Vector3(8.0, 0.6, 8.0), Color(0.33, 0.26, 0.20), yaw)
	_block(mass, t + b * Vector3(0.0, tall + 5.6, 4.0), Vector3(2.2, 1.6, 34.0), IRON, yaw)
	_block(mass, t + b * Vector3(-2.4, tall + 2.8, -1.6), Vector3(2.6, 4.4, 3.4), Color(0.36, 0.28, 0.22), yaw)
	mass.box(t + b * Vector3(1.6, tall + 2.8, 0.0), Vector3(0.7, 4.4, 0.7), IRON, KIND_METAL, yaw)
	_block(mass, t + b * Vector3(0.0, tall + 4.2, -11.0), Vector3(3.4, 3.4, 3.0), Color(0.40, 0.37, 0.34), yaw)
	var hook := t + b * Vector3(0.0, tall + 4.8, 19.0)
	detail.box(hook + Vector3.DOWN * 8.0, Vector3(0.12, 16.0, 0.12), IRON, KIND_METAL, yaw)
	detail.box(hook + Vector3.DOWN * 16.4, Vector3(1.6, 0.9, 1.6), IRON, KIND_METAL, yaw)
	_new_anchor("Gancho", "Gancho de la grúa grande", hook + Vector3.DOWN * 16.4, Vector3(1.8, 1.4, 1.8), Vector3(1.6, 0.9, 1.6), false, yaw).carries = MistbornTargetable.MOST_CARRIES
	_new_anchor("Pluma", "Pluma de la grúa grande", t + b * Vector3(0.0, tall + 5.6, 12.0), Vector3(2.4, 1.9, 14.0), Vector3.ZERO, false, yaw).carries = MistbornTargetable.MOST_CARRIES
	for y: float in [9.0, 20.0, 31.0]:
		_new_anchor("Mastil", "Mástil de hierro (%s)" % title, t + Vector3.UP * y, Vector3(5.9, 6.0, 5.9), Vector3.ZERO, false, yaw)
	_brazier(t + b * Vector3(3.0, tall + 0.6, 3.0))
	return t + b * Vector3(1.0, tall + 0.6, -3.0)

## The stack that all the works share, with an iron walk round its mouth.
func _great_stack(t: Vector3, title: String) -> Vector3:
	var tall := 58.0
	_building_count += 1
	_smokestack(t, tall, 5.0)
	_landmark(t, 0.0, 10.0, 10.0, tall)
	var deck := t + Vector3.UP * (tall - 5.0)
	var rim := 8.0
	_drum(_mass_at(t), deck, rim, rim, 0.5, IRON, 14)
	for k in 14:
		var out := Vector3.BACK.rotated(Vector3.UP, TAU * float(k) / 14.0)
		_detail_at(t).box(deck + out * (rim - 0.2) + Vector3.UP * 0.95, Vector3(0.1, 0.9, 0.1), IRON, KIND_METAL)
		_detail_at(t).box(deck + out * (rim - 0.2) + Vector3.UP * 1.4, Vector3(3.6, 0.1, 0.1), IRON, KIND_METAL, atan2(out.x, out.z))
	# Lightning rods: the iron you see from the street, whichever side you come from.
	for k in 3:
		_spire(deck + Vector3.RIGHT.rotated(Vector3.UP, TAU * (float(k) + 0.5) / 3.0) * (rim - 0.7) + Vector3.UP * 0.5, 11.0, title)
	_brazier(deck + Vector3(0.0, 0.5, 6.2))
	return deck + Vector3(6.2, 0.5, 0.0)

## The water of the tenements: an iron tank on legs, over blocks that all look alike.
func _water_tank(t: Vector3, yaw: float, title: String) -> Vector3:
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(t)
	var detail := _detail_at(t)
	var legs := 27.0
	_building_count += 1
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_block(mass, t + b * Vector3(sx, 0.0, sz) * 4.4 + Vector3.UP * legs * 0.5, Vector3(0.9, legs, 0.9), IRON, yaw)
	for y: float in [9.0, 18.0]:
		for side in 4:
			var n := b.z.rotated(Vector3.UP, PI * 0.5 * float(side))
			detail.box(t + n * 4.4 + Vector3.UP * y, Vector3(8.8, 0.4, 0.4), IRON, KIND_METAL, atan2(n.x, n.z))
			_new_anchor("Riostra", "Riostra de hierro (%s)" % title, t + n * 4.4 + Vector3.UP * y, Vector3(8.8, 0.9, 0.9), Vector3(8.8, 0.4, 0.4), false, atan2(n.x, n.z))
	var tank := t + Vector3.UP * legs
	mass.cylinder(tank, 7.0, 7.0, 10.0, 16, IRON_RUST, KIND_METAL, true, 0.7)
	_col_cylinder(tank, 7.0, 10.0)
	_landmark(t, yaw, 12.4, 12.4, legs + 10.0)
	_new_anchor("Deposito", "Depósito de agua", tank + Vector3.UP * 5.0, Vector3(7.2, 9.6, 0), Vector3.ZERO, true).carries = MistbornTargetable.MOST_CARRIES
	mass.cylinder(tank + Vector3.UP * 10.0, 7.3, 7.3, 0.3, 16, IRON, KIND_METAL)
	_col_cylinder(tank + Vector3.UP * 10.0, 7.3, 0.3)
	_brazier(tank + Vector3(0.0, 10.3, 5.0))
	return tank + Vector3(0.0, 10.3, 0.0)

# ===================================================================== the wall of the city

const WALL_STONE := Color(0.42, 0.40, 0.38)

## `out` side of the wall: to the left of a-b as the plan draws it.
func _wall_run(from: Vector2, to: Vector2) -> void:
	var a := LuthadelPlan.on_ground(from)
	var length := from.distance_to(to)
	var dir := LuthadelPlan.on_ground((to - from) / length)
	var outward := Vector3(dir.z, 0.0, -dir.x)
	var yaw := atan2(dir.x, dir.z)
	var c := LuthadelPlan.on_ground((from + to) * 0.5)
	var stone_top := WALL_STONE.lightened(0.1)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	_block(mass, c + Vector3.UP * (WALL_HEIGHT * 0.5), Vector3(WALL_THICK, WALL_HEIGHT, length + 0.05), _vary(WALL_STONE, 0.04), yaw, 0.7, true, BUILDER.KIND_RUSTIC)
	mass.box(c + Vector3.UP * (WALL_HEIGHT + 0.05), Vector3(WALL_THICK - 2.0, 0.1, length), stone_top, KIND_PAINT, yaw)
	# Crenellations on the outer edge, low parapet inside.
	for k in int(length / 4.0):
		var p := a + dir * (4.0 * (float(k) + 0.5)) + outward * (WALL_THICK * 0.5 - 0.6) + Vector3.UP * (WALL_HEIGHT + 1.0)
		if k % 2 == 0:
			detail.box(p, Vector3(1.2, 2.0, 2.2), stone_top, KIND_PAINT, yaw)
		# Iron spikes every third merlon: a rail of anchors along the wall top.
		if k % 3 == 1:
			var spike := p + Vector3.UP * 0.2
			detail.cylinder(spike, 0.12, 0.02, 2.4, 5, IRON, KIND_METAL, false)
			_new_anchor("Pua", "Púa de la muralla", spike + Vector3.UP * 1.1, Vector3(0.5, 2.4, 0.5), Vector3(0.2, 2.4, 0.2))
	var inside := c - outward * (WALL_THICK * 0.5 - 0.3)
	detail.box(inside + Vector3.UP * (WALL_HEIGHT + 0.5), Vector3(0.6, 1.0, length), stone_top, KIND_PAINT, yaw)
	_col_box(c + outward * (WALL_THICK * 0.5 - 0.6) + Vector3.UP * (WALL_HEIGHT + 1.0), Vector3(1.2, 2.0, length), Basis(Vector3.UP, yaw))
	# Torches along the wall walk.
	_lamp_positions.append(inside + Vector3.UP * (WALL_HEIGHT + 1.6))
	detail.box(inside + Vector3.UP * (WALL_HEIGHT + 1.4), Vector3(0.4, 0.5, 0.4), LANTERN, KIND_GLOW)

## Round, wider than the wall and higher; its roof leaves a walk all round it.
func _wall_tower(c: Vector3) -> void:
	var mass := _mass_at(c)
	var stone := _vary(WALL_STONE.darkened(0.05), 0.04)
	var tall := WALL_HEIGHT + 9.0
	_drum(mass, c, 9.6, 9.0, tall, stone, 14, BUILDER.KIND_RUSTIC)
	_drum(mass, c + Vector3.UP * tall, 9.8, 9.8, 1.0, WALL_STONE.lightened(0.06), 14)
	_cone(mass, c + Vector3.UP * (tall + 1.0), 6.6, 8.5, Color(0.24, 0.24, 0.26))
	_spire(c + Vector3.UP * (tall + 9.5), 4.5, "Torre de la muralla")
	_landmark(c, 0.0, 17.0, 17.0, tall)
	for k in 4:
		var n := Vector3.BACK.rotated(Vector3.UP, PI * 0.5 * float(k))
		mass.wall_rect(c + n * 9.06 + Vector3.UP * (tall - 5.0), n.cross(Vector3.UP), 0.6, 1.4, n, Color(1.0, 0.66, 0.36), KIND_GLOW)

## One of the eight gates: two square towers, a raised portcullis and, over the arch, the symbol of
## the metal it is named after. `yaw`: local -Z looks out of the city.
func _city_gate(metal: String, p: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var mass := _mass_at(p)
	var detail := _detail_at(p)
	var title := "Puerta del " + metal
	var tall := WALL_HEIGHT + 14.0
	for side: float in [-1.0, 1.0]:
		var t := p + b.x * (side * 11.5)
		_block(mass, t + Vector3.UP * tall * 0.5, Vector3(11.0, tall, 14.0), _vary(WALL_STONE, 0.03), yaw, 0.7)
		_block(mass, t + Vector3.UP * (tall + 0.5), Vector3(12.4, 1.0, 15.4), WALL_STONE.lightened(0.08), yaw)
		mass.pyramid(t + Vector3.UP * (tall + 1.0), yaw, 8.0, 11.0, 9.0, Color(0.22, 0.23, 0.25))
		_col_pyramid(t + Vector3.UP * (tall + 1.0), yaw, 8.0, 11.0, 9.0)
		_spire(t + Vector3.UP * (tall + 10.0), 6.0, title)
		_landmark(t, yaw, 11.0, 14.0, tall)
		for out: float in [-1.0, 1.0]:
			for y: float in [12.0, 22.0, 32.0]:
				mass.wall_rect(t + b.z * (out * 7.06) + Vector3.UP * y, b.x, 0.6, 1.6, b.z * out, Color(1.0, 0.66, 0.36), KIND_GLOW)
	_block(mass, p + Vector3.UP * (WALL_HEIGHT + 11.0) * 0.5, Vector3(12.4, WALL_HEIGHT - 11.0, WALL_THICK), WALL_STONE, yaw, 0.8, false)
	for out: float in [-1.0, 1.0]:
		_metal_sign(metal, p + b.z * (out * (WALL_THICK * 0.5 + 0.12)) + Vector3.UP * (WALL_HEIGHT - 6.6), b.z * out, 4.2)
		for side: float in [-1.0, 1.0]:
			_lamp(p + b.z * (out * 12.0) + b.x * (side * 7.5), b.x * -side)
	var grille := p + b.z * -2.0 + Vector3.UP * 9.6
	for k in 9:
		detail.box(grille + b.x * (-5.4 + 1.35 * float(k)), Vector3(0.22, 3.6, 0.22), IRON, KIND_METAL, yaw)
	for y: float in [-1.0, 1.0]:
		detail.box(grille + Vector3.UP * y, Vector3(11.8, 0.3, 0.3), IRON, KIND_METAL, yaw)
	_guard_post(p, yaw + PI, 4.6, WALL_THICK * 0.5 + 9.0)  # looking into the city: the danger comes from there
	_new_anchor("Rastrillo", "Rastrillo de la puerta", grille, Vector3(11.8, 3.8, 0.9), Vector3(11.8, 3.4, 0.3), false, yaw).carries = MistbornTargetable.MOST_CARRIES

## Where the river goes through the wall: the walk passes over it on piers, and iron closes the arches.
func _river_gate(from: Vector2, to: Vector2) -> void:
	var length := from.distance_to(to)
	var dir := LuthadelPlan.on_ground((to - from) / length)
	var yaw := atan2(-dir.z, dir.x)
	var spans := maxi(1, roundi(length / 21.0))
	var span := length / float(spans)
	for i in spans:
		var c := LuthadelPlan.on_ground(from) + dir * (span * (float(i) + 0.5))
		var mass := _mass_at(c)
		var detail := _detail_at(c)
		_block(mass, c + Vector3.UP * (WALL_HEIGHT + 13.0) * 0.5, Vector3(span + 0.05, WALL_HEIGHT - 13.0, WALL_THICK), WALL_STONE, yaw, 0.72, false, BUILDER.KIND_RUSTIC)
		if i > 0:
			_block(mass, c - dir * span * 0.5 + Vector3.UP * 6.0, Vector3(4.4, 14.4, WALL_THICK + 3.0), WALL_STONE.darkened(0.1), yaw, 0.6)
		for k in int(span / 1.3):
			detail.box(c + dir * (-span * 0.5 + 1.3 * (float(k) + 0.5)) + Vector3.UP * 6.0, Vector3(0.22, 14.2, 0.22), IRON, KIND_METAL, yaw)
		for y: float in [1.5, 7.0, 12.0]:
			detail.box(c + Vector3.UP * y, Vector3(span, 0.4, 0.4), IRON, KIND_METAL, yaw)
		_new_anchor("Reja", "Reja del río", c + Vector3.UP * 6.0, Vector3(span - 4.4, 14.0, 1.0), Vector3(span - 4.4, 14.4, 0.5), false, yaw).carries = MistbornTargetable.MOST_CARRIES
		_lamp_positions.append(c + Vector3.UP * (WALL_HEIGHT + 1.6))
		detail.box(c + Vector3.UP * (WALL_HEIGHT + 0.7), Vector3(0.4, 1.4, 0.4), LANTERN, KIND_GLOW)

# ===================================================================== House Venture

## House Venture's keep is not solid: the Oak Chamber (oak_chamber.gd) takes up its west wing. Three
## whole faces, a pierced one, and its stone around the room.
func _hollow_block(mass: CityMeshBuilder, detail: CityMeshBuilder, stone: Color) -> void:
	var room := MistbornOakChamber.ROOM
	var top := MistbornOakChamber.KEEP_TOP
	var z := MistbornOakChamber.KEEP_Z
	mass.quad(Vector3(-28, 0, z.x), Vector3(28, 0, z.x), Vector3(28, top, z.x), Vector3(-28, top, z.x), Vector3.FORWARD, stone, KIND_PAINT, 0.72)
	mass.quad(Vector3(-28, 0, z.y), Vector3(28, 0, z.y), Vector3(28, top, z.y), Vector3(-28, top, z.y), Vector3.BACK, stone, KIND_PAINT, 0.72)
	mass.quad(Vector3(28, 0, z.x), Vector3(28, 0, z.y), Vector3(28, top, z.y), Vector3(28, top, z.x), Vector3.RIGHT, stone, KIND_PAINT, 0.72)
	MistbornOakChamber.build_face(mass, detail, stone)
	var roof := top + 1.2  # up to the top of the parapet slab
	for part: AABB in [AABB(Vector3(room.end.x, 0, z.x), Vector3(28.0 - room.end.x, roof, z.y - z.x)),
			AABB(Vector3(-28, 0, z.x), Vector3(28.0 + room.end.x, roof, room.position.z - z.x)),
			AABB(Vector3(-28, 0, room.end.z), Vector3(28.0 + room.end.x, roof, z.y - room.end.z)),
			AABB(Vector3(-28, room.end.y, room.position.z), Vector3(28.0 + room.end.x, roof - room.end.y, room.size.z))]:
		_col_box(part.get_center(), part.size)
	oak_chamber = MistbornOakChamber.new()
	_metal_root.add_child(oak_chamber)
	_light_candles(oak_chamber.candles())

func _light_candles(candles: Array) -> void:
	for c: Array in candles:
		_lamp_positions.append(c[0])
		_lamp_base[c[0]] = c[1]
	_lamp_scale = _lamp_base.duplicate()

## A ring of stone round a corner tower, over the roofs, with the lamp of a Tineye (sky_watch.gd)
## on the side that looks away from the keep.
const WATCH_HEIGHT := 34.0
const WATCH_ARM := 2.7
const WATCH_LAMP := 1.55
func _watch_post(tower: Vector3, radius: float, dir: Vector3, stone: Color) -> void:
	var mass := _mass_at(tower)
	var detail := _detail_at(tower)
	var deck := tower + Vector3.UP * WATCH_HEIGHT
	mass.cylinder(deck + Vector3.DOWN * 1.5, radius - 0.2, radius + 1.8, 1.0, 12, stone.darkened(0.15), KIND_PAINT, false)
	mass.cylinder(deck + Vector3.DOWN * 0.5, radius + 1.8, radius + 1.8, 0.5, 12, stone, KIND_PAINT)
	_col_cylinder(deck + Vector3.DOWN * 1.2, radius + 1.8, 1.2)
	for k in 12:
		var out := dir.rotated(Vector3.UP, TAU * (float(k) + 0.5) / 12.0)
		detail.box(deck + out * (radius + 1.6) + Vector3.UP * 0.4, Vector3(1.3, 0.8, 0.35), stone, KIND_PAINT, atan2(out.x, out.z))
	detail.wall_rect(deck + dir.cross(Vector3.UP) * (radius * 0.96) + Vector3.UP * 1.05, dir, 0.5, 1.05, dir.cross(Vector3.UP), Color(0.12, 0.11, 0.10))
	var watch := MistbornSkyWatch.new()
	watch.name = "Vigia_%d" % sky_watches.size()
	# On an iron arm out over the drop, so that its light clears the ring under it.
	watch.position = deck + dir * (radius + WATCH_ARM) + Vector3.UP * WATCH_LAMP
	detail.box(deck + dir * (radius + 1.7) + Vector3.UP * (WATCH_LAMP - 0.9), Vector3(0.2, 0.2, 2.4), IRON, KIND_METAL, atan2(dir.x, dir.z), 0.82, false)
	detail.box(deck + dir * (radius + 0.7) + Vector3.UP * (WATCH_LAMP - 0.9) * 0.5, Vector3(0.24, WATCH_LAMP - 0.9, 0.24), IRON, KIND_METAL)
	watch.outward = atan2(-dir.x, -dir.z)
	watch.phase = float(sky_watches.size()) * 1.7
	_metal_root.add_child(watch)
	sky_watches.append(watch)

## A grille hung over a way in, out of sight until it falls. `inward`: which side the room is on.
func _portcullis(id: String, foot: Vector3, size: Vector2, inward: Vector3) -> void:
	var p := MistbornPortcullis.new()
	p.name = id
	p.width = size.x
	p.height = size.y
	p.inward = inward
	p.position = foot
	p.rotation.y = atan2(inward.x, inward.z)
	_metal_root.add_child(p)

## Demo mission (director 2026-12-17, 2026-12-23): House Venture's counting house against the
## keep's west face, 14 x 12 m. Four ways in, one per metal: the guarded west door (Brass/Zinc,
## or a guard's uniform), the skylight under an iron frame (Steel), the dark drain from the south
## behind a rusted grate (Iron), and the rotten service door barred from inside (Pewter). When the
## bell rings a portcullis falls over all but the skylight: the way out is up, off the iron safe.
# Places under a roof: mist, ash and sunlight stay outside (canon: the mist does not come in).
const ROOMS: Array[AABB] = [
	AABB(Vector3(-43.5, -0.2, -375.5), Vector3(13.0, 6.7, 11.0)),   # counting house
	AABB(Vector3(-43.1, -0.2, -364.5), Vector3(2.1, 2.6, 18.5)),    # drain
	AABB(Vector3(-30.7, -0.2, -367.4), Vector3(3.6, 3.4, 3.2)),     # from the counting house to
	AABB(Vector3(-28.0, -0.2, -383.5), Vector3(16.5, 21.8, 27.0)),  # the Oak Chamber
]

## The room around a point, or an empty box out of doors. From the counting house you see into the
## Oak Chamber through its arch, and back: for the mist they are one.
func get_room_at(point: Vector3) -> AABB:
	var local := to_local(point)
	if elariel_hall != null and elariel_hall.is_inside(local):
		var hall := elariel_hall.room()
		return AABB(to_global(hall.position), hall.size)
	for i in ROOMS.size():
		if ROOMS[i].has_point(local):
			var room := ROOMS[i] if i == 1 else ROOMS[0].merge(ROOMS[3])
			return AABB(to_global(room.position), room.size)
	return AABB()

func _build_counting_house() -> void:
	_building_count += 1
	var c := Vector3(-37, 0, -370)
	var stone := Color(0.60, 0.56, 0.50)
	var dark := Color(0.42, 0.40, 0.37)
	var mass := _mass_at(c)
	var detail := _detail_at(c)
	var h := 6.5
	_landmark(c, 0.0, 14.0, 12.0, h)
	var solid := [
		# West wall with the main door (z -371..-369, 2.6 m high).
		[Vector3(-43.7, h * 0.5, -373.5), Vector3(0.6, h, 5.0), stone],
		[Vector3(-43.7, h * 0.5, -366.5), Vector3(0.6, h, 5.0), stone],
		[Vector3(-43.7, 2.6 + (h - 2.6) * 0.5, -370.0), Vector3(0.6, h - 2.6, 2.0), stone],
		# East wall with the arch to the Oak Chamber (z -366.9..-364.7, 3 m high).
		[Vector3(-30.3, h * 0.5, -371.45), Vector3(0.6, h, 9.1), stone],
		[Vector3(-30.3, h * 0.5, -364.35), Vector3(0.6, h, 0.7), stone],
		[Vector3(-30.3, 3.0 + (h - 3.0) * 0.5, -365.8), Vector3(0.6, h - 3.0, 2.2), stone],
		# North wall with the service door (x -35..-33.5, 2.5 m high).
		[Vector3(-39.5, h * 0.5, -375.7), Vector3(9.0, h, 0.6), stone],
		[Vector3(-31.75, h * 0.5, -375.7), Vector3(3.5, h, 0.6), stone],
		[Vector3(-34.25, 2.5 + (h - 2.5) * 0.5, -375.7), Vector3(1.5, h - 2.5, 0.6), stone],
		# South wall with the drain mouth (x -43..-41, 2.2 m high).
		[Vector3(-43.5, h * 0.5, -364.3), Vector3(1.0, h, 0.6), stone],
		[Vector3(-35.5, h * 0.5, -364.3), Vector3(11.0, h, 0.6), stone],
		[Vector3(-42.0, 2.2 + (h - 2.2) * 0.5, -364.3), Vector3(2.0, h - 2.2, 0.6), stone],
		# Roof around a 3 x 3 m skylight at (-37, -370).
		[Vector3(-41.25, h + 0.2, -370.0), Vector3(5.5, 0.4, 12.0), dark],
		[Vector3(-32.75, h + 0.2, -370.0), Vector3(5.5, 0.4, 12.0), dark],
		[Vector3(-37.0, h + 0.2, -373.75), Vector3(3.0, 0.4, 4.5), dark],
		[Vector3(-37.0, h + 0.2, -366.25), Vector3(3.0, 0.4, 4.5), dark],
		# Drain: 18 m covered channel to the south, niche on its east side at z -355..-353.
		[Vector3(-43.2, 1.2, -355.0), Vector3(0.4, 2.4, 18.0), dark],
		[Vector3(-40.8, 1.2, -359.5), Vector3(0.4, 2.4, 9.0), dark],
		[Vector3(-40.8, 1.2, -349.5), Vector3(0.4, 2.4, 7.0), dark],
		[Vector3(-38.9, 1.2, -354.0), Vector3(0.4, 2.4, 2.8), dark],
		[Vector3(-39.85, 1.2, -355.2), Vector3(2.3, 2.4, 0.4), dark],
		[Vector3(-39.85, 1.2, -352.8), Vector3(2.3, 2.4, 0.4), dark],
		[Vector3(-42.0, 2.6, -355.0), Vector3(2.8, 0.4, 18.0), dark],
		[Vector3(-39.75, 2.6, -354.0), Vector3(1.9, 0.4, 2.8), dark],
	]
	for w in solid:
		mass.box(w[0], w[1], w[2], KIND_PAINT, 0.0, 0.82, false)  # with ceilings: you walk inside
		_col_box(w[0], w[1])
	# Shelves of ledgers along the east wall.
	detail.box(Vector3(-31.2, 1.2, -371.5), Vector3(1.0, 2.4, 7.0), Color(0.28, 0.20, 0.13), KIND_PAINT)
	_col_box(Vector3(-31.2, 1.2, -371.5), Vector3(1.0, 2.4, 7.0))
	# Skylight: a wooden kerb, and over it the hoist that let the safe down. Its iron pulley is
	# the anchor, high enough for a Pull to bring you out above the roof (nothing here collides).
	for k in range(4):
		var along := k < 2
		var off := (1.6 if k % 2 == 0 else -1.6)
		var p := Vector3(-37.0 + (0.0 if along else off), h + 0.5, -370.0 + (off if along else 0.0))
		detail.box(p, Vector3(3.4, 0.24, 0.2) if along else Vector3(0.2, 0.24, 3.4), Color(0.33, 0.24, 0.16))
	var beam := Color(0.30, 0.22, 0.15)
	detail.box(Vector3(-34.9, h + 2.3, -370.0), Vector3(0.26, 3.9, 0.26), beam)
	detail.box(Vector3(-36.05, h + 4.1, -370.0), Vector3(2.7, 0.24, 0.24), beam)
	detail.box_basis(Vector3(-35.45, h + 3.5, -370.0), Basis(Vector3.BACK, PI * 0.25), Vector3(0.16, 1.5, 0.16), beam)
	detail.box(Vector3(-37.0, h + 3.7, -370.0), Vector3(0.18, 0.55, 0.55), IRON, KIND_METAL)
	detail.box(Vector3(-37.0, h + 3.15, -370.0), Vector3(0.06, 0.7, 0.06), IRON, KIND_METAL)
	detail.box(Vector3(-36.92, h + 2.75, -370.0), Vector3(0.26, 0.12, 0.1), IRON, KIND_METAL)
	_new_anchor("Polea", "Polea de hierro (Contaduría)", Vector3(-37.0, h + 3.5, -370.0), Vector3(1.0, 1.4, 1.0))
	var door := BREAKABLE.new()
	door.name = "Contaduria_PuertaServicio"
	door.kind = "door"
	door.bolted = false
	door.position = Vector3(-34.25, 0.0, -375.85)
	_metal_root.add_child(door)
	var grate := BREAKABLE.new()
	grate.name = "Contaduria_RejaDesague"
	grate.kind = "grate"
	grate.position = Vector3(-42.0, 0.0, -346.0)
	_metal_root.add_child(grate)
	_portcullis("Rastrillo_Puerta", Vector3(-43.7, 0.0, -370.0), Vector2(2.0, 2.6), Vector3.RIGHT)
	_portcullis("Rastrillo_Servicio", Vector3(-34.25, 0.0, -375.5), Vector2(1.5, 2.5), Vector3.BACK)
	_portcullis("Rastrillo_Desague", Vector3(-42.0, 0.0, -364.3), Vector2(2.0, 2.2), Vector3.FORWARD)
	# The iron safe under the skylight: stand on it, Push it, and you are on the roof.
	var safe := Vector3(-37.0, 0.45, -370.0)
	detail.box(safe, Vector3(1.3, 0.9, 1.0), Color(0.24, 0.25, 0.28), KIND_METAL)
	detail.box(safe + Vector3(0, 0, 0.53), Vector3(1.0, 0.65, 0.06), Color(0.34, 0.35, 0.38), KIND_METAL)
	for bar: Vector3 in [Vector3(0.3, 0.05, 0.05), Vector3(0.05, 0.3, 0.05)]:
		detail.box(safe + Vector3(0.2, 0.0, 0.6), bar, Color(0.60, 0.54, 0.38), KIND_METAL)
	_new_anchor("CajaFuerte", "Caja fuerte de hierro", safe, Vector3(1.4, 1.0, 1.1), Vector3(1.3, 0.9, 1.0))
	_vial(Vector3(-39.5, 0.0, -367.0), &"steel_iron")
	# The clerk's desk and its oil lamp: the only light in here besides the skylight.
	detail.box(DESK + Vector3.DOWN * 0.47, Vector3(0.9, 0.86, 1.5), Color(0.28, 0.20, 0.13), KIND_PAINT)
	_col_box(DESK + Vector3.DOWN * 0.47, Vector3(0.9, 0.86, 1.5))
	var lamp := DESK + Vector3(0.0, 0.12, -0.4)
	detail.box(lamp, Vector3(0.14, 0.2, 0.14), LANTERN, KIND_GLOW)
	detail.box(lamp + Vector3.UP * 0.13, Vector3(0.2, 0.05, 0.2), IRON, KIND_METAL)
	_lamp_positions.append(lamp + Vector3.UP * 0.25)
	_lamp_base[lamp + Vector3.UP * 0.25] = 0.6
	_lamp_scale = _lamp_base.duplicate()

## Director 2026-12-18 ("crea una fortaleza real con progresión"): a curtain wall closes
## the keep's grounds around the counting house. Layer 1, the wall: the guarded gate (the
## forecourt's iron gate), iron spikes along the top (Steel/Iron over it), the drain that
## runs under its south-west stretch (Iron on its grate, then dark), and a rear postern with an
## iron bolt (Iron/Pewter). On foot, only the wicket in the gate: a uniform, or Brass and Zinc. Layer 2: the grounds (restricted zone, patrols, a Tineye on the roofs).
## Layer 3: the counting house and its four ways in. The rumours are heard from outside
## the west wall, 6 m from the sentries.
const VENTURE_WALL_H := 7.0
func _build_venture_walls() -> void:
	var stone := Color(0.50, 0.47, 0.43)
	var h := VENTURE_WALL_H
	var walls := [
		# [centre x, centre z, length x, length z]
		[-50.0, -381.0, 2.0, 62.0],     # west
		[52.0, -381.0, 2.0, 62.0],      # east
		[-40.5, -412.0, 19.0, 2.0],     # rear, west of the postern
		[11.3, -412.0, 81.4, 2.0],      # rear, east of the postern
		[-46.7, -350.0, 6.6, 2.0],      # south-west, west of the drain
		[-39.3, -350.0, 2.6, 2.0],      # south-west, east of the drain
		[-38.0, -346.5, 2.0, 7.0],      # joins the forecourt's west wall
		[45.0, -350.0, 14.0, 2.0],      # south-east
		[38.0, -346.5, 2.0, 7.0],       # joins the forecourt's east wall
	]
	var mass := _mass_at(Vector3(0, 0, -381))
	var detail := _detail_at(Vector3(0, 0, -381))
	for w in walls:
		var c := Vector3(w[0], h * 0.5, w[1])
		var size := Vector3(w[2], h, w[3])
		mass.box(c, size, _vary(stone), KIND_PAINT, 0.0, 0.8)
		_col_box(c, size)
		mass.box(c + Vector3.UP * (h * 0.5 + 0.3), size + Vector3(0.6, 0.6, 0.6) * Vector3(1, 1, 1), stone.darkened(0.2), KIND_PAINT)
		building_footprints.append({"c": Vector3(w[0], 0.0, w[1]), "yaw": 0.0, "w": w[2], "d": w[3], "h": h, "rise": 0.0, "roof": "plano"})
		# Iron spikes on top, one Steel/Iron anchor per stretch of up to 12 m.
		var along := Vector3.RIGHT if w[2] > w[3] else Vector3.BACK
		var length: float = maxf(w[2], w[3])
		var pieces := maxi(1, int(ceil(length / 12.0)))
		for i in range(pieces):
			var piece := length / float(pieces)
			var mid := c + along * (-length * 0.5 + piece * (float(i) + 0.5)) + Vector3.UP * (h * 0.5 + 0.6)
			for k in range(int(piece / 1.5)):
				detail.box(mid + along * (-piece * 0.5 + 1.5 * (float(k) + 0.5)) + Vector3.UP * 0.35, Vector3(0.08, 0.7, 0.08), IRON, KIND_METAL)
			_new_anchor("Muralla", "Púas de la muralla (Venture)", mid + Vector3.UP * 0.35, (along * piece + Vector3(0.6, 0.8, 0.6)).abs())
		# House colours: dark red banners on the outer face, every 20 m (the zone, seen in the world).
		var outward := Vector3(signf(w[0]), 0.0, 0.0) if w[3] > w[2] else Vector3(0.0, 0.0, -1.0 if w[1] < -400.0 else 1.0)
		for i in range(int(length / 20.0)):
			var bc := c + along * (-length * 0.5 + 10.0 + 20.0 * float(i)) + outward * (minf(w[2], w[3]) * 0.5 + 0.06) + Vector3.UP * 1.2
			var rod := bc + Vector3.UP * 1.6 + outward * 0.35
			detail.box(rod, (along * 1.6 + Vector3.UP * 0.07 + outward * 0.07).abs(), IRON, KIND_METAL)
			detail.cloth(rod - along * 0.65, rod + along * 0.65, Vector3.DOWN * 3.2, 5, Color(0.42, 0.07, 0.07))
	# Over the drain and the postern the wall goes on above the opening.
	for o in [[-42.0, -350.0, 2.8, 2.0, 2.8], [-30.2, -412.0, 1.6, 2.0, 2.6]]:
		var oc := Vector3(o[0], o[4] + (h - o[4]) * 0.5, o[1])
		var osize := Vector3(o[2], h - o[4], o[3])
		mass.box(oc, osize, stone, KIND_PAINT)
		_col_box(oc, osize)
	var postern := BREAKABLE.new()
	postern.name = "Venture_Poterna"
	postern.kind = "door"
	postern.position = Vector3(-30.2, 0.0, -412.0)
	_metal_root.add_child(postern)
	venture_zone = MistbornRestrictedZone.new()
	venture_zone.name = "ZonaVenture"
	venture_zone.rects = [Rect2(-50.0, -412.0, 102.0, 62.0), Rect2(-38.0, -350.0, 76.0, 26.0),
		Rect2(-6.0, -324.0, 12.0, 8.0)]  # the last one: the doorstep the sentries watch
	venture_zone.muster = [Vector3(-8.0, 0.0, -334.0), Vector3(8.0, 0.0, -334.0), Vector3(24.0, 0.0, -342.0), Vector3(-24.0, 0.0, -342.0)]
	add_child(venture_zone)
	for q: Array in [[16.0, -325.6, PI], [-46.4, -351.6, PI], [48.4, -351.6, PI], [47.5, -410.4, 0.0], [-46.5, -410.4, 0.0]]:
		venture_zone.hang_bell(Vector3(q[0], 0.0, q[1]), q[2])
