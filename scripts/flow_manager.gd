extends Node

var draw_deck = Array[CardData]
var player_hand = Array[CardData]
var ai_hand = Array[CardData]
var pot_cards = Array[CardData]

@export var hand_size: int = 4

func generate_deck() -> void:
	for suit in CardData.CardSuit:
		for rank in CardData.CardRank:
			draw_deck.append(CardData.new(CardData.CardSuit[suit], CardData.CardRank[rank]))

func shuffle_cards(card_array: Array[CardData]) -> void:
	card_array.shuffle()