class_name Card extends Control

@onready var card_texture: TextureRect = %CardTexture

@export var data: CardData:
	set(value):
		data = value
		_update_visuals()

func _ready() -> void:
	_update_visuals()

func _update_visuals() -> void:
	if not is_node_ready() or data == null: return

	card_texture.texture = data.get_face_texture()
