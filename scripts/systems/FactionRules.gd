extends RefCounted
class_name FactionRules
## Luật quan hệ giữa các phe. Muốn thêm phe/quan hệ mới chỉ sửa ở đây.

static func get_relation(a: Enums.Faction, b: Enums.Faction) -> Enums.Relation:
	if a == Enums.Faction.NEUTRAL or b == Enums.Faction.NEUTRAL:
		return Enums.Relation.NEUTRAL
	if a == b:
		return Enums.Relation.ALLY
	return Enums.Relation.HOSTILE

static func is_hostile(a: Enums.Faction, b: Enums.Faction) -> bool:
	return get_relation(a, b) == Enums.Relation.HOSTILE

static func is_ally(a: Enums.Faction, b: Enums.Faction) -> bool:
	return get_relation(a, b) == Enums.Relation.ALLY
