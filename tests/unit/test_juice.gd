extends GutTest
## Hit stop and camera shake.


func before_each() -> void:
	Juice.enabled = true
	Juice.reset()  # a hit stop left over by an earlier test would outlast the waits below


func after_each() -> void:
	Juice.reset()
	Juice.enabled = true


func test_hit_stop_freezes_then_restores() -> void:
	Juice.hit_stop(0.05)
	assert_eq(Engine.time_scale, 0.0)
	assert_true(Juice.is_stopped())
	await wait_frames(6)
	assert_eq(Engine.time_scale, 1.0)
	assert_false(Juice.is_stopped())


func test_disabled_juice_does_nothing() -> void:
	Juice.enabled = false
	Juice.hit_stop(0.1)
	assert_eq(Engine.time_scale, 1.0)


func test_camera_shake_decays_to_rest() -> void:
	var camera := Camera2D.new()
	var shake := CameraShake.new()
	shake.set_process(false)
	camera.add_child(shake)
	add_child_autofree(camera)
	shake.add_trauma(2.0)
	assert_eq(shake.trauma, 1.0, "trauma is capped")
	var moved := false
	for i in 10:
		shake.step(0.016)
		moved = moved or camera.offset != Vector2.ZERO
	assert_true(moved, "camera moves while shaking")
	shake.step(2.0)
	assert_eq(shake.trauma, 0.0)
	assert_eq(camera.offset, Vector2.ZERO, "back to rest")


func test_hit_flash_goes_white_then_fades() -> void:
	var sprite := Sprite2D.new()
	var flash := HitFlash.new()
	sprite.add_child(flash)
	add_child_autofree(sprite)
	flash.flash()
	assert_eq(flash.amount(), 1.0)
	await wait_seconds(flash.duration + 0.1)
	assert_almost_eq(flash.amount(), 0.0, 0.01)
