class_name CardData extends Resource

enum CardColor {RED, BLACK}
enum CardSuit {SPADES,CLUBS,HEARTS,DIAMONDS}
enum CardRank {ACE = 1, TWO, THREE, FOUR, FIVE, SIX, SEVEN, EIGHT, NINE, TEN, JACK = 11, QUEEN = 12, KING = 13}

var color: CardColor
var suit: CardSuit
var rank: CardRank

const BACK_TEXTURE: Texture2D = preload("res://assets/cards/backs/cardBack_red5.png")

func _init(_suit: CardSuit = CardSuit.SPADES, _rank: CardRank = CardRank.ACE, _color: CardColor = CardColor.BLACK) -> void:
	self.suit = _suit
	self.rank = _rank
	self.color = _color

func get_face_texture() -> Texture2D:
	var suit_str: String = _get_suit_string()
	var rank_str: String = _get_rank_string()
	var path := "res://assets/cards/faces/card%s%s.png" % [suit_str, rank_str]
	return load(path)

func get_back_texture() -> Texture2D:
	return BACK_TEXTURE

func _get_suit_string() -> String:
	match self.suit:
		CardSuit.HEARTS: return "Hearts"
		CardSuit.CLUBS: return "Clubs"
		CardSuit.SPADES: return "Spades"
		CardSuit.DIAMONDS: return "Diamonds"
	return ""

func _get_rank_string() -> String:
	match self.rank:
		CardRank.ACE: return "A"
		CardRank.JACK: return "J"
		CardRank.QUEEN: return "Q"
		CardRank.KING: return "K"
		_: return str(self.rank)

func _get_card_value() -> int:
	match self.rank:
		CardRank.ACE: return 1
		CardRank.JACK: return 11
		CardRank.QUEEN: return 12
		CardRank.KING: return 13
		_: return int(self.rank)

func _get_card_color() -> CardColor:
	return self.color