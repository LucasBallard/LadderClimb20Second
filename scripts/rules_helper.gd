class_name RulesHelper extends RefCounted

enum LadderDirection {ASCENDING, DESCENDING}

static func legal_play(pot_card_value: int, played_value: int, ladder_direction: LadderDirection) -> bool:
	
	if ladder_direction == LadderDirection.ASCENDING:
		return played_value >= pot_card_value
	
	return played_value <= pot_card_value

static func pot_scoring(total_cards: int, black_cards_sum: int, red_cards_sum: int) -> int:
	return (total_cards + black_cards_sum) * maxi(red_cards_sum, 1)

static func pot_cap_check(pot_total: int, pot_cap_value: int) -> bool:
	
	return pot_total >= pot_cap_value

static func get_playable_cards(hand: Array[CardData], pot_card_value: int, ladder_direction: LadderDirection) -> Array[CardData]:
	var playable: Array[CardData] = []

	for card_data in hand:
		if legal_play(pot_card_value, card_data.get_card_value(), ladder_direction):
			playable.append(card_data)
	return playable

static func ai_pick_card_to_play(playable_cards: Array[CardData]) -> CardData:
	
	print("AI PLAYABLE:")
	
	for card in playable_cards:
		print(card.name)

	var picked_card = playable_cards.pick_random()
	print("AI PLAYED CARD: %s" % picked_card.name)

	return picked_card