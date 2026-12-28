class_name CardData extends Resource

enum CardColor {RED, BLACK}
enum CardSuit {SPADES,CLUBS,HEARTS,DIAMONDS}
enum CardRank {ACE = 1, TWO, THREE, FOUR, FIVE, SIX, SEVEN, EIGHT, NINE, TEN, JACK = 11, QUEEN = 12, KING = 13}

var color: CardColor
var suit: CardSuit
var rank: CardRank

var name: String

const BACK_TEXTURE: Texture2D = preload("res://assets/cards/backs/cardBack_red5.png")

func _init(_suit: CardSuit = CardSuit.SPADES, _rank: CardRank = CardRank.ACE) -> void:
	self.suit = _suit
	self.rank = _rank

	if self.suit == CardSuit.SPADES or self.suit == CardSuit.CLUBS:
		self.color = CardColor.BLACK
	else:
		self.color = CardColor.RED

	name = "%s of %s" % [_get_rank_string(), _get_suit_string()]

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

func get_card_value() -> int:
	return int(self.rank)

func get_card_color() -> CardColor:
	return self.color
