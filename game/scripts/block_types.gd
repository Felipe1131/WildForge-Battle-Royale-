class_name BlockTypes
extends RefCounted

const GRASS := "grass"
const DIRT := "dirt"
const STONE := "stone"
const WOOD := "wood"
const LEAVES := "leaves"

const DEFS := {
	GRASS: {
		"label": "Grama",
		"color": Color(0.3, 0.58, 0.25),
		"hardness": 0.9,
		"drop": "terra",
		"drop_amount": 1
	},
	DIRT: {
		"label": "Terra",
		"color": Color(0.42, 0.3, 0.16),
		"hardness": 0.8,
		"drop": "terra",
		"drop_amount": 1
	},
	STONE: {
		"label": "Pedra",
		"color": Color(0.5, 0.52, 0.56),
		"hardness": 2.6,
		"drop": "pedra",
		"drop_amount": 1
	},
	WOOD: {
		"label": "Tronco",
		"color": Color(0.5, 0.32, 0.15),
		"hardness": 1.5,
		"drop": "madeira",
		"drop_amount": 1
	},
	LEAVES: {
		"label": "Folhas",
		"color": Color(0.16, 0.45, 0.18),
		"hardness": 0.35,
		"drop": "",
		"drop_amount": 0
	}
}


static func get_def(type: String) -> Dictionary:
	return DEFS.get(type, DEFS[DIRT])
