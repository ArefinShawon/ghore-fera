extends GutTest
## The ripe rice resets each day and only counts once every section is cut.

var book: ChoreBook
var chore: HarvestRice


func before_each() -> void:
	book = ChoreBook.new()
	book.assign()
	chore = HarvestRice.new()
	chore.setup(book, null, null)
	add_child_autofree(chore)


func test_pays_after_last_section() -> void:
	chore._on_cut(null, 0)
	chore._on_cut(null, 1)
	assert_false(book.is_done("harvest_rice"))
	chore._on_cut(null, 2)
	assert_true(book.is_done("harvest_rice"))
	assert_eq(book.complete("harvest_rice"), 0, "pays once")


func test_cut_sections_reappear_on_a_new_day() -> void:
	chore._on_cut(null, 0)
	assert_true(chore.cut[0])
	book.start_day(2)
	chore._process(0.1)
	assert_false(chore.cut[0], "unassigned new day regrows the rice")


func test_reward_is_twenty() -> void:
	assert_eq(ChoreBook.info("harvest_rice")["reward"], 20)
