class_name ModuleSelect
extends CardChoice
## Between two COMMESSA phases: pick one of the Radicle modules on offer.

signal chosen(module: CommessaModule)

var offers: Array[CommessaModule] = []
## Modules already taken in this commessa (ids, repeated when stacked).
var owned: Array[StringName] = []


func _ready() -> void:
	title = tr("COMMESSA_MODULE_TITLE")
	for m in offers:
		var count := owned.count(m.id)
		cards.append({"title": tr(m.name_key), "lines": [tr(m.desc_key)],
				"footer": tr("COMMESSA_OWNED") % count if count > 0 else ""})
	picked.connect(_on_picked)
	super._ready()


func _on_picked(i: int) -> void:
	chosen.emit(offers[i])
