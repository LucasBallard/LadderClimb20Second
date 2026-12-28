class_name UIManager extends Node

signal card_clicked(data: CardData)

var card_scene = preload("uid://cn01iaqipdsxj")

enum CardLocation {PLAYER, OPPONENT, POT}

@onready var player_hand_container = %PlayerHandContainer
@onready var opponent_hand_container = %OpponentHandContainer
@onready var pot_container = %PotContainer
@onready var timer_label = %TimerLabel
@onready var score_label = %ScoreLabel
@onready var pot_total_label = %PotTotalLabel
@onready var pot_texture = %PotTextureRect

func match_setup(timer_amount: int, score_amount: int, pot_amount: int) -> void:
	update_timer_label(timer_amount)
	update_score_label(score_amount)
	update_pot_total(pot_amount)

func instance_card(data: CardData, location: CardLocation) -> void:
	var card_instance = card_scene.instantiate()

	card_instance.data = data
	
	match location:
		CardLocation.PLAYER:
			player_hand_container.add_child(card_instance)
			card_instance.card_button_clicked.connect(_on_card_clicked)
		CardLocation.OPPONENT:
			opponent_hand_container.add_child(card_instance)
		CardLocation.POT:
			pot_container.add_child(card_instance)

func remove_card(data: CardData, location: CardLocation) -> void:
	var target_container: Node = _get_container(location)

	for child in target_container.get_children():
		if child is Card and child.data == data:
			child.queue_free()
			return

func update_pot_total(amount:int) -> void:
	pot_total_label.text = str(amount)

func update_timer_label(time: int) -> void:
	timer_label.text = str(time)

func update_score_label(amount: int) -> void:
	score_label.text = str(amount)

func update_pot_texture(new_texture: Texture2D) -> void:
	pot_texture.texture = new_texture

func _on_card_clicked(data: CardData) -> void:
	card_clicked.emit(data)

func _get_container(location: CardLocation) -> Node:
	match location:
		CardLocation.PLAYER: return player_hand_container
		CardLocation.OPPONENT: return opponent_hand_container
		CardLocation.POT: return pot_container
		_: return null

func update_card_playable(card: Card, pot_card_value: int, ladder_direction: RulesHelper.LadderDirection) -> void:
	
	var card_value = card.data.get_card_value()

	card.isPlayable = RulesHelper.legal_play(pot_card_value, card_value, ladder_direction)

func update_player_hand_playable(pot_card_value: int, ladder_direction: RulesHelper.LadderDirection) -> void:
	for card in player_hand_container.get_children():
		update_card_playable(card, pot_card_value, ladder_direction)

func disable_player_hand(state: bool) -> void:
	for card in player_hand_container.get_children():
		card.isPlayable = state
