# globals.gd
extends Node

var edit_mode: bool = false
var map_db: SQLite = null          # will be set by the map loader node

# Central in-memory map storage — accessed by World and EditPanel
var map_tiles: Dictionary = {
	"ground":      [] as Array[Dictionary],
	"first_floor": [] as Array[Dictionary],
	"catacombs":   [] as Array[Dictionary]
}

# Debug floor textures — used by World.gd
const EXTERIOR_FLOOR_TEXTURE: String = "res://textures/city/GrassGroundDebug.png"
const INTERIOR_FLOOR_TEXTURE: String = "res://textures/city/StoneFloorDebug.png"

# Central texture map — used by both World and EditMenu
const TEXTURE_MAP: Dictionary = {
	1:   "res://textures/city/DayStoneWall.png",
	2:   "res://textures/city/DayStoneWall.png",
	3:   "res://textures/city/DayStoneWall.png",
	32:  "res://textures/city/DayBrickDoor.png",
	33:  "res://textures/city/DayStoneDoor.png",
	64:  "res://textures/city/DayBrickMossy.png",
	66:  "res://textures/city/DaySmallBrickDoor.png",
	95:  "res://textures/city/DayWoodenWall.png",
	96:  "res://textures/city/DayBrickWindow.png",
	98:  "res://textures/city/DayWoodenDoor.png",
	160: "res://textures/city/DaySmallBrick.png",
	163: "res://textures/city/DayWoodenFrame.png",
	175: "res://textures/city/DaySmallBrick.png",
	243: "res://textures/city/DayWoodenWindow.png",
	255: "res://textures/city/DaySmallBrickWindow.png",
	#Catacombs
	364: "res://textures/city/NightBrickMossy.png"
}

# Human-readable helpers (used by EditPanel export)
const TYPE_NAMES := {
	0: "interior",
	1: "exterior",
	2: "not_passable",
	3: "unknown"
}

const SPRITE_NAMES := {
	0: "none",
	1: "lamp",
	2: "tree",
	3: "column",
	4: "table",
	7: "vase"
}

# Trade goods (unchanged)
const TRADE_GOODS = {
	"gem": 11,
	"spice": 12,
	"pigment": 13,
	"ore": 14,
	"hide": 15,
	"tar": 16,
	"groats": 150
}

# Body textures (unchanged)
const BODY_TEXTURES = {
	"male_human": "res://textures/newChar/MaleHuman.png",
	"male_dwarf": "res://textures/newChar/MaleDwarf.png",
	"male_elf": "res://textures/newChar/MaleElf.png",
	"female_human": "res://textures/newChar/FemaleHuman.png",
	"female_dwarf": "res://textures/newChar/FemaleDwarf.png",
	"female_elf": "res://textures/newChar/FemaleElf.png",
	"default": "res://textures/newChar/MaleHuman.png"
}

# Stat ranges (unchanged, reflecting 1-99 for stats, 1-500 for inheritance)
const STAT_RANGES = {
	"str": {"min": 1, "max": 99},
	"int": {"min": 1, "max": 99},
	"health": {"min": 1, "max": 99},
	"speed": {"min": 1, "max": 99},
	"inheritance": {"min": 1, "max": 500}
}

# Racial bonuses (unchanged)
const RACIAL_BONUSES = {
	"human": {"str": 0, "int": 0, "health": 0, "speed": 0, "inheritance": 0},
	"dwarf": {"str": 5, "int": -2, "health": 5, "speed": -5, "inheritance": 0},
	"elf": {"str": -2, "int": 5, "health": -5, "speed": 5, "inheritance": 0}
}

const DAYS_OF_WEEK = {
	"Wodens day": 1,
	"Thors day": 2
}
#Best guess of days from grok: [Will have to play to confirm]
#1: Woden’s day (Wednesday)
#2: Thor’s day (Thursday)
#3: Frige’s day (Friday)
#4: Satur’s day (Saturday)
#5: Sun’s day (Sunday)
#6: Moon’s day (Monday)
#7: Tyr’s day (Tuesday)

# Variables to store character data
var character_stats: Dictionary = {
	"str": 0,
	"int": 0,
	"health": 0,
	"speed": 0,
	"inheritance": 0
}
var selected_race: String = "human"
var selected_gender: String = "male"
