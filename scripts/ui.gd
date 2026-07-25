extends Control

@onready var ammo = $Ammo

var ammo_tween: Tween

func update_ammo(value: int):

	if ammo_tween:
		ammo_tween.kill()

	ammo.scale = Vector2.ONE

	ammo_tween = create_tween()
	ammo_tween.tween_property(ammo, "scale", Vector2(0.85, 0.85), 0.05)
	ammo_tween.tween_property(ammo, "scale", Vector2(1.15, 1.15), 0.08)
	ammo_tween.tween_property(ammo, "scale", Vector2.ONE, 0.06)
