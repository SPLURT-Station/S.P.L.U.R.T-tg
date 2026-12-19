
/proc/arctic_alert_pack(mob/living/source, atom/threat, range = 9)
	if(!isliving(threat) || threat == source || source.faction_check_atom(threat))
		return
	for(var/mob/living/basic/ally in get_hearers_in_view(range, source))
		if(ally == source)
			continue
		if(ally.stat == DEAD || !ally.ai_controller || !source.faction_check_atom(ally))
			continue
		ally.ai_controller.set_blackboard_key_assoc_lazylist(BB_ARCTIC_PACK_THREATS, threat, world.time)

/proc/arctic_count_allies(mob/living/pawn, range)
	. = 0
	for(var/mob/living/basic/ally in get_hearers_in_view(range, pawn))
		if(ally == pawn)
			continue
		if(ally.stat == STABLE && pawn.faction_check_atom(ally))
			.++

/// Threat based targeting
/datum/target_priority_strategy/arctic_pack

/datum/target_priority_strategy/arctic_pack/get_target_priority(datum/ai_controller/controller, atom/target)
	if(!isliving(target))
		return 0
	. = 10
	var/list/attackers = controller.blackboard[BB_BASIC_MOB_RETALIATE_LIST]
	if(attackers?[target] && attackers[target] + ARCTIC_THREAT_MEMORY > world.time)
		. += 20
	var/list/pack_threats = controller.blackboard[BB_ARCTIC_PACK_THREATS]
	if(pack_threats?[target] && pack_threats[target] + ARCTIC_THREAT_MEMORY > world.time)
		. += 8
	// Focus fire: join whatever the pack is already on
	for(var/mob/living/basic/ally in get_hearers_in_view(ARCTIC_FOCUS_RANGE, controller.pawn))
		if(ally == controller.pawn)
			continue
		if(ally.ai_controller?.blackboard[BB_CURRENT_TARGET] == target)
			. += 3
	// Among equals prefer whoever is closer
	. -= get_dist(controller.pawn, target) * 0.5

/datum/target_priority_strategy/arctic_pack/select_target(datum/ai_controller/controller, list/atom/targets)
	var/best_priority = -INFINITY
	for(var/atom/target as anything in targets)
		var/priority = get_target_priority(controller, target)
		if(priority > best_priority)
			best_priority = priority
			. = target

/datum/target_priority_strategy/arctic_pack/can_replace_target(datum/ai_controller/controller, atom/current_target, atom/candidate)
	return get_target_priority(controller, candidate) > get_target_priority(controller, current_target) + ARCTIC_SWAP_MARGIN

/// Counts conscious hostile players around pawn within range
/proc/arctic_count_enemies(mob/living/pawn, range)
	. = 0
	for(var/mob/living/carbon/human/enemy in get_hearers_in_view(range, pawn))
		if(enemy.stat < HARD_CRIT && (enemy.client || HAS_TRAIT(enemy, TRAIT_ARCTIC_TEST_ENEMY)) && !pawn.faction_check_atom(enemy))
			.++

/datum/bt_node/ai_behavior/arctic_pack_leash
	// No time_between_perform: a leaf waiting on it reports RUNNING and steals the active slot, which breaks ABORT_SELF on its siblings
	VAR_PRIVATE/next_check = 0
	var/target_key = BB_CURRENT_TARGET
	/// How many more enemies than mutants (us included) before we run
	var/margin = 1

/datum/bt_node/ai_behavior/arctic_pack_leash/perform(seconds_per_tick, datum/ai_controller/controller)
	if(world.time < next_check)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	next_check = world.time + 1 SECONDS
	var/mob/living/pawn = controller.pawn
	var/atom/target = controller.blackboard[target_key]
	var/turf/home = controller.blackboard[BB_ARCTIC_HOME]
	if(QDELETED(target) || !home)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	var/home_distance = get_dist(pawn, home)
	// Mutants here are our allies plus us
	var/outnumbered = arctic_count_enemies(pawn, ARCTIC_ODDS_RANGE) >= arctic_count_allies(pawn, ARCTIC_ODDS_RANGE) + 1 + margin
	if(outnumbered)
		// Cornered at the nest with nobody to run to, fight
		if(home_distance <= 3 && !arctic_count_allies(pawn, 15))
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	else
		// Never turn our back on someone in our face
		if(get_dist(pawn, target) <= 1)
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
		if(home_distance <= ARCTIC_LEASH_RANGE || (home_distance <= ARCTIC_MAX_CHASE && arctic_count_allies(pawn, ARCTIC_ALLY_RANGE)))
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	controller.set_blackboard_key_assoc_lazylist(BB_ARCTIC_IGNORED, target, world.time)
	// Fall back to the packmate with the most mutants around it, or home if we're alone
	var/atom/regroup_at = home
	var/best_group = 0
	for(var/mob/living/basic/ally in get_hearers_in_view(15, pawn))
		if(ally == pawn || ally.stat != STABLE || !pawn.faction_check_atom(ally))
			continue
		var/group_size = arctic_count_allies(ally, ARCTIC_ALLY_RANGE)
		if(group_size > best_group || (group_size == best_group && get_dist(pawn, ally) < get_dist(pawn, regroup_at)))
			best_group = group_size
			regroup_at = ally
	controller.set_blackboard_key(BB_ARCTIC_REGROUP, regroup_at)
	controller.set_blackboard_key(BB_ARCTIC_RALLY_TARGET, target)
	controller.clear_blackboard_key(target_key)
	if(outnumbered)
		pawn.manual_emote(pick("shrieks and scrambles back toward the dark!", "breaks off, howling for its kin!", "turns tail, screeching for the pack!"))
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/datum/bt_node/ai_behavior/arctic_cover_approach
	time_between_perform = 0.4 SECONDS
	var/target_key = BB_CURRENT_TARGET
	/// How far we look for cover
	var/search_range = 2

/datum/bt_node/ai_behavior/arctic_cover_approach/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/pawn = controller.pawn
	var/atom/target = controller.blackboard[target_key]
	// Window over: fail so the movement selector falls through to the push
	if(QDELETED(target) || world.time >= controller.blackboard[BB_ARCTIC_COVER_UNTIL])
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

	if(!can_see(target, pawn, 9))
		controller.ai_movement.stop_moving_towards(controller)
		return AI_BEHAVIOR_DELAY

	var/current_distance = get_dist(pawn, target)
	var/atom/destination = target
	var/best_score = INFINITY
	for(var/turf/open/candidate in range(search_range, pawn))
		if(candidate == pawn.loc || candidate.is_blocked_turf(exclude_mobs = TRUE))
			continue
		// Willing to give up a tile to get out of sight, never more
		var/candidate_distance = get_dist(candidate, target)
		if(candidate_distance > current_distance + 1 || can_see(target, candidate, 9))
			continue
		var/score = get_dist(pawn, candidate) + candidate_distance
		if(score < best_score)
			best_score = score
			destination = candidate
	controller.ai_movement.start_moving_towards(controller, destination, destination == target ? 1 : 0)
	return AI_BEHAVIOR_DELAY

/datum/bt_node/ai_behavior/arctic_cover_approach/finish_action(datum/ai_controller/controller, succeeded)
	controller.ai_movement.stop_moving_towards(controller)
	return ..()

/// Back with the pack: forget the regroup point and lead everyone back at whoever we ran from
/datum/bt_node/ai_behavior/arctic_finish_regroup

/datum/bt_node/ai_behavior/arctic_finish_regroup/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/pawn = controller.pawn
	var/mob/living/rally_target = controller.blackboard[BB_ARCTIC_RALLY_TARGET]
	controller.clear_blackboard_key(BB_ARCTIC_REGROUP)
	controller.clear_blackboard_key(BB_ARCTIC_IGNORED)
	controller.clear_blackboard_key(BB_ARCTIC_RALLY_TARGET)
	if(!isliving(rally_target) || rally_target.stat == DEAD || !arctic_count_allies(pawn, 7))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	for(var/mob/living/basic/ally in get_hearers_in_view(7, pawn))
		if(ally == pawn)
			continue
		if(ally.stat != STABLE || !ally.ai_controller || !pawn.faction_check_atom(ally))
			continue
		// Point them straight at it, they may be well out of sight of the target
		ally.ai_controller.set_blackboard_key_assoc_lazylist(BB_BASIC_MOB_RETALIATE_LIST, rally_target, world.time)
		ally.ai_controller.clear_blackboard_key(BB_ARCTIC_IGNORED)
		ally.ai_controller.set_blackboard_key(BB_CURRENT_TARGET, rally_target)
	controller.set_blackboard_key_assoc_lazylist(BB_BASIC_MOB_RETALIATE_LIST, rally_target, world.time)
	controller.set_blackboard_key(BB_CURRENT_TARGET, rally_target)
	pawn.manual_emote("rallies the pack with a guttural howl!")
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Got shot: we and the packmates beside us duck for cover, then commit to a push
/proc/arctic_start_cover(mob/living/basic/shot)
	var/datum/ai_controller/controller = shot.ai_controller
	if(!controller || world.time < controller.blackboard[BB_ARCTIC_PUSH_UNTIL])
		return
	for(var/mob/living/basic/mutant in get_hearers_in_view(2, shot))
		if(mutant.stat != STABLE || !mutant.ai_controller || !shot.faction_check_atom(mutant))
			continue
		if(world.time < mutant.ai_controller.blackboard[BB_ARCTIC_PUSH_UNTIL])
			continue
		mutant.ai_controller.set_blackboard_key(BB_ARCTIC_COVER_UNTIL, world.time + ARCTIC_COVER_TIME)
		mutant.ai_controller.set_blackboard_key(BB_ARCTIC_PUSH_UNTIL, world.time + ARCTIC_COVER_TIME + ARCTIC_PUSH_TIME)

/datum/bt_node/decorator/arctic_under_fire
	polling_rate = 0.5 SECONDS
	var/key = BB_CURRENT_TARGET
	var/min_distance = 3

/datum/bt_node/decorator/arctic_under_fire/check_condition(datum/ai_controller/controller)
	var/atom/target = controller.blackboard[key]
	if(QDELETED(target) || get_dist(controller.pawn, target) < min_distance)
		return FALSE
	return world.time < controller.blackboard[BB_ARCTIC_COVER_UNTIL]

/datum/bt_node/decorator/arctic_fears_fire
	polling_rate = 1 SECONDS
	var/key = BB_CURRENT_TARGET
	var/min_count = 3
	var/range = 6
	var/duration = 15 SECONDS

/datum/bt_node/decorator/arctic_fears_fire/check_condition(datum/ai_controller/controller)
	var/mob/living/carbon/target = controller.blackboard[key]
	var/list/fear_starts = controller.blackboard[BB_ARCTIC_FEAR_START]
	var/first_flinch = iscarbon(target) && isnull(fear_starts?[target])
	var/obj/item/fire = arctic_fire_fear(controller, target, min_count, range, duration, can_start = TRUE)
	if(!fire)
		return FALSE
	if(first_flinch || prob(15))
		var/static/list/emote_list = list(
			"recoils from %TARGET%'s %FIRE%, hissing!",
			"shields its eyes from the %FIRE%, snarling.",
			"circles just out of reach of the %FIRE%.",
			"flinches back from the heat of the %FIRE%!",
			"bares its teeth at the %FIRE%, but won't come closer.",
		)
		var/emote = replacetext(pick(emote_list), "%TARGET%", target.name)
		controller.pawn.manual_emote(replacetext(emote, "%FIRE%", fire.name))
	return TRUE

/**
 * The fire the target scares us with, or null if we aren't (or are no longer) scared.
 * Fear lasts duration from the first flinch and ends early if they hit us or the pack is big enough.
 */
/proc/arctic_fire_fear(datum/ai_controller/controller, mob/living/carbon/target, min_count, range, duration, can_start = FALSE)
	if(!iscarbon(target))
		return null
	var/obj/item/fire
	var/list/item_types = controller.blackboard[BB_ARCTIC_FEARED_ITEMS]
	for(var/obj/item/held_item in target.held_items)
		if(held_item.light_on && is_type_in_list(held_item, item_types))
			fire = held_item
			break
	if(!fire || arctic_count_allies(controller.pawn, range) >= min_count)
		return null
	var/list/fear_starts = controller.blackboard[BB_ARCTIC_FEAR_START]
	var/fear_start = fear_starts?[target]
	if(isnull(fear_start))
		if(!can_start)
			return null
		controller.set_blackboard_key_assoc_lazylist(BB_ARCTIC_FEAR_START, target, world.time)
		return fire
	var/list/attackers = controller.blackboard[BB_BASIC_MOB_RETALIATE_LIST]
	if(attackers?[target] > fear_start || world.time >= fear_start + duration)
		return null
	return fire

/// Keep the stalk distance while a reason holds, fail the moment it doesn't so the next movement option runs
/datum/bt_node/ai_behavior/maintain_distance/arctic_stalk
	min_dist_key = BB_ARCTIC_STALK_MIN
	max_dist_key = BB_ARCTIC_STALK_MAX
	/// ARCTIC_STALK_FIRE: scared of the target's fire. ARCTIC_STALK_FRONT: waiting for a packmate to reach melee
	var/mode = ARCTIC_STALK_FRONT
	var/min_count = 3
	var/range = 6
	var/duration = 15 SECONDS

/datum/bt_node/ai_behavior/maintain_distance/arctic_stalk/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/target = controller.blackboard[target_key]
	if(QDELETED(target))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	if(mode == ARCTIC_STALK_FIRE)
		if(!arctic_fire_fear(controller, target, min_count, range, duration))
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
		return ..()
	var/mob/living/pawn = controller.pawn
	for(var/mob/living/basic/ally in get_hearers_in_view(1, target))
		if(ally != pawn && ally.stat == STABLE && pawn.faction_check_atom(ally))
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	return ..()

/datum/ai_controller/basic_controller/arctic_mutant
	behavior_tree_json = "modular_zvents/modules/hypothermia/map_content/ai/arctic_flanker.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
		BB_ARCTIC_FEARED_ITEMS = list(/obj/item/flashlight/flare),
		BB_ARCTIC_STALK_MIN = 4,
		BB_ARCTIC_STALK_MAX = 6,
		BB_REINFORCEMENTS_EMOTE = "lets out a piercing shriek!",
	)
	ai_movement = /datum/ai_movement/jps

/datum/ai_controller/basic_controller/arctic_mutant/scout
	behavior_tree_json = "modular_zvents/modules/hypothermia/map_content/ai/arctic_scout.bt.json"

/datum/ai_controller/basic_controller/arctic_mutant/tank
	behavior_tree_json = "modular_zvents/modules/hypothermia/map_content/ai/arctic_tank.bt.json"

/datum/ai_controller/basic_controller/arctic_mutant/spear
	behavior_tree_json = "modular_zvents/modules/hypothermia/map_content/ai/arctic_spear.bt.json"

/datum/ai_controller/basic_controller/corrupted_mutant_boss
	behavior_tree_json = "modular_zvents/modules/hypothermia/map_content/ai/corrupted_mutant_boss.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
	)
	ai_movement = /datum/ai_movement/basic_avoidance
