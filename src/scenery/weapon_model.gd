extends "res://src/scenery/scenery_kit.gd"

## Weapon held in view with the glove that holds it, modelled in Blender
## (tools/blender/weapons.py). Muzzle toward -Z.

const MUZZLES := {
	"none": Vector3(0, 0.073, -0.32), "magnum": Vector3(0, 0.076, -0.52), "shotgun": Vector3(0, 0.092, -0.79), "smg": Vector3(0, 0.072, -0.52),
	"crossbow": Vector3(0, 0.079, -0.64), "launcher": Vector3(0, 0.07, -0.61), "tesla": Vector3(0, 0.07, -0.57),
}
# Everything the finish does not repaint.
const FITTINGS: Array[String] = ["leather", "sleeve", "rubber", "brass", "shell", "scope", "rope", "shaftwood", "fletch", "copper", "ceramic", "iron"]

var muzzle_at: Vector3
var kick: float = 0.0


func assemble(weapon: String, finish: String) -> void:
	muzzle_at = MUZZLES[weapon]
	var paint := {}
	for part: String in ["body", "grip", "trim"]:
		paint[part] = "finish:%s:%s" % [finish, part]
	for part in FITTINGS:
		paint[part] = "held:" + part
	model("weapon_" + weapon, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, paint)
	commit()
	for part: Node in get_children():
		(part as MeshInstance3D).layers = 2
		(part as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
