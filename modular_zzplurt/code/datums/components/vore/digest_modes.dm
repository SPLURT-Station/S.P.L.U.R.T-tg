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

/// Rogue Star / VOREStation extra digestion modes

/datum/digest_mode/selective
	name = DIGEST_MODE_SELECTIVE
	gurgle_noises = TRUE

/datum/digest_mode/selective/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	var/nutri_mult = vore_belly.nutrition_percent / 100

	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_digest())
			continue
		if(L.stat == DEAD)
			if(L.vore_can_qdel())
				vore_belly.digestion_death(L)
			continue
		if(vore_belly.brute_damage > 0)
			L.adjust_brute_loss(vore_belly.brute_damage * seconds_per_tick)
			living_parent.adjust_nutrition(NUTRITION_PER_DAMAGE * vore_belly.brute_damage * seconds_per_tick * nutri_mult)
		if(vore_belly.burn_damage > 0)
			L.adjust_fire_loss(vore_belly.burn_damage * seconds_per_tick)
			living_parent.adjust_nutrition(NUTRITION_PER_DAMAGE * vore_belly.burn_damage * seconds_per_tick * nutri_mult)
		if(vore_belly.oxy_damage > 0)
			L.adjust_oxy_loss(vore_belly.oxy_damage * seconds_per_tick)
			living_parent.adjust_nutrition(NUTRITION_PER_DAMAGE * vore_belly.oxy_damage * seconds_per_tick * 0.5 * nutri_mult)
		if(vore_belly.tox_damage > 0)
			L.adjust_tox_loss(vore_belly.tox_damage * seconds_per_tick)
			living_parent.adjust_nutrition(NUTRITION_PER_DAMAGE * vore_belly.tox_damage * seconds_per_tick * nutri_mult)

/datum/digest_mode/numb
	name = DIGEST_MODE_NUMB
	gurgle_noises = TRUE

/datum/digest_mode/numb/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD)
			continue
		L.adjust_stamina_loss(2 * seconds_per_tick)

/datum/digest_mode/steal
	name = DIGEST_MODE_STEAL
	gurgle_noises = TRUE

/datum/digest_mode/steal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_drain() || L.stat == DEAD)
			continue
		if(L.nutrition > ABSORB_NUTRITION_BARRIER)
			var/nutrition_drain = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick * (vore_belly.nutrition_percent / 100)
			L.adjust_nutrition(-nutrition_drain)
			living_parent.adjust_nutrition(nutrition_drain)

/datum/digest_mode/size_steal
	name = DIGEST_MODE_SIZE_STEAL
	gurgle_noises = TRUE

/datum/digest_mode/size_steal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_drain() || L.stat == DEAD)
			continue
		if(L.nutrition > ABSORB_NUTRITION_BARRIER)
			var/nutrition_drain = NUTRITION_PER_DAMAGE * 1.5 * seconds_per_tick * (vore_belly.nutrition_percent / 100)
			L.adjust_nutrition(-nutrition_drain)
			living_parent.adjust_nutrition(nutrition_drain)

/datum/digest_mode/egg
	name = DIGEST_MODE_EGG
	gurgle_noises = TRUE

/datum/digest_mode/egg/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD)
			continue
		if(!vore_belly.message_timers[REF(L)] || vore_belly.message_timers[REF(L)] <= world.time)
			to_chat(L, span_notice("A warm, smooth layer forms around you inside [vore_belly.owner.parent]'s [vore_belly.name]."))
			vore_belly.message_timers[REF(L)] = world.time + 20 SECONDS
