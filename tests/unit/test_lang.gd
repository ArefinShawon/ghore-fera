extends GutTest

var _old_locale := ""


func before_each() -> void:
	_old_locale = TranslationServer.get_locale()


func after_each() -> void:
	TranslationServer.set_locale(_old_locale)


func test_bangla_digits() -> void:
	assert_eq(Lang.to_bangla_digits("120"), "১২০")
	assert_eq(Lang.to_bangla_digits("দিন 3, 8:30"), "দিন ৩, ৮:৩০")


func test_num_follows_locale() -> void:
	TranslationServer.set_locale("bn")
	assert_eq(Lang.num(45), "৪৫")
	TranslationServer.set_locale("en")
	assert_eq(Lang.num(45), "45")


func test_translations_load_in_both_languages() -> void:
	TranslationServer.set_locale("bn")
	assert_eq(TranslationServer.translate(&"START"), "শুরু করো")
	TranslationServer.set_locale("en")
	assert_eq(TranslationServer.translate(&"START"), "Start")


func test_missing_bangla_falls_back_to_english() -> void:
	TranslationServer.set_locale("bn")
	assert_eq(TranslationServer.translate(&"TEST_EN_ONLY"), "English only")
