/obj/vore_belly
	var/list/drain_messages_owner
	var/list/drain_messages_prey
	var/list/heal_messages_owner
	var/list/heal_messages_prey

/obj/vore_belly/proc/get_drain_messages_owner(mob/prey)
	if(LAZYLEN(drain_messages_owner))
		return format_message(pick(drain_messages_owner), prey)
	return format_message(pick(GLOB.drain_messages_owner), prey)

/obj/vore_belly/proc/get_drain_messages_prey(mob/prey)
	if(LAZYLEN(drain_messages_prey))
		return format_message(pick(drain_messages_prey), prey)
	return format_message(pick(GLOB.drain_messages_prey), prey)

/obj/vore_belly/proc/get_heal_messages_owner(mob/prey)
	if(LAZYLEN(heal_messages_owner))
		return format_message(pick(heal_messages_owner), prey)
	return format_message(pick(GLOB.heal_messages_owner), prey)

/obj/vore_belly/proc/get_heal_messages_prey(mob/prey)
	if(LAZYLEN(heal_messages_prey))
		return format_message(pick(heal_messages_prey), prey)
	return format_message(pick(GLOB.heal_messages_prey), prey)

/obj/vore_belly/proc/get_numb_messages_prey(mob/prey)
	return format_message(pick(GLOB.numb_messages_prey), prey)

/obj/vore_belly/proc/get_struggle_messages_outside(mob/prey)
	if(LAZYLEN(struggle_messages_outside))
		return format_message(pick(struggle_messages_outside), prey)
	return format_message(pick(GLOB.struggle_messages_outside), prey)

/// Returns the effective digest mode name for a specific prey (resolves Selective mode)
/obj/vore_belly/proc/return_effective_d_mode(mob/living/L)
	if(!digest_mode)
		return DIGEST_MODE_SAFE
	if(digest_mode.name == DIGEST_MODE_SELECTIVE && istype(L))
		var/datum/digest_mode/selective/S = digest_mode
		if(istype(S))
			return S.get_selective_mode(src, L)
	return digest_mode.name
