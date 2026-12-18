class_name EncounterDirector
extends RefCounted

const ENCOUNTERS := [
	{"name": "THE DEALER", "title": "The House Always Watches", "health": 12},
	{"name": "THE SHARK", "title": "A Debt With Teeth", "health": 16},
	{"name": "THE REAPER", "title": "One Last Hand", "health": 22}
]
const SURVIVAL_HEALTH_PER_CYCLE := 4

static func encounter_count() -> int:
	return ENCOUNTERS.size()

static func get_encounter(mode: String, encounter_index: int) -> Dictionary:
	if encounter_index < 0 or ENCOUNTERS.is_empty():
		return {}
	if mode == "dungeon":
		if encounter_index >= ENCOUNTERS.size():
			return {}
		return ENCOUNTERS[encounter_index].duplicate(true)
	var cycle := int(encounter_index / ENCOUNTERS.size())
	var encounter: Dictionary = ENCOUNTERS[posmod(encounter_index, ENCOUNTERS.size())].duplicate(true)
	encounter["cycle"] = cycle + 1
	encounter["health"] = int(encounter.health) + cycle * SURVIVAL_HEALTH_PER_CYCLE
	return encounter
