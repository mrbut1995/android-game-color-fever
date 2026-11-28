extends TestCase

func test_same_faction_is_ally() -> void:
	assert_eq(FactionRules.get_relation(Enums.Faction.PLAYER, Enums.Faction.PLAYER), Enums.Relation.ALLY)

func test_player_and_enemy_are_hostile_both_ways() -> void:
	assert_true(FactionRules.is_hostile(Enums.Faction.PLAYER, Enums.Faction.ENEMY))
	assert_true(FactionRules.is_hostile(Enums.Faction.ENEMY, Enums.Faction.PLAYER))

func test_neutral_is_never_hostile() -> void:
	assert_false(FactionRules.is_hostile(Enums.Faction.NEUTRAL, Enums.Faction.PLAYER))
	assert_false(FactionRules.is_hostile(Enums.Faction.ENEMY, Enums.Faction.NEUTRAL))
