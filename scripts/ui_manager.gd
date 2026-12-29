class_name UIManager extends Node

signal start_round_button_pressed()
signal card_clicked(data: CardData)

var card_scene = preload("uid://cn01iaqipdsxj")
var pot_default_texture = preload("uid://dh4gy2wle48wc")

enum CardLocation {PLAYER, OPPONENT, POT}

var player_hand_container: Container
var opponent_hand_container: Container
var pot_container: Container

var timer_label: Label
var score_label: Label
var pot_total_label: Label
var modifier_title_label: Label
var modifier_description_label: Label

var pot_texture: TextureRect

var round_modifier_panel: Panel

func _ready() -> void:
	set_all_ui_element_variables()

func set_all_ui_element_variables() -> void:
	player_hand_container = %PlayerHandContainer
	opponent_hand_container = %OpponentHandContainer
	pot_container = %PotContainer

	timer_label = %TimerLabel
	score_label = %ScoreLabel
	pot_total_label = %PotTotalLabel
	modifier_title_label = %ModifierTitleLabel
	modifier_description_label = %ModifierDescriptionLabel

	pot_texture = %PotTextureRect

	round_modifier_panel = %RoundModifierPanel

func _on_card_clicked(data: CardData) -> void:
	card_clicked.emit(data)

func match_setup(timer_amount: int, score_amount: int, pot_amount: int) -> void:
	update_timer_label(timer_amount)
	update_score_label(score_amount)
	update_pot_total(pot_amount)
	round_modifier_panel.visible = true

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

func pot_rest_ui_update(pot_total: int) -> void:
	update_pot_total(pot_total)
	update_pot_texture(pot_default_texture)

func _get_container(location: CardLocation) -> Node:
	match location:
		CardLocation.PLAYER: return player_hand_container
		CardLocation.OPPONENT: return opponent_hand_container
		CardLocation.POT: return pot_container
		_: return null

func update_player_hand_playable(playable_cards: Array[CardData]) -> void:
	for card in player_hand_container.get_children():
		if card is Card:
			card.isPlayable = card.data in playable_cards

func disable_player_hand(state: bool) -> void:
	for card in player_hand_container.get_children():
		card.isPlayable = !state

func _on_start_round_button_pressed() -> void:
	round_modifier_panel.visible = false
	start_round_button_pressed.emit()
