class_name SaveData
extends RefCounted
## The game save: who the player is and where they are in the year.

const VERSION := 1
const GENDERS := ["girl", "boy"]
const MAX_NAME_LENGTH := 16
const OUTFITS := {
	"girl": [Color("c8383c"), Color("2f8f8a"), Color("e0a82e")],
	"boy": [Color("3a6fb0"), Color("4f8f3a"), Color("d0702c")],
}

var has_player := false
var gender := "girl"
var player_name := ""
var outfit := 0
var day := 1
var season := "shorot"
var coins := 0
## ChoreBook.to_dict() for the current day.
var chores: Dictionary = {}


static func load_from(path: String) -> SaveData:
	var d := JsonStore.read(path)
	if d.has(JsonStore.CORRUPT_KEY):
		JsonStore.backup_corrupt(path)
		d = {}
	return from_dict(migrate(d))


## Upgrades older save formats step by step to VERSION.
static func migrate(d: Dictionary) -> Dictionary:
	if d.is_empty():
		return d
	var v := int(d.get("version", 0))
	if v < 1:
		# Pre-release saves had no version and stored the name as "name".
		if d.has("name") and not d.has("player_name"):
			d["player_name"] = d["name"]
		d["version"] = 1
	return d


static func from_dict(d: Dictionary) -> SaveData:
	var s := SaveData.new()
	s.has_player = bool(d.get("has_player", false))
	var g := str(d.get("gender", s.gender))
	s.gender = g if g in GENDERS else "girl"
	s.player_name = clean_name(str(d.get("player_name", "")))
	s.outfit = clampi(int(d.get("outfit", 0)), 0, OUTFITS[s.gender].size() - 1)
	s.day = maxi(int(d.get("day", 1)), 1)
	s.season = str(d.get("season", s.season))
	s.coins = maxi(int(d.get("coins", 0)), 0)
	var ch: Variant = d.get("chores", {})
	s.chores = ch if ch is Dictionary else {}
	return s


static func clean_name(raw: String) -> String:
	return raw.strip_edges().left(MAX_NAME_LENGTH)


func outfit_color() -> Color:
	return OUTFITS[gender][outfit]


func to_dict() -> Dictionary:
	return {
		"version": VERSION,
		"has_player": has_player,
		"gender": gender,
		"player_name": player_name,
		"outfit": outfit,
		"day": day,
		"season": season,
		"coins": coins,
		"chores": chores,
	}


func save_to(path: String) -> bool:
	return JsonStore.write(path, to_dict())
