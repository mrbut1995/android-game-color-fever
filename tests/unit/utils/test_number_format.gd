extends TestCase

func test_with_commas_groups_thousands() -> void:
	assert_eq(NumberFormat.with_commas(0), "0")
	assert_eq(NumberFormat.with_commas(999), "999")
	assert_eq(NumberFormat.with_commas(3920), "3,920")
	assert_eq(NumberFormat.with_commas(1234567), "1,234,567")

func test_with_commas_keeps_sign() -> void:
	assert_eq(NumberFormat.with_commas(-4500), "-4,500")
