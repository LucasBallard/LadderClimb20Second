class_name FlowManager extends Node

@export var hand_size: int = 4

@onready var ui_manager: UIManager = %UIManager
@onready var second_timer: Timer = %SecondTimer

enum GamePhase {ROUND_START, PLAYER_TURN, AI_TURN, ROUND_END}

var draw_deck: Array[CardData]
var player_hand: Array[CardData]
var ai_hand: Array[CardData]
var pot_cards: Array[CardData]

var current_phase: GamePhase

var max_timer: int = 20
var time_remaining: int = 20
var current_score: int = 0
var current_pot_total: int = 0

var current_ladder_direction: RulesHelper.LadderDirection = RulesHelper.LadderDirection.ASCENDING

func _ready() -> void:

	generate_deck()
	shuffle_cards(draw_deck)

	#Populate the Player's hand
	draw_cards(player_hand, hand_size)
	
	for card in player_hand:
		ui_manager.instance_card(card, ui_manager.CardLocation.PLAYER)

	#Populate the AI's hand
	# draw_cards(ai_hand, hand_size)

	ui_manager.match_setup(max_timer, current_score, current_pot_total)

	ui_manager.card_clicked.connect(_on_card_card_clicked)

	_set_phase(GamePhase.PLAYER_TURN)

func generate_deck() -> void:
	for suit in CardData.CardSuit:
		for rank in CardData.CardRank:
			draw_deck.append(CardData.new(CardData.CardSuit[suit], CardData.CardRank[rank]))

func shuffle_cards(card_array: Array[CardData]) -> void:
	card_array.shuffle()

func draw_cards(hand: Array[CardData], amount: int) -> void:
	for index in amount:
		hand.append(draw_deck.pop_front())

func _set_phase(next_phase: GamePhase) -> void:
	current_phase = next_phase

	match current_phase:
		GamePhase.ROUND_START:
			second_timer.stop()
			ui_manager.set_player_hand_enabled_state(false)
		GamePhase.PLAYER_TURN:
			if second_timer.is_stopped() and time_remaining > 0:
				second_timer.start()
			ui_manager.set_player_hand_enabled_state(true)
		GamePhase.AI_TURN:
			ui_manager.set_player_hand_enabled_state(false)
		GamePhase.ROUND_END:
			second_timer.stop()
			ui_manager.set_player_hand_enabled_state(false)
			print("ROUND OVER : Final Score: %d" % current_score)

func _on_round_timer_timeout() -> void:
	
	if current_phase == GamePhase.ROUND_START or current_phase == GamePhase.ROUND_END:
		return

	time_remaining -= 1
	ui_manager.update_timer_label(time_remaining)

	if time_remaining <= 0: 
		print("TIMES UP")
		_set_phase(GamePhase.ROUND_END)
		return
	
	second_timer.start()

func _move_card_between_arrays(data: CardData, current_array: Array[CardData], destination_array: Array[CardData]):
	var current_index = current_array.find(data)

	var current_card = current_array.pop_at(current_index)

	destination_array.append(current_card)

func _on_card_card_clicked(data: CardData) -> void:

	if current_phase != GamePhase.PLAYER_TURN:
		return

	if RulesHelper.legal_play(current_pot_total, data.get_card_value(), current_ladder_direction):
		_move_card_between_arrays(data, player_hand, pot_cards)
		ui_manager.instance_card(data, ui_manager.CardLocation.POT)

	print("Card Clicked: %s" % [data.name])


