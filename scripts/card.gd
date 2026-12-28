class_name Card extends Control

signal card_button_clicked(data: CardData)

@onready var card_texture: TextureRect = %CardTexture
@onready var card_highlight: TextureRect = %PlayableHighlight
@onready var select_button: Button = %SelectButton

@export var data: CardData:
	set(value):
		data = value
		_update_visuals()

@export var isPlayable: bool:
	set(value):
		isPlayable = value
		toggle_is_playable_highlight(isPlayable)
		set_button_disabled_state(isPlayable)

func _ready() -> void:
	_update_visuals()
	isPlayable = false

func _update_visuals() -> void:
	if not is_node_ready() or data == null: return

	card_texture.texture = data.get_face_texture()

func toggle_is_playable_highlight(playable: bool) -> void:
	# If the card is playable we want it to resolve as false for visibility
	card_highlight.visible = playable

func _on_select_button_pressed() -> void:
	card_button_clicked.emit(data)

func set_button_disabled_state(state: bool) -> void:
	select_button.disabled = !state
