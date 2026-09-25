class_name StoreItem
extends Resource
## An item of the Radicle Store (Black Tiger's merchant).

@export var id: StringName = &"patch"
@export var name_key: String = ""
@export var description_key: String = ""
@export var price: int = 50
## 0 = unlimited.
@export var max_purchases: int = 0
