extends Node

# PASS

var card_deck: Array[CardData]

func _ready() -> void:
	generate_deck()
	print("Deck Size: %s" % [card_deck.size()])
	for card in card_deck:
		print("%s : %s : %s : %s" % [card._get_rank_string(), card._get_suit_string(), card.color , (card.get_face_texture() != null)])

	print("Legal Ascending: %s" % [str(RulesHelper.legal_play(5, 6, RulesHelper.LadderDirection.ASCENDING))]) #true
	print("Illegal Ascending: %s" % [str(RulesHelper.legal_play(5, 4, RulesHelper.LadderDirection.ASCENDING))]) 

	print("Legal Ascending: %s" % [str(RulesHelper.legal_play(5, 4, RulesHelper.LadderDirection.DESCENDING))])
	print("Illegal Descending: %s" % [str(RulesHelper.legal_play(5, 6, RulesHelper.LadderDirection.DESCENDING))]) #false

	print("Tied Ascending: %s" % [str(RulesHelper.legal_play(5, 5, RulesHelper.LadderDirection.ASCENDING))])
	print("Tied Descending: %s" % [str(RulesHelper.legal_play(5, 5, RulesHelper.LadderDirection.DESCENDING))])

	print("Boundary Ascending: %s" % [str(RulesHelper.legal_play(1, 13, RulesHelper.LadderDirection.ASCENDING))])
	print("Boundary Descending: %s" % [str(RulesHelper.legal_play(13, 1, RulesHelper.LadderDirection.DESCENDING))])

	print("Pot Score: %s" % [str(RulesHelper.pot_scoring(10, 50, 2))]) #120
	print("Pot Score No Red: %s" % [str(RulesHelper.pot_scoring(5, 20, 0))]) #25
	print("Pot Score All Red: %s" % [str(RulesHelper.pot_scoring(3, 0, 10))]) #30

	print("Pot Cap Check: %s" % [str(RulesHelper.pot_cap_check(100, 50))]) #true
	print("Pot Cap Exact: %s" % [str(RulesHelper.pot_cap_check(50, 50))]) #true
	print("Pot Cap Below: %s" % [str(RulesHelper.pot_cap_check(49, 50))]) #false



func generate_deck() -> void:
	for suit in CardData.CardSuit:
		for rank in CardData.CardRank:
			card_deck.append(CardData.new(CardData.CardSuit[suit], CardData.CardRank[rank]))