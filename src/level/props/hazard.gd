extends Hitbox
## Exposed cables: damages the player on contact, again after each i-frame window.


func _ready() -> void:
	parryable = false
	var sprite: AnimatedSprite2D = $Sprite
	sprite.sprite_frames = SpriteSheets.get_frames(&"hazard")
	sprite.play(&"idle")
