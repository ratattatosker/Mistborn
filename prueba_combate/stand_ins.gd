class_name MistbornExternalCharacter
extends Node3D
## What the daggers of the game ask of the body they hang from (glass_daggers.gd), answered by You.

var you: Node

func get_bone_attachment(bone: StringName) -> BoneAttachment3D:
	return you.call(&"socket", bone)

func get_blow() -> StringName:
	return you.get(&"clip") if you.get(&"state") in [&"blow", &"kill"] else &""

func get_blow_second() -> float:
	return you.call(&"second")

func get_reach(_blow: StringName, _hand: StringName, _second: float) -> Vector3:
	return Vector3.ZERO
