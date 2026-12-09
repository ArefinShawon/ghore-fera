extends Control
## Week-1 placeholder screen: shows the title and a Bangla shaping test.

const BANGLA_TEST := "ক্ষ ঞ্জ ন্ত্র স্ক্র যুক্তবর্ণ\n০১২৩৪৫৬৭৮৯"


func _ready() -> void:
	$Center/Box/Test.text = BANGLA_TEST
