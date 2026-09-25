class_name PhysicsLayers
extends RefCounted
## Collision layer bit values, mirroring [layer_names] in project.godot.

const WORLD := 1 << 0          # 1  solid tiles
const PLAYER := 1 << 1         # 2  player body
const ENEMY := 1 << 2          # 3  enemy bodies
const PLAYER_HITBOX := 1 << 3  # 4  player attacks
const ENEMY_HITBOX := 1 << 4   # 5  enemy attacks and hazards
const PICKUP := 1 << 5         # 6  collectibles
const LADDER := 1 << 6         # 7  ladder areas
const PLATFORM := 1 << 7       # 8  one-way platforms

const PLATFORM_LAYER_NUMBER := 8
