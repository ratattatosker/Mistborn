class_name MistbornBlows

static func about(clip: StringName, what: StringName, otherwise: Variant = 0.0) -> Variant:
	return Fighter.BLOWS.get_animation(clip).get_meta(what, otherwise) if Fighter.BLOWS.has_animation(clip) else otherwise
