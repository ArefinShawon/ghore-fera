class_name ChoreBook
extends RefCounted
## Today's chores. Nani hands them out on the first talk of the day; each one
## pays its reward once. A new day clears the list until Nani is asked again.

signal changed
signal completed(id: String, reward: int)

const CHORES := [
	{"id": "feed_chickens", "title": "CHORE_FEED_CHICKENS", "reward": 10},
	{"id": "water_plants", "title": "CHORE_WATER_PLANTS", "reward": 10},
	{"id": "catch_fish", "title": "CHORE_CATCH_FISH", "reward": 15},
	{"id": "harvest_rice", "title": "CHORE_HARVEST_RICE", "reward": 20},
]

var day := 1
var assigned := false
var done: Dictionary = {}


static func ids() -> Array[String]:
	var out: Array[String] = []
	for c: Dictionary in CHORES:
		out.append(c["id"])
	return out


static func info(id: String) -> Dictionary:
	for c: Dictionary in CHORES:
		if c["id"] == id:
			return c
	return {}


static func from_dict(d: Dictionary) -> ChoreBook:
	var b := ChoreBook.new()
	b.day = maxi(int(d.get("day", 1)), 1)
	b.assigned = bool(d.get("assigned", false))
	var raw: Variant = d.get("done", {})
	if raw is Dictionary:
		for id in ids():
			if bool((raw as Dictionary).get(id, false)):
				b.done[id] = true
	return b


func to_dict() -> Dictionary:
	return {"day": day, "assigned": assigned, "done": done.duplicate()}


## Called with the save's day. A different day clears the list.
func start_day(new_day: int) -> void:
	if new_day == day:
		return
	day = new_day
	assigned = false
	done.clear()
	changed.emit()


func assign() -> void:
	if assigned:
		return
	assigned = true
	changed.emit()


func is_active(id: String) -> bool:
	return assigned and not done.has(id) and not info(id).is_empty()


func is_done(id: String) -> bool:
	return done.has(id)


func all_done() -> bool:
	return assigned and done.size() == CHORES.size()


## Marks a chore done and returns its reward (0 if it wasn't active).
func complete(id: String) -> int:
	if not is_active(id):
		return 0
	done[id] = true
	var reward: int = info(id)["reward"]
	completed.emit(id, reward)
	changed.emit()
	return reward
