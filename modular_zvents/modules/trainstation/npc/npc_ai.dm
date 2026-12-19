/// Players on the retaliate list never count as friends, even if they share a faction
/datum/targeting_strategy/basic/force_retaliate
	var/only_players = FALSE

/datum/targeting_strategy/basic/force_retaliate/faction_check(datum/ai_controller/controller, mob/living/living_mob, mob/living/the_target)
	if(only_players && !the_target.client)
		return ..()
	var/list/enemy_list = controller.blackboard[BB_BASIC_MOB_RETALIATE_LIST]
	if(islist(enemy_list) && (the_target in enemy_list))
		return FALSE
	return ..()

/datum/targeting_strategy/basic/force_retaliate/only_players
	only_players = TRUE

/datum/ai_controller/basic_controller/civilian
	behavior_tree_json = "modular_zvents/modules/trainstation/npc/npc_civilian.bt.json"
	blackboard = list(
		BB_ALWAYS_IGNORE_FACTION = TRUE,
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic/force_retaliate/only_players,
		BB_FLEE_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
	)
	ai_movement = /datum/ai_movement/basic_avoidance

/datum/ai_controller/basic_controller/npc_police
	behavior_tree_json = "modular_zvents/modules/trainstation/npc/npc_police.bt.json"
	blackboard = list(
		BB_TARGET_MINIMUM_STAT = SOFT_CRIT,
		BB_BASIC_MOB_FLEE_DISTANCE = 5,
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic/force_retaliate/only_players,
		BB_BASIC_MOB_CUFF_TYPE = /obj/item/restraints/handcuffs/cable/zipties/used,
		BB_NPC_PATROL_POINT = null,
	)
	ai_movement = /datum/ai_movement/jps

/datum/ai_controller/basic_controller/npc_police/ranged
	behavior_tree_json = "modular_zvents/modules/trainstation/npc/npc_police_ranged.bt.json"

/// Drops dead, downed, distant or cuffed attackers from the retaliate list
/datum/bt_node/ai_behavior/npc_clear_retaliate
	var/target_list_key = BB_BASIC_MOB_RETALIATE_LIST
	var/clear_distance = 30
	var/clear_cuffed = TRUE

/datum/bt_node/ai_behavior/npc_clear_retaliate/perform(seconds_per_tick, datum/ai_controller/controller)
	var/list/enemy_list = controller.blackboard[target_list_key]
	if(!length(enemy_list))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	var/clear_stat = controller.blackboard[BB_TARGET_MINIMUM_STAT] || DEAD
	for(var/mob/living/enemy in enemy_list.Copy())
		var/clear = QDELETED(enemy) || get_dist(controller.pawn, enemy) >= clear_distance || enemy.stat >= clear_stat
		if(!clear && clear_cuffed && iscarbon(enemy))
			var/mob/living/carbon/carbon_enemy = enemy
			clear = !isnull(carbon_enemy.handcuffed)
		if(clear)
			controller.remove_thing_from_blackboard_key(target_list_key, enemy)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Forgets a target that has been out of reach for a while, or died
/datum/bt_node/ai_behavior/npc_forget_target
	var/target_key = BB_CURRENT_TARGET
	var/forget_time = 15 SECONDS
	var/forget_distance = 5

/datum/bt_node/ai_behavior/npc_forget_target/perform(seconds_per_tick, datum/ai_controller/controller)
	var/atom/current_target = controller.blackboard[target_key]
	if(QDELETED(current_target))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	if(current_target != controller.blackboard[BB_MEMORY_LAST_TARGET])
		controller.set_blackboard_key(BB_MEMORY_LAST_TARGET, current_target)
		controller.set_blackboard_key(BB_MEMORY_LAST_TARGET_TIME, world.time)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	var/timed_out = world.time - controller.blackboard[BB_MEMORY_LAST_TARGET_TIME] >= forget_time
	var/out_of_reach = get_dist(controller.pawn, current_target) > forget_distance || !isturf(current_target.loc)
	var/mob/living/living_target = current_target
	if((timed_out && out_of_reach) || (isliving(living_target) && living_target.stat == DEAD))
		controller.clear_blackboard_key(target_key)
		controller.clear_blackboard_key(BB_MEMORY_LAST_TARGET)
		controller.clear_blackboard_key(BB_MEMORY_LAST_TARGET_TIME)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/// Shouts for help and puts the attacker on nearby allies' retaliate lists
/datum/bt_node/ai_behavior/npc_call_for_help
	// Throttled by hand, a leaf waiting on time_between_perform claims the active slot and breaks ABORT_SELF elsewhere
	var/cooldown_time = 8 SECONDS
	VAR_PRIVATE/next_check = 0
	var/target_key = BB_CURRENT_TARGET
	var/list/call_for_faction = list(FACTION_POLICE)
	var/list/trusted_factions = list(FACTION_POLICE)
	var/list/exclude_faction = list(FACTION_NEUTRAL, FACTION_HOSTILE)
	var/search_range = 9
	var/list/speak_help = list("Help!", "I was attacked!")

/datum/bt_node/ai_behavior/npc_call_for_help/perform(seconds_per_tick, datum/ai_controller/controller)
	if(world.time < next_check)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	next_check = world.time + cooldown_time
	var/mob/living/attacker = controller.blackboard[target_key]
	var/mob/living/pawn = controller.pawn
	if(!isliving(attacker) || QDELETED(attacker) || attacker == pawn || is_ally(attacker))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	if(length(speak_help) && prob(70))
		INVOKE_ASYNC(pawn, TYPE_PROC_REF(/atom/movable, say), pick(speak_help), forced = "AI Controller")

	for(var/mob/living/saver in view(search_range, pawn))
		if(saver == pawn || !saver.ai_controller || IS_UNCONSCIOUS(saver) || saver.health <= 0)
			continue
		if(!is_ally(saver))
			continue
		saver.ai_controller.set_blackboard_key_assoc_lazylist(BB_BASIC_MOB_RETALIATE_LIST, attacker, world.time)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/datum/bt_node/ai_behavior/npc_call_for_help/proc/is_ally(mob/living/target)
	if(length(trusted_factions) && faction_check(target.faction, trusted_factions))
		return TRUE
	return faction_check(target.faction, call_for_faction) && !faction_check(target.faction, exclude_faction)

/datum/bt_node/ai_behavior/npc_call_for_help/police
	speak_help = list("Officer needs backup!", "Suspect attacking officer!", "10-13!", "Shots fired!")

/// Says the pawn's speech_phrases or emotes, see /mob/living/basic/npc
/datum/bt_node/ai_behavior/npc_random_speech
	// Throttled by hand, a leaf waiting on time_between_perform claims the active slot and breaks ABORT_SELF elsewhere
	var/cooldown_time = 1 SECONDS
	VAR_PRIVATE/next_check = 0

/datum/bt_node/ai_behavior/npc_random_speech/perform(seconds_per_tick, datum/ai_controller/controller)
	if(world.time < next_check)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	next_check = world.time + cooldown_time
	var/mob/living/basic/npc/pawn = controller.pawn
	if(!istype(pawn) || !SPT_PROB(pawn.speech_chance, 1))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	var/list/emote_hear = pawn.speech_emote_hear
	var/list/emote_see = pawn.speech_emote_see
	var/list/speak = pawn.speech_phrases
	var/total = length(emote_hear) + length(emote_see) + length(speak)
	if(!total)
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	var/choice = rand(1, total)
	if(choice <= length(emote_hear) + length(emote_see))
		var/list/emotes = choice <= length(emote_hear) ? emote_hear : emote_see
		pawn.manual_emote(replace_text(pick(emotes), pawn))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

	// Only talk when a conscious player can hear it
	for(var/mob/living/carbon/human/listener in view(5, pawn))
		if(!IS_UNCONSCIOUS_OR_CRIT(listener) && listener.alpha != 0 && listener.client)
			INVOKE_ASYNC(pawn, TYPE_PROC_REF(/atom/movable, say), replace_text(pick(speak), pawn, listener), forced = "AI Controller")
			break
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

/datum/bt_node/ai_behavior/npc_random_speech/proc/replace_text(phrase, mob/living/pawn, mob/living/target)
	if(!istext(phrase))
		return ""
	phrase = replacetext(phrase, "%PTHEIR%", pawn.p_their())
	if(target)
		phrase = replacetext(phrase, "%MOBNAME%", target.name)
	return phrase

/// Zip-ties an adjacent stamcrit target. Fails straight away if it can't, so the melee leaf runs instead.
/datum/bt_node/ai_behavior/npc_cuff_target
	var/target_key = BB_CURRENT_TARGET
	var/cuff_time = 5 SECONDS
	var/clear_target = TRUE

/datum/bt_node/ai_behavior/npc_cuff_target/setup(datum/ai_controller/controller)
	. = ..()
	return . && can_cuff(controller, controller.blackboard[target_key])

/datum/bt_node/ai_behavior/npc_cuff_target/proc/can_cuff(datum/ai_controller/controller, mob/living/carbon/target)
	if(!iscarbon(target) || QDELETED(target) || target.handcuffed || !target.canBeHandcuffed())
		return FALSE
	if(target.get_stamina_loss() < target.max_stamina)
		return FALSE
	return controller.pawn.Adjacent(target)

/datum/bt_node/ai_behavior/npc_cuff_target/perform(seconds_per_tick, datum/ai_controller/controller)
	var/async_flags = handle_async()
	if(async_flags)
		return async_flags
	return start_async()

/datum/bt_node/ai_behavior/npc_cuff_target/perform_async(datum/ai_controller/controller)
	var/mob/living/pawn = controller.pawn
	var/mob/living/carbon/target = controller.blackboard[target_key]
	to_chat(target, span_userdanger("[pawn] is trying to put zipties on you!"))
	pawn.visible_message(span_danger("[pawn] is trying to put zipties on [target]!"))
	var/success = do_after(pawn, cuff_time, target)
	if(!async_still_valid())
		return
	if(!success || QDELETED(target) || target.handcuffed || !target.canBeHandcuffed())
		finish_async(AI_BEHAVIOR_FAILED)
		return
	var/cuff_type = controller.blackboard[BB_BASIC_MOB_CUFF_TYPE] || BB_BASIC_MOB_DEFAULT_CUFF_TYPE
	target.set_handcuffed(new cuff_type(target))
	target.update_handcuffed()
	if(clear_target)
		controller.clear_blackboard_key(target_key)
	finish_async(AI_BEHAVIOR_SUCCEEDED)
