class_name UIManager extends Node

#region Signals
signal start_round_button_pressed()
signal card_clicked(data: CardData)
signal card_play_tween_anim_finished(data: CardData, location: CardLocation)
#endregion

#region Preloads
var card_scene = preload("uid://cn01iaqipdsxj")
var pot_default_texture = preload("uid://dh4gy2wle48wc")
#endregion

#region Containers
@onready var player_hand_container: Container = %PlayerHandContainer
@onready var opponent_hand_container: Container = %OpponentHandContainer
@onready var pot_container: Container = %PotContainer
#endregion

#region Labels
@onready var timer_label: Label = %TimerLabel
@onready var score_label: Label = %ScoreLabel
@onready var pot_total_label: Label = %PotTotalLabel
@onready var modifier_title_label: Label = %ModifierTitleLabel
@onready var modifier_description_label: Label = %ModifierDescriptionLabel
#endregion

enum CardLocation {PLAYER, OPPONENT, POT}

@onready var pot_texture: TextureRect = %PotTextureRect

@onready var round_modifier_panel: Panel = %RoundModifierPanel

@export var tween_duration: float = 0.5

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

func pot_reset_ui_update(pot_total: int) -> void:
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
		if card is Card:
			card.isPlayable = !state

func _on_start_round_button_pressed() -> void:
	round_modifier_panel.visible = false
	start_round_button_pressed.emit()

func get_card_visual(card_data: CardData, location: CardLocation) -> Card:
	var target_container: Node = _get_container(location)

	for child in target_container.get_children():
		if child is Card and child.data == card_data:
			return child
		
	return null

func card_play_tween_anim(card_data: CardData, location: CardLocation) -> void:
	var card_visual: Card = get_card_visual(card_data, location)

	if card_visual == null:
		card_play_tween_anim_finished.emit(card_data, location)

	card_visual.reparent(self)

	var target_position: Vector2 = pot_texture.global_position
	var tween := create_tween()
	tween.tween_property(card_visual, "global_position", target_position, tween_duration)
	tween.finished.connect(func() -> void:
		card_visual.queue_free()
		card_play_tween_anim_finished.emit(card_data, location)
	)
