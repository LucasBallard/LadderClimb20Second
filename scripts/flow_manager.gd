class_name FlowManager extends Node

# TODO: Potentially implement showing the player if a card will bust the cap if played into the current pot. Maybe a different highlight or just the bust value. 

@export var testing: bool = false
@export var hand_size: int = 4
@export var pot_cap: int = 200

@onready var ui_manager: UIManager = %UIManager
@onready var second_timer: Timer = %SecondTimer

enum GamePhase {ROUND_START, PLAYER_TURN, AI_TURN, ROUND_END}

#region CardData Arrays
var draw_deck: Array[CardData]
var player_hand: Array[CardData]
var ai_hand: Array[CardData]
var pot_cards: Array[CardData]
#endregion

#region Scoring Variables
var player_score: int = 0
var opponent_score: int = 0
var current_pot_score: int = 0
#endregion

var current_phase: GamePhase

var max_timer: int = 20
var time_remaining: int = 20

var current_ladder_direction: RulesHelper.LadderDirection = RulesHelper.LadderDirection.ASCENDING

#region Lifecycle & Deck

func _ready() -> void:

	generate_deck()
	shuffle_cards(draw_deck)

	if testing: print("PLAYER STARTING HAND")
	#Populate the Player's hand
	for i in range(hand_size):
		_draw_card(player_hand, ui_manager.CardLocation.PLAYER)
		if testing: print(player_hand[i].name)

	if testing: print("AI STARTING HAND")
	#Populate the AI's hand
	for i in range(hand_size):
		_draw_card(ai_hand, ui_manager.CardLocation.OPPONENT)
		if testing: print(ai_hand[i].name)

	ui_manager.card_clicked.connect(_on_card_clicked)
	ui_manager.start_round_button_pressed.connect(_on_start_round_button_pressed)
	ui_manager.card_play_tween_anim_finished.connect(_on_card_play_tween_anim_finished)

	_set_phase(GamePhase.ROUND_START)

func generate_deck() -> void:
	for suit in CardData.CardSuit:
		for rank in CardData.CardRank:
			draw_deck.append(CardData.new(CardData.CardSuit[suit], CardData.CardRank[rank]))

func shuffle_cards(card_array: Array[CardData]) -> void:
	card_array.shuffle()

func _draw_card(hand: Array[CardData], location: UIManager.CardLocation) -> void:
	
	if draw_deck.is_empty(): return

	var drawn_card: CardData = draw_deck.pop_front()
	hand.append(drawn_card)
	ui_manager.instance_card(drawn_card, location)
	
#endregion

#region State Machine & Timer

func _set_phase(next_phase: GamePhase) -> void:
	
	if (next_phase == GamePhase.PLAYER_TURN or next_phase == GamePhase.AI_TURN) and player_hand.is_empty() and ai_hand.is_empty():
		_set_phase(GamePhase.ROUND_END)
		return
	
	current_phase = next_phase

	match current_phase:
		GamePhase.ROUND_START:
			second_timer.stop()
			ui_manager.match_setup(max_timer, player_score, current_pot_score)
			ui_manager.disable_player_hand(true)
		GamePhase.PLAYER_TURN:
			ui_manager.disable_player_hand(false)
			
			if second_timer.is_stopped() and time_remaining > 0 and !testing:
				second_timer.start()
			
			var playable: Array[CardData] = turn_start_playable_check(player_hand)

			if playable.is_empty():
				if testing: print("PLAYER FORCED PASS")
				pass_play_resolution(current_phase)
				_set_phase(GamePhase.AI_TURN)
				return

			ui_manager.update_player_hand_playable(playable)
		GamePhase.AI_TURN:
			ui_manager.disable_player_hand(true)

			var playable: Array[CardData] = turn_start_playable_check(ai_hand)
			if testing: print("AI TURN CHECK | top=%d | dir=%s | pot_size=%d" % [get_top_pot_card_value(), current_ladder_direction, pot_cards.size()])

			if playable.is_empty():
				if testing: print("AI FORCED PASS")
				pass_play_resolution(current_phase)
				_set_phase(GamePhase.PLAYER_TURN)
				return
			
			var chosen_card: CardData = RulesHelper.ai_pick_card_to_play(playable, pot_cards, pot_cap)
			ui_manager.card_play_tween_anim(chosen_card, ui_manager.CardLocation.OPPONENT)

		GamePhase.ROUND_END:
			second_timer.stop()
			ui_manager.disable_player_hand(true)
			if testing: print("TIMES UP")
			_reset_pot("Round End")

func _on_round_timer_timeout() -> void:
	
	if current_phase == GamePhase.ROUND_START or current_phase == GamePhase.ROUND_END:
		return

	time_remaining -= 1
	ui_manager.update_timer_label(time_remaining)

	if time_remaining <= 0: 
		_set_phase(GamePhase.ROUND_END)
		return
	
	second_timer.start()

#endregion

#region Turn & Pot Resolution

func resolve_play(data: CardData, hand: Array[CardData], location: UIManager.CardLocation):
	
	_move_card_between_arrays(data, hand, pot_cards)
	
	_draw_card(hand, location)
	
	current_pot_score = RulesHelper.score_pot(pot_cards)

	ui_manager.update_pot_total(current_pot_score)
	ui_manager.update_pot_texture(data.get_face_texture())

	if current_phase == GamePhase.PLAYER_TURN:
		if RulesHelper.pot_cap_check(current_pot_score, pot_cap):
			player_score += current_pot_score
			ui_manager.update_score_label(player_score)
			_reset_pot("POT CAP")
		if testing: 
			print("PLAYER HAND:")
			for card_data in hand:
				print(card_data.name)
		_set_phase(GamePhase.AI_TURN)
	
	elif current_phase == GamePhase.AI_TURN:
		if RulesHelper.pot_cap_check(current_pot_score, pot_cap):
			opponent_score += current_pot_score
			_reset_pot("POT CAP")
		if testing:
			print("AI HAND")
			for card_data in hand:
				print(card_data.name)
		
		_set_phase(GamePhase.PLAYER_TURN)

func pass_play_resolution(phase: GamePhase) -> void:
	if phase == GamePhase.PLAYER_TURN:
		opponent_score += current_pot_score
		_reset_pot("PLAYER FORCED PASS")
	elif phase == GamePhase.AI_TURN:
		player_score += current_pot_score
		ui_manager.update_score_label(player_score)
		_reset_pot("AI FORCED PASS")

func _reset_pot(cause: String) -> void:
	if testing: print("--- POT RESET | REASON: %s ---" % cause)
	pot_cards.clear()
	current_pot_score = 0
	ui_manager.pot_reset_ui_update(current_pot_score)

func _move_card_between_arrays(data: CardData, current_array: Array[CardData], destination_array: Array[CardData]):
	var current_index = current_array.find(data)

	var current_card = current_array.pop_at(current_index)

	destination_array.append(current_card)


#endregion

#region Helpers & Signal Callbacks

func get_top_pot_card_value() -> int:
	
	if pot_cards.size() == 0:
		return 0
	
	return pot_cards.back().get_card_value()

func turn_start_playable_check(hand: Array[CardData]) -> Array[CardData]:
	return RulesHelper.get_playable_cards(hand, get_top_pot_card_value(), current_ladder_direction)

func _on_card_clicked(data: CardData) -> void:

	if current_phase != GamePhase.PLAYER_TURN:
		return

	if RulesHelper.legal_play(get_top_pot_card_value(), data.get_card_value(), current_ladder_direction):
		if testing: print("PLAYER PLAYED: %s" % data.name)
		ui_manager.disable_player_hand(true)
		ui_manager.card_play_tween_anim(data, ui_manager.CardLocation.PLAYER)
		
func _on_start_round_button_pressed() -> void:
	_set_phase(GamePhase.PLAYER_TURN)

func _on_card_play_tween_anim_finished(data: CardData, location: UIManager.CardLocation) -> void:

	if current_phase == GamePhase.ROUND_END:
		return

	var hand: Array[CardData] = player_hand if location == ui_manager.CardLocation.PLAYER else ai_hand

	resolve_play(data, hand, location)

#endregion