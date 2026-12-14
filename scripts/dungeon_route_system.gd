class_name DungeonRouteSystem
extends RefCounted

const ROUTES := {
	"sanctuary": {
		"name": "SANCTUARY",
		"description": "Restore up to 4 health before the next table.",
		"effect": "heal"
	},
	"treasure": {
		"name": "TREASURE VAULT",
		"description": "Gain 4 shield to absorb incoming damage.",
		"effect": "shield"
	},
	"elite": {
		"name": "ELITE TABLE",
		"description": "Face an opponent with +4 health; gain +2 run damage.",
		"effect": "elite"
	}
}

static func route_ids() -> Array[String]:
	var ids: Array[String] = []
	for route_id in ROUTES:
		ids.append(route_id)
	ids.sort()
	return ids

static func is_valid_route(route_id: String) -> bool:
	return ROUTES.has(route_id)

static func get_route(route_id: String) -> Dictionary:
	if not ROUTES.has(route_id):
		return {}
	return ROUTES[route_id].duplicate(true)
