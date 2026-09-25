class_name HitFlash
extends Node
## Flashes a CanvasItem (sprite) white when hit. The tween runs on game time,
## so during a hit stop the target stays fully white: the classic arcade look.

const SHADER := preload("res://src/core/juice/flash.gdshader")

@export var target: CanvasItem
@export var duration: float = 0.12

var _material: ShaderMaterial
var _tween: Tween


func _ready() -> void:
	if target == null:
		target = get_parent() as CanvasItem
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	target.material = _material


func flash(color: Color = Color.WHITE) -> void:
	_material.set_shader_parameter(&"flash_color", color)
	_material.set_shader_parameter(&"flash_amount", 1.0)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_amount, 1.0, 0.0, duration)


func amount() -> float:
	return _material.get_shader_parameter(&"flash_amount")


func _set_amount(value: float) -> void:
	_material.set_shader_parameter(&"flash_amount", value)
