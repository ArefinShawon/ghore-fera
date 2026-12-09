extends GutTest


func _texts(lines: Array) -> Array:
	return lines.map(func(l: Dictionary) -> String: return l["text"])


func test_first_talk_greets_and_gives_chores() -> void:
	var t := _texts(Nani.lines_for(ChoreBook.new()))
	assert_eq(t[0], "NANI_HELLO_1")
	assert_has(t, "NANI_CHORES_2")


func test_reminds_while_chores_are_left() -> void:
	var b := ChoreBook.new()
	b.assign()
	b.complete("catch_fish")
	assert_eq(_texts(Nani.lines_for(b)), ["NANI_REMIND"])


func test_thanks_when_all_done() -> void:
	var b := ChoreBook.new()
	b.assign()
	for id in ChoreBook.ids():
		b.complete(id)
	assert_eq(_texts(Nani.lines_for(b)), ["NANI_THANKS"])
