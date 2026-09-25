extends Boss
## Angelo, the developer: database-first. Uses the Hotfix once when low on health.

const HOTFIX_BELOW := 0.3

var hotfix_used: bool = false


func reset_fight() -> void:
	hotfix_used = false
	super()


func next_attack() -> StringName:
	if phase == 2 and not hotfix_used and health_ratio() <= HOTFIX_BELOW:
		hotfix_used = true
		return &"Hotfix"
	return super()
