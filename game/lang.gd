class_name Lang
extends RefCounted
## Language helpers. Text strings live in i18n/strings.csv (bn default, en fallback).

const BN_DIGITS := "০১২৩৪৫৬৭৮৯"


static func to_bangla_digits(s: String) -> String:
	var out := ""
	for ch in s:
		var code := ch.unicode_at(0)
		if code >= 48 and code <= 57:
			out += BN_DIGITS[code - 48]
		else:
			out += ch
	return out


static func is_bangla() -> bool:
	return TranslationServer.get_locale().begins_with("bn")


## Formats a number in the current language's digits.
static func num(value: Variant) -> String:
	var s := str(value)
	return to_bangla_digits(s) if is_bangla() else s
