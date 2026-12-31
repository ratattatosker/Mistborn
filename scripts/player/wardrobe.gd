class_name MistbornWardrobe
extends Node

## What you go out in (director 2026-12-31): the mist cloak is yours to put on and take off, on the
## second page of the wheel. Only the Mistborn wear it, so by day it says what you are: the common soldier
## looks the other way until you make trouble, the men who hunt Allomancers do not, and nobody in the
## crowd will hide you. When the mist rises you put it on by yourself.

enum Outfit { CAPE, STREET, UNIFORM }
const NAMES: Array[String] = ["Capa de bruma", "Ropa de calle", "Uniforme"]
const DESCRIPTION: Array[String] = ["de noche, nacido de la bruma", "de día, uno más", "de lejos, uno de ellos"]

signal changed(outfit: Outfit)

var cape_on := true
var _time: MistbornDayClock
@onready var _player := get_parent() as CharacterBody3D
@onready var _disguise := _player.get_node("Disguise") as MistbornDisguise

func _process(_delta: float) -> void:
	_time = MistbornDayClock.of(get_tree())
	if _time != null:
		_time.part_changed.connect(_on_part)
		set_process(false)

func _on_part(part: MistbornDayClock.Part) -> void:
	if part == MistbornDayClock.Part.NIGHT and not cape_on:
		cape_on = true
		show_cape()
		changed.emit(Outfit.CAPE)

func current() -> Outfit:
	return Outfit.UNIFORM if _disguise.is_worn() else (Outfit.CAPE if cape_on else Outfit.STREET)

func can_wear(outfit: Outfit) -> bool:
	return outfit != Outfit.UNIFORM or _disguise.is_worn()

func wear(outfit: Outfit) -> void:
	if outfit == current():
		return
	if outfit == Outfit.UNIFORM:
		get_tree().call_group("mistborn_metal_hud", "show_message", "Quítaselo a un guardia sin sentido, con G", 3.0)
		return
	cape_on = outfit == Outfit.CAPE
	_disguise.take_off()
	show_cape()
	var sfx := get_tree().get_first_node_in_group("mistborn_sfx")
	if sfx != null:
		sfx.call("play", "rest", -10.0)
	changed.emit(outfit)

func show_cape() -> void:
	var cloak := _player.find_child("MistCloak", true, false) as MistbornMistCloak
	if cloak != null:
		cloak.hang(cape_on and not _disguise.is_worn())

func is_daylight() -> bool:
	return _time != null and _time.running and _time.part != MistbornDayClock.Part.NIGHT

## In the light and in the cloak: whoever sees you knows.
func is_marked() -> bool:
	return is_daylight() and cape_on and not _disguise.is_worn()

## In the light and in plain clothes.
func is_plain() -> bool:
	return is_daylight() and not cape_on and not _disguise.is_worn()
