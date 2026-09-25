extends GutTest
## HealthComponent: damage, i-frames, death, healing.

var health: HealthComponent


func before_each() -> void:
	health = HealthComponent.new()
	health.max_health = 5
	health.invulnerability_time = 1.0
	add_child_autofree(health)
	health.set_physics_process(false)  # time is advanced manually with tick()


func test_starts_full() -> void:
	assert_eq(health.current, 5)


func test_damage_starts_iframes() -> void:
	assert_eq(health.damage(2), 2)
	assert_eq(health.damage(2), 0, "blocked by i-frames")
	health.tick(1.01)
	assert_eq(health.damage(2), 2)
	assert_eq(health.current, 1)


func test_dies_once_at_zero() -> void:
	watch_signals(health)
	health.invulnerability_time = 0.0
	health.damage(3)
	health.damage(3)
	health.damage(3)
	assert_eq(health.current, 0)
	assert_true(health.is_dead())
	assert_signal_emit_count(health, "died", 1)


func test_manual_invulnerability_blocks_damage() -> void:
	health.invulnerable = true
	assert_eq(health.damage(1), 0)


func test_kill_ignores_iframes() -> void:
	health.damage(1)
	watch_signals(health)
	health.kill()
	assert_true(health.is_dead())
	assert_signal_emitted(health, "died")


func test_heal_caps_and_ignores_dead() -> void:
	health.invulnerability_time = 0.0
	health.damage(3)
	assert_eq(health.heal(10), 3)
	assert_eq(health.current, 5)
	health.kill()
	assert_eq(health.heal(1), 0)


func test_hitbox_hits_each_target_once_per_activation() -> void:
	var hitbox: Hitbox = autofree(Hitbox.new())
	var target: Area2D = autofree(Area2D.new())
	assert_true(hitbox.can_hit(target))
	hitbox.register_hit(target)
	assert_false(hitbox.can_hit(target))
	hitbox.activate()
	assert_true(hitbox.can_hit(target))
	hitbox.register_hit(target)
	hitbox.repeat_hits = true
	assert_true(hitbox.can_hit(target), "hazards hit repeatedly")
