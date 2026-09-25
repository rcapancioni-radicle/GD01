class_name Fx
extends RefCounted
## One-shot visual effects built in code (no scene files): pixel particle
## bursts and floating score popups. Spawned into the "fx_layer" group node
## (the level's Effects node) or, as a fallback, the current scene.

const PAPER_COLORS: Array[Color] = [Color("#F4F1E8"), Color("#FFFFFF"), Color("#FFE27A"), Color("#CFEBD9")]
const DUST_COLORS: Array[Color] = [Color("#B8B0A0"), Color("#8C8578")]
const SPARK_COLORS: Array[Color] = [Color("#FFF3A0"), Color("#FF9A3C")]


## Sheets of paper and post-its flying out (hits and "out of the meeting").
static func paper_burst(context: Node, at: Vector2, amount: int = 14) -> void:
	_burst(context, at, amount, PAPER_COLORS, 0.7, 110.0, 180.0, Vector2(2, 3), 260.0)


static func dust(context: Node, at: Vector2) -> void:
	_burst(context, at, 6, DUST_COLORS, 0.35, 40.0, 90.0, Vector2(1, 2), 40.0, Vector2.UP)


static func sparks(context: Node, at: Vector2) -> void:
	_burst(context, at, 5, SPARK_COLORS, 0.2, 60.0, 180.0, Vector2(1, 2), 0.0)


## Floating "+100" that rises and fades.
static func score_popup(context: Node, at: Vector2, text: String, color: Color = Color.WHITE) -> void:
	var host := _host(context)
	if host == null:
		return
	var label := Label.new()
	label.text = text
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(64, 8)
	label.z_index = 50
	host.add_child(label)
	label.global_position = (at - Vector2(32, 8)).round()
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 14.0, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.3)
	tween.tween_callback(label.queue_free)


static func _burst(context: Node, at: Vector2, amount: int, colors: Array[Color], lifetime: float,
		speed_min: float, speed_max: float, size: Vector2, gravity: float,
		direction: Vector2 = Vector2.UP) -> void:
	var host := _host(context)
	if host == null:
		return
	var particles := CPUParticles2D.new()
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = amount
	particles.lifetime = lifetime
	particles.direction = direction
	particles.spread = 80.0
	particles.initial_velocity_min = speed_min
	particles.initial_velocity_max = speed_max
	particles.gravity = Vector2(0, gravity)
	particles.scale_amount_min = size.x
	particles.scale_amount_max = size.y
	particles.angular_velocity_min = -360.0
	particles.angular_velocity_max = 360.0
	# Constant interpolation = each particle gets exactly one of the palette colors.
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var offsets := PackedFloat32Array()
	for i in colors.size():
		offsets.append(float(i) / colors.size())
	ramp.offsets = offsets
	ramp.colors = PackedColorArray(colors)
	particles.color_initial_ramp = ramp
	particles.z_index = 40
	host.add_child(particles)
	particles.global_position = at
	particles.emitting = true
	particles.finished.connect(particles.queue_free)


static func _host(context: Node) -> Node:
	if context == null or not context.is_inside_tree():
		return null
	var layer := context.get_tree().get_first_node_in_group(&"fx_layer")
	return layer if layer else context.get_tree().current_scene
