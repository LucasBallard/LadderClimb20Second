class_name Card extends Control

signal card_clicked(data: CardData)

@onready var card_texture: TextureRect = %CardTexture
@onready var card_highlight: Panel = %PlayableHighlight
@onready var select_button: Button = %SelectButton

@export var data: CardData:
	set(value):
		data = value
		_update_visuals()

var can_click: bool:
	set(value):
		can_click = value
		set_button_enabled_state(can_click)

func _ready() -> void:
	_update_visuals()
	can_click = false

func _update_visuals() -> void:
	if not is_node_ready() or data == null: return

	card_texture.texture = data.get_face_texture()

func toggle_is_playable_highlight(isPlayable: bool) -> void:
	# If the card is playable we want it to resolve as false for visibility
	card_highlight.visible = !isPlayable

func _on_select_button_pressed() -> void:
	card_clicked.emit(data)

func set_button_enabled_state(isEnabled: bool) -> void:
	select_button.disabled = isEnabled