/mob/living/proc/vore_can_drain()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		return vore_prefs?.read_preference(/datum/vore_pref/toggle/drain)

	return vore_can_negatively_affect()

/datum/digest_mode/drain
	name = DIGEST_MODE_DRAIN
	gurgle_noises = TRUE

/datum/digest_mode/drain/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent

	for(var/mob/living/L in vore_belly)
		// Respect drain preferences - separate from digestion
		if(!L.vore_can_drain())
			continue
		// Don't drain from dead prey
		if(L.stat == DEAD)
			continue

		// Only drain if prey has nutrition to give
		if(L.nutrition > ABSORB_NUTRITION_BARRIER)
			// Drain nutrition without dealing damage
			var/nutrition_drain = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick
			L.adjust_nutrition(-nutrition_drain)
			living_parent.adjust_nutrition(nutrition_drain)

			// Send messages periodically (every 10 seconds)
			if(!vore_belly.message_timers[REF(L)] || vore_belly.message_timers[REF(L)] <= world.time)
				to_chat(living_parent, span_notice(vore_belly.get_drain_messages_owner(L)))
				to_chat(L, span_notice(vore_belly.get_drain_messages_prey(L)))
				vore_belly.message_timers[REF(L)] = world.time + 10 SECONDS

/datum/digest_mode/heal
	name = DIGEST_MODE_HEAL
	gurgle_noises = TRUE // Heal mode plays soothing gurgle sounds (matches VOREStation/CHOMPStation)

/datum/digest_mode/heal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent

	for(var/mob/living/L in vore_belly)
		// Don't heal dead prey
		if(L.stat == DEAD)
			continue

		// Cache damage values to avoid multiple function calls
		var/brute = L.get_brute_loss()
		var/burn = L.get_fire_loss()
		var/has_damage = (brute > 0 || burn > 0)

		// Only heal if pred has nutrition to spare and prey has damage
		if(living_parent.nutrition > ABSORB_NUTRITION_BARRIER && has_damage)
			// Calculate healing amount (scales with pred's nutrition)
			var/heal_amount = 0.5 * seconds_per_tick
			var/actual_healing = 0

			// Heal brute damage
			if(brute > 0)
				L.adjust_brute_loss(-heal_amount)
				actual_healing += heal_amount

			// Heal burn damage
			if(burn > 0)
				L.adjust_fire_loss(-heal_amount)
				actual_healing += heal_amount

			// Cost nutrition from pred based on actual healing done
			living_parent.adjust_nutrition(-NUTRITION_PER_DAMAGE * actual_healing)

			// Send messages periodically (every 10 seconds)
			if(!vore_belly.message_timers[REF(L)] || vore_belly.message_timers[REF(L)] <= world.time)
				to_chat(living_parent, span_notice(vore_belly.get_heal_messages_owner(L)))
				to_chat(L, span_notice(vore_belly.get_heal_messages_prey(L)))
				vore_belly.message_timers[REF(L)] = world.time + 10 SECONDS

// SPLURT MODULAR EDIT START - Chomp/Vorestation port: Shrink/Grow/Size Steal/Egg modes
// Adapted from Vorestation's datum-based digest modes (bellymodes_datum_vr.dm)
// and Chomp's bellymodes, translated onto SPLURT's /datum/digest_mode architecture.

/mob/living/proc/vore_can_resize()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		return vore_prefs?.read_preference(/datum/vore_pref/toggle/resize)

	return vore_can_negatively_affect()

/mob/living/proc/vore_can_egg()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		return vore_prefs?.read_preference(/datum/vore_pref/toggle/egg)

	return vore_can_negatively_affect()

/datum/digest_mode/shrink
	name = DIGEST_MODE_SHRINK
	gurgle_noises = TRUE

/// Slowly shrinks prey down to the belly's target size (shrink_grow_size)
/datum/digest_mode/shrink/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	. = ..()
	var/mob/living/living_parent = vore_belly.owner.parent

	for(var/mob/living/L in vore_belly)
		// Absorbed prey can't be resized
		if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			continue
		// Respect the prey's resize preference
		if(!L.vore_can_resize())
			continue

		var/cur_size = get_size(L)
		if(cur_size <= vore_belly.shrink_grow_size)
			continue

		var/new_size = max(vore_belly.shrink_grow_size, cur_size - VORE_RESIZE_STEP)
		L.update_size(new_size, cur_size)
		if(new_size <= vore_belly.shrink_grow_size)
			// Feedback so the pred knows their prey stopped shrinking
			to_chat(living_parent, span_notice("You feel [L] shrink down to your liking inside your [LOWER_TEXT(vore_belly.name)]."))

/datum/digest_mode/grow
	name = DIGEST_MODE_GROW
	gurgle_noises = TRUE

/// Slowly grows prey up to the belly's target size (shrink_grow_size)
/datum/digest_mode/grow/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	. = ..()
	var/mob/living/living_parent = vore_belly.owner.parent

	for(var/mob/living/L in vore_belly)
		if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			continue
		if(!L.vore_can_resize())
			continue

		var/cur_size = get_size(L)
		if(cur_size >= vore_belly.shrink_grow_size)
			continue

		var/new_size = min(vore_belly.shrink_grow_size, cur_size + VORE_RESIZE_STEP)
		L.update_size(new_size, cur_size)
		if(new_size >= vore_belly.shrink_grow_size)
			to_chat(living_parent, span_notice("You feel [L] grow as big as you'd like inside your [LOWER_TEXT(vore_belly.name)]."))

/datum/digest_mode/sizesteal
	name = DIGEST_MODE_SIZE_STEAL
	gurgle_noises = TRUE

/// Steals size from prey and gives it to the predator: prey shrinks toward the
/// target size while the owner grows, until either one hits their limit.
/datum/digest_mode/sizesteal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	. = ..()
	var/mob/living/living_parent = vore_belly.owner.parent
	var/owner_size = get_size(living_parent)

	for(var/mob/living/L in vore_belly)
		if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			continue
		if(!L.vore_can_resize())
			continue

		var/cur_size = get_size(L)
		// Grow until either the pred is as large as they can get, or the prey is as small as wanted
		if(cur_size > vore_belly.shrink_grow_size && owner_size < RESIZE_MACRO)
			var/new_prey_size = max(vore_belly.shrink_grow_size, cur_size - VORE_RESIZE_STEP)
			L.update_size(new_prey_size, cur_size)

			owner_size = min(RESIZE_MACRO, owner_size + VORE_RESIZE_STEP)
			living_parent.update_size(owner_size, get_size(living_parent))

			if(new_prey_size <= vore_belly.shrink_grow_size)
				to_chat(living_parent, span_notice("You feel [L] get as small as you'd like inside your [LOWER_TEXT(vore_belly.name)]."))
			if(owner_size >= RESIZE_MACRO)
				to_chat(living_parent, span_notice("You feel yourself grow as much as you can."))

/datum/digest_mode/egg
	name = DIGEST_MODE_EGG
	gurgle_noises = TRUE

/// Gestates prey and lays them as an egg once the belly's egg_gestation elapses.
/// The actual work lives on the belly so it can share state with the egg item.
/datum/digest_mode/egg/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	. = ..()
	vore_belly.handle_egg_gestation(seconds_per_tick)
// SPLURT MODULAR EDIT END
