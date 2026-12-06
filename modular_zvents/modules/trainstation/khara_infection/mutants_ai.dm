/// targeted_mob_ability that also refuses to fire when the target is too close
/datum/bt_node/ai_behavior/targeted_mob_ability/ranged
	/// Minimum distance (inclusive) to the target
	var/minimum_distance = 0

/datum/bt_node/ai_behavior/targeted_mob_ability/ranged/perform(seconds_per_tick, datum/ai_controller/controller)
	// Don't interrupt a cast that already started
	if(minimum_distance && !handle_async())
		var/atom/target = controller.blackboard[target_key]
		if(!QDELETED(target) && get_dist(controller.pawn, target) < minimum_distance)
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	return ..()

/// Melee khara mutants: tries every ability it might have, then claws. Missing abilities just fail through.
/datum/bt_node/subtree/khara_melee_combat
	behavior_tree_json = "modular_zvents/modules/trainstation/khara_infection/khara_melee_combat.bt.json"

/datum/ai_controller/basic_controller/corrupted_arachnid
	behavior_tree_json = "modular_zvents/modules/trainstation/khara_infection/corrupted_arachnid.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_BASIC_MOB_FLEE_DISTANCE = 5,
	)
	ai_movement = /datum/ai_movement/jps

/// Same tree as the arachnid, the combat subtree covers both ability sets
/datum/ai_controller/basic_controller/khara_reaper
	behavior_tree_json = "modular_zvents/modules/trainstation/khara_infection/khara_reaper.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_BASIC_MOB_FLEE_DISTANCE = 5,
	)
	ai_movement = /datum/ai_movement/jps

/// Stationary-ish spreader, only uses abilities
/datum/ai_controller/basic_controller/boss_spreader
	behavior_tree_json = "modular_zvents/modules/trainstation/khara_infection/boss_spreader.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_BASIC_MOB_FLEE_DISTANCE = 5,
	)
	ai_movement = /datum/ai_movement/basic_avoidance
