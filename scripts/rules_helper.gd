class_name RulesHelper extends RefCounted

enum LadderDirection {ASCENDING, DESCENDING}

static func legal_play(pot_card_value: int, played_value: int, ladder_direction: LadderDirection) -> bool:
	
	if ladder_direction == LadderDirection.ASCENDING:
		return played_value >= pot_card_value
	
	return played_value <= pot_card_value

static func pot_scoring(total_cards: int, black_cards_sum: int, red_cards_sum: int) -> int:
	return (total_cards + black_cards_sum) * maxi(red_cards_sum, 1)

static func score_pot(cards: Array[CardData]) -> int:
	var total_cards: int = cards.size()
	var black_sum: int = 0
	var red_sum: int = 0

	for card in cards:
		if card.get_card_color() == CardData.CardColor.BLACK:
			black_sum += card.rank
		else:
			red_sum += card.rank

	return (total_cards + black_sum) * maxi(red_sum, 1)

static func project_pot_score(card_data: CardData, pot_cards: Array[CardData]) -> int:
	var next_pot: Array[CardData] = pot_cards.duplicate()
	next_pot.append(card_data)
	return score_pot(next_pot)

static func pot_cap_check(pot_total: int, pot_cap_value: int) -> bool:	
	return pot_total >= pot_cap_value

static func get_playable_cards(hand: Array[CardData], pot_card_value: int, ladder_direction: LadderDirection) -> Array[CardData]:
	var playable: Array[CardData] = []

	for card_data in hand:
		if legal_play(pot_card_value, card_data.get_card_value(), ladder_direction):
			playable.append(card_data)
	return playable

static func get_lowest_card(hand: Array[CardData]) -> CardData:
	
	var min_card: CardData = hand[0]

	for card_data in hand:
		if card_data.get_card_value() < min_card.get_card_value():
			min_card = card_data
	
	return min_card

static func get_highest_card(hand: Array[CardData]) -> CardData:

	var max_card: CardData = hand[0]

	for card_data in hand:
		if card_data.get_card_value() > max_card.get_card_value():
			max_card = card_data
	
	return max_card

static func ai_pick_card_to_play(playable_cards: Array[CardData], pot_cards: Array[CardData], pot_cap: int) -> CardData:
	var pot_bust_cards: Array[CardData] = []

	for card_data in playable_cards:
		if pot_cap_check(project_pot_score(card_data, pot_cards), pot_cap):
			pot_bust_cards.append(card_data)

	var picked_card: CardData = get_lowest_card(playable_cards) if pot_bust_cards.is_empty() else get_highest_card(pot_bust_cards)
	print("AI PLAYED CARD: %s" % picked_card.name)
	return picked_card