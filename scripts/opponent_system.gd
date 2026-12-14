class_name OpponentSystem
extends RefCounted

const DEFINITIONS := {
	"THE DEALER": {
		"ability_name": "HOUSE RULES",
		"description": "A disciplined opponent with standard blackjack rules."
	},
	"THE SHARK": {
		"ability_name": "DEBT COLLECTOR",
		"description": "A doubled hand that loses costs 2 additional health."
	},
	"THE REAPER": {
		"ability_name": "SOUL TOLL",
		"description": "Losses deal 1 additional damage. Pushes drain 1 health."
	}
}

static func get_definition(opponent_name: String) -> Dictionary:
	if not DEFINITIONS.has(opponent_name):
		return DEFINITIONS["THE DEALER"].duplicate(true)
	return DEFINITIONS[opponent_name].duplicate(true)

static func resolve_loss(opponent_name: String, base_damage: int, doubled: bool) -> Dictionary:
	var damage := maxi(0, base_damage)
	var message := ""
	match opponent_name:
		"THE SHARK":
			if doubled:
				damage += 2
				message = "DEBT COLLECTOR: THE SHARK PUNISHES YOUR DOUBLED LOSS (+2 DAMAGE)."
		"THE REAPER":
			damage += 1
			message = "SOUL TOLL: THE REAPER ADDS +1 DAMAGE."
	return {"damage": damage, "message": message}

static func resolve_push(opponent_name: String) -> Dictionary:
	if opponent_name == "THE REAPER":
		return {
			"health_loss": 1,
			"message": "SOUL TOLL: THE REAPER CLAIMS 1 HEALTH ON A PUSH."
		}
	return {"health_loss": 0, "message": ""}
