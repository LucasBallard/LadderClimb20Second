class_name RulesHelper extends RefCounted

enum LadderDirection {ASCENDING, DESCENDING}

static func legal_play(pot_value: int, played_value: int, ladder_direction: LadderDirection) -> bool:

	# Handle the first play of the pot
	if pot_value == 0:
		return true

	if ladder_direction == LadderDirection.ASCENDING:
		return played_value >= pot_value
	
	return played_value <= pot_value

static func pot_scoring(total_cards: int, black_cards_sum: int, red_cards_sum: int) -> int:
	return (total_cards + black_cards_sum) * maxi(red_cards_sum, 1)


static func pot_cap_check(pot_total: int, pot_cap_value: int) -> bool:
	
	return pot_total >= pot_cap_value