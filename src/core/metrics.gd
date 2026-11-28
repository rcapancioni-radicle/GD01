class_name Metrics
extends RefCounted
## Funnel events of the web game (quick start, finish, shares, contact clicks). Nothing
## is sent by the game itself: in the browser each event is handed to
## `window.gd01Metrics(name, data)` if the hosting page defines it, so the analytics
## tool (and the visitors' consent) stays a decision of the page, not of the game.

static var counts: Dictionary[StringName, int] = {}


static func event(name: StringName, data: Dictionary = {}) -> void:
	counts[name] = int(counts.get(name, 0)) + 1
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.gd01Metrics && window.gd01Metrics(%s, %s)" % [
			JSON.stringify(String(name)), JSON.stringify(data)], true)
