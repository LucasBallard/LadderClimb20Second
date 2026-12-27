class_name RulesHelper extends RefCounted

enum LadderDirection {ASCENDING, DESCENDING}

static func legal_play(pot_value: int, played_value: int, ladder_direction: LadderDirection) -> bool:

	if ladder_direction == LadderDirection.ASCENDING:
		return played_value >= pot_value
	
	return played_value <= pot_value
