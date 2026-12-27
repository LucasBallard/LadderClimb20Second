extends Node

@export var hand_size: int = 4

enum GamePhase {REVEAL, PLAYER_TURN, AI_TURN, ROUND_END}

var draw_deck = Array[CardData]
var player_hand = Array[CardData]
var ai_hand = Array[CardData]
var pot_cards = Array[CardData]

var current_phase: GamePhase = GamePhase.PLAYER_TURN

func generate_deck() -> void:
	for suit in CardData.CardSuit:
		for rank in CardData.CardRank:
			draw_deck.append(CardData.new(CardData.CardSuit[suit], CardData.CardRank[rank]))

func shuffle_cards(card_array: Array[CardData]) -> void:
	card_array.shuffle()


func _set_phase(next_phase: GamePhase) -> void:
	current_phase = next_phase

	match current_phase:
		GamePhase.REVEAL:
			return
		GamePhase.PLAYER_TURN:
			return
		GamePhase.AI_TURN:
			return
		GamePhase.ROUND_END:
			return
		_: return
