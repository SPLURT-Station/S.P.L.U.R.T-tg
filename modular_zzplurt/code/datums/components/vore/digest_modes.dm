/mob/living/proc/vore_can_drain()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		return vore_prefs?.read_preference(/datum/vore_pref/toggle/drain)
	return vore_can_negatively_affect()

/mob/living/proc/vore_can_resize()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		return vore_prefs?.read_preference(/datum/vore_pref/toggle/allow_resize_vore)
	return TRUE

/mob/living/proc/vore_can_egg()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		return vore_prefs?.read_preference(/datum/vore_pref/toggle/allow_egg_vore)
	return TRUE

/mob/living/proc/get_selective_preference()
	if(client)
		var/datum/vore_preferences/vore_prefs = client.get_vore_prefs()
		var/pref = vore_prefs?.read_preference(/datum/vore_pref/selective_mode)
		if(pref)
			return pref
	return "Default"

/// Healthbar threshold helper (Rogue Star chat_healthbar.dm)
/datum/digest_mode/proc/consider_healthbar(mob/living/L, old_value, mob/living/receiver)
	return

/datum/digest_mode/proc/check_healthbar_threshold(mob/living/L, old_percent, new_percent, mob/living/receiver)
	if(!istype(L) || !istype(receiver))
		return
	var/announce = FALSE
	if((new_percent <= 75 && old_percent > 75) || (new_percent >= 75 && old_percent < 75))
		announce = TRUE
	else if((new_percent <= 50 && old_percent > 50) || (new_percent >= 50 && old_percent < 50))
		announce = TRUE
	else if((new_percent <= 25 && old_percent > 25) || (new_percent >= 25 && old_percent < 25))
		announce = TRUE
	else if((new_percent <= 5 && old_percent > 5) || (new_percent >= 5 && old_percent < 5))
		announce = TRUE
	if(announce)
		L.chat_healthbar(receiver)
		L.chat_healthbar(L)

/// Base Digest override: adds Rogue Star oxy/tox damage, nutrition_percent, reagent generation, and healthbars
/datum/digest_mode/digest/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	var/nutri_mult = vore_belly.nutrition_percent / 100
	var/make_reagents = (vore_belly.reagentbellymode && (vore_belly.reagent_mode_flags & REAGENT_MODE_DIGEST) && vore_belly.reagents && vore_belly.reagents.total_volume < vore_belly.custom_max_volume)

	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()

	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_digest() || HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			continue
		if(L.stat == DEAD)
			if(L.vore_can_qdel())
				if(make_reagents)
					vore_belly.GenerateBellyReagents_digested()
				vore_belly.digestion_death(L)
			continue

		var/old_health = L.health
		var/total_damage = 0
		var/overall = max(vore_belly.belly_overall_mult, 0)

		if(vore_belly.brute_damage > 0)
			var/dmg = vore_belly.brute_damage * seconds_per_tick * overall
			L.adjust_brute_loss(dmg)
			total_damage += dmg
		if(vore_belly.burn_damage > 0)
			var/dmg = vore_belly.burn_damage * seconds_per_tick * overall
			L.adjust_fire_loss(dmg)
			total_damage += dmg
		if(vore_belly.oxy_damage > 0)
			var/dmg = vore_belly.oxy_damage * seconds_per_tick * overall
			L.adjust_oxy_loss(dmg)
			total_damage += dmg * 0.5
		if(vore_belly.tox_damage > 0)
			var/dmg = vore_belly.tox_damage * seconds_per_tick * overall
			L.adjust_tox_loss(dmg)
			total_damage += dmg

		var/nutri_gain = NUTRITION_PER_DAMAGE * total_damage * nutri_mult
		if(make_reagents && total_damage > 0)
			living_parent.adjust_nutrition(nutri_gain * 0.6)
			vore_belly.digest_nutri_gain += nutri_gain * 0.4
			vore_belly.GenerateBellyReagents_digesting()
		else if(total_damage > 0)
			living_parent.adjust_nutrition(nutri_gain)

		if(old_health != L.health)
			consider_healthbar(L, old_health, living_parent)

/datum/digest_mode/digest/consider_healthbar(mob/living/L, old_health, mob/living/receiver)
	if(old_health <= L.health || !L.maxHealth)
		return
	var/old_percent = ishuman(L) ? ((old_health + 100) / (L.maxHealth + 100)) * 100 : (old_health / L.maxHealth) * 100
	var/new_percent = ishuman(L) ? ((L.health + 100) / (L.maxHealth + 100)) * 100 : (L.health / L.maxHealth) * 100
	check_healthbar_threshold(L, old_percent, new_percent, receiver)

/// Absorb override: adds reagent generation and nutrition healthbars
/datum/digest_mode/absorb/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	var/make_reagents = (vore_belly.reagentbellymode && (vore_belly.reagent_mode_flags & REAGENT_MODE_ABSORB) && vore_belly.reagents && vore_belly.reagents.total_volume < vore_belly.custom_max_volume)

	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()

	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_absorb() || HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			continue
		if(L.nutrition < ABSORB_NUTRITION_BARRIER)
			if(make_reagents)
				vore_belly.GenerateBellyReagents_absorbed()
			vore_belly.absorb(L)
			continue
		var/old_nutri = L.nutrition
		var/nutrition_transfer = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick * (vore_belly.nutrition_percent / 100)
		L.adjust_nutrition(-nutrition_transfer)
		living_parent.adjust_nutrition(nutrition_transfer)
		if(make_reagents)
			vore_belly.GenerateBellyReagents_absorbing(seconds_per_tick)
		consider_healthbar(L, old_nutri, living_parent)

/datum/digest_mode/absorb/consider_healthbar(mob/living/L, old_nutrition, mob/living/receiver)
	if(old_nutrition <= L.nutrition)
		return
	var/old_percent = ((old_nutrition - ABSORB_NUTRITION_BARRIER) / 500) * 100
	var/new_percent = ((L.nutrition - ABSORB_NUTRITION_BARRIER) / 500) * 100
	check_healthbar_threshold(L, old_percent, new_percent, receiver)

/// Drain mode
/datum/digest_mode/drain
	name = DIGEST_MODE_DRAIN
	gurgle_noises = TRUE

/datum/digest_mode/drain/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	var/make_reagents = (vore_belly.reagentbellymode && (vore_belly.reagent_mode_flags & REAGENT_MODE_DRAIN) && vore_belly.reagents && vore_belly.reagents.total_volume < vore_belly.custom_max_volume)

	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()

	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_drain() || L.stat == DEAD)
			continue
		if(L.nutrition > ABSORB_NUTRITION_BARRIER)
			var/old_nutri = L.nutrition
			var/nutrition_drain = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick * (vore_belly.nutrition_percent / 100)
			L.adjust_nutrition(-nutrition_drain)
			living_parent.adjust_nutrition(nutrition_drain)
			if(make_reagents)
				vore_belly.GenerateBellyReagents_absorbing(seconds_per_tick)
			consider_healthbar(L, old_nutri, living_parent)

			if(!vore_belly.message_timers[REF(L)] || vore_belly.message_timers[REF(L)] <= world.time)
				to_chat(living_parent, span_notice(vore_belly.get_drain_messages_owner(L)))
				to_chat(L, span_notice(vore_belly.get_drain_messages_prey(L)))
				vore_belly.message_timers[REF(L)] = world.time + 10 SECONDS

/datum/digest_mode/drain/consider_healthbar(mob/living/L, old_nutrition, mob/living/receiver)
	if(old_nutrition <= L.nutrition)
		return
	var/old_percent = ((old_nutrition - ABSORB_NUTRITION_BARRIER) / 500) * 100
	var/new_percent = ((L.nutrition - ABSORB_NUTRITION_BARRIER) / 500) * 100
	check_healthbar_threshold(L, old_percent, new_percent, receiver)

/// Heal mode
/datum/digest_mode/heal
	name = DIGEST_MODE_HEAL
	gurgle_noises = TRUE

/datum/digest_mode/heal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent

	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()

	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD)
			continue
		var/old_health = L.health
		var/brute = L.get_brute_loss()
		var/burn = L.get_fire_loss()
		var/oxy = L.get_oxy_loss()
		var/tox = L.get_tox_loss()
		var/has_damage = (brute > 0 || burn > 0 || oxy > 0 || tox > 0)

		if(living_parent.nutrition > ABSORB_NUTRITION_BARRIER && has_damage)
			var/heal_amount = 0.75 * seconds_per_tick
			var/actual_healing = 0

			if(brute > 0)
				L.adjust_brute_loss(-heal_amount)
				actual_healing += heal_amount
			if(burn > 0)
				L.adjust_fire_loss(-heal_amount)
				actual_healing += heal_amount
			if(oxy > 0)
				L.adjust_oxy_loss(-heal_amount * 1.5)
				actual_healing += heal_amount * 0.5
			if(tox > 0)
				L.adjust_tox_loss(-heal_amount * 1.5)
				actual_healing += heal_amount * 0.5

			living_parent.adjust_nutrition(-NUTRITION_PER_DAMAGE * actual_healing)
			consider_healthbar(L, old_health, living_parent)

			if(!vore_belly.message_timers[REF(L)] || vore_belly.message_timers[REF(L)] <= world.time)
				to_chat(living_parent, span_notice(vore_belly.get_heal_messages_owner(L)))
				to_chat(L, span_notice(vore_belly.get_heal_messages_prey(L)))
				vore_belly.message_timers[REF(L)] = world.time + 10 SECONDS

/datum/digest_mode/heal/consider_healthbar(mob/living/L, old_health, mob/living/receiver)
	if(old_health >= L.health || !L.maxHealth)
		return
	var/old_percent = ishuman(L) ? ((old_health + 100) / (L.maxHealth + 100)) * 100 : (old_health / L.maxHealth) * 100
	var/new_percent = ishuman(L) ? ((L.health + 100) / (L.maxHealth + 100)) * 100 : (L.health / L.maxHealth) * 100
	check_healthbar_threshold(L, old_percent, new_percent, receiver)

/// Selective mode (real per-prey / per-belly preference resolution from Rogue Star)
/datum/digest_mode/selective
	name = DIGEST_MODE_SELECTIVE
	gurgle_noises = TRUE

/datum/digest_mode/selective/proc/get_selective_mode(obj/vore_belly/vore_belly, mob/living/L)
	var/prey_pref = L.get_selective_preference()
	switch(prey_pref)
		if(DIGEST_MODE_DIGEST)
			return L.vore_can_digest() ? DIGEST_MODE_DIGEST : (L.vore_can_drain() ? DIGEST_MODE_DRAIN : DIGEST_MODE_SAFE)
		if(DIGEST_MODE_ABSORB)
			return L.vore_can_absorb() ? DIGEST_MODE_ABSORB : (L.vore_can_drain() ? DIGEST_MODE_DRAIN : DIGEST_MODE_SAFE)
		if(DIGEST_MODE_DRAIN)
			return L.vore_can_drain() ? DIGEST_MODE_DRAIN : DIGEST_MODE_SAFE
		else
			switch(vore_belly.selective_preference)
				if(DIGEST_MODE_DIGEST)
					if(L.vore_can_digest())
						return DIGEST_MODE_DIGEST
					if(L.vore_can_absorb())
						return DIGEST_MODE_ABSORB
					return L.vore_can_drain() ? DIGEST_MODE_DRAIN : DIGEST_MODE_SAFE
				if(DIGEST_MODE_ABSORB)
					if(L.vore_can_absorb())
						return DIGEST_MODE_ABSORB
					if(L.vore_can_digest())
						return DIGEST_MODE_DIGEST
					return L.vore_can_drain() ? DIGEST_MODE_DRAIN : DIGEST_MODE_SAFE
				if(DIGEST_MODE_DRAIN)
					return L.vore_can_drain() ? DIGEST_MODE_DRAIN : DIGEST_MODE_SAFE
	return DIGEST_MODE_SAFE

/datum/digest_mode/selective/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	var/nutri_mult = vore_belly.nutrition_percent / 100
	var/make_reagents = (vore_belly.reagentbellymode && vore_belly.reagents && vore_belly.reagents.total_volume < vore_belly.custom_max_volume)

	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()

	for(var/mob/living/L in vore_belly)
		var/mode = get_selective_mode(vore_belly, L)
		switch(mode)
			if(DIGEST_MODE_DIGEST)
				if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
					continue
				if(L.stat == DEAD)
					if(L.vore_can_qdel())
						if(make_reagents && (vore_belly.reagent_mode_flags & REAGENT_MODE_DIGEST))
							vore_belly.GenerateBellyReagents_digested()
						vore_belly.digestion_death(L)
					continue
				var/old_health = L.health
				var/total_damage = 0
				var/overall = max(vore_belly.belly_overall_mult, 0)
				if(vore_belly.brute_damage > 0)
					var/dmg = vore_belly.brute_damage * seconds_per_tick * overall
					L.adjust_brute_loss(dmg)
					total_damage += dmg
				if(vore_belly.burn_damage > 0)
					var/dmg = vore_belly.burn_damage * seconds_per_tick * overall
					L.adjust_fire_loss(dmg)
					total_damage += dmg
				if(vore_belly.oxy_damage > 0)
					var/dmg = vore_belly.oxy_damage * seconds_per_tick * overall
					L.adjust_oxy_loss(dmg)
					total_damage += dmg * 0.5
				if(vore_belly.tox_damage > 0)
					var/dmg = vore_belly.tox_damage * seconds_per_tick * overall
					L.adjust_tox_loss(dmg)
					total_damage += dmg
				if(total_damage > 0)
					var/nutri_gain = NUTRITION_PER_DAMAGE * total_damage * nutri_mult
					if(make_reagents && (vore_belly.reagent_mode_flags & REAGENT_MODE_DIGEST))
						living_parent.adjust_nutrition(nutri_gain * 0.6)
						vore_belly.digest_nutri_gain += nutri_gain * 0.4
						vore_belly.GenerateBellyReagents_digesting()
					else
						living_parent.adjust_nutrition(nutri_gain)
				var/datum/digest_mode/digest/DM = GLOB.digest_modes[DIGEST_MODE_DIGEST]
				DM?.consider_healthbar(L, old_health, living_parent)
			if(DIGEST_MODE_ABSORB)
				if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
					continue
				if(L.nutrition < ABSORB_NUTRITION_BARRIER)
					if(make_reagents && (vore_belly.reagent_mode_flags & REAGENT_MODE_ABSORB))
						vore_belly.GenerateBellyReagents_absorbed()
					vore_belly.absorb(L)
					continue
				var/old_nutri = L.nutrition
				var/transfer = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick * nutri_mult
				L.adjust_nutrition(-transfer)
				living_parent.adjust_nutrition(transfer)
				if(make_reagents && (vore_belly.reagent_mode_flags & REAGENT_MODE_ABSORB))
					vore_belly.GenerateBellyReagents_absorbing(seconds_per_tick)
				var/datum/digest_mode/absorb/AM = GLOB.digest_modes[DIGEST_MODE_ABSORB]
				AM?.consider_healthbar(L, old_nutri, living_parent)
			if(DIGEST_MODE_DRAIN)
				if(L.stat == DEAD || L.nutrition <= ABSORB_NUTRITION_BARRIER)
					continue
				var/old_nutri = L.nutrition
				var/drain = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick * nutri_mult
				L.adjust_nutrition(-drain)
				living_parent.adjust_nutrition(drain)
				if(make_reagents && (vore_belly.reagent_mode_flags & REAGENT_MODE_DRAIN))
					vore_belly.GenerateBellyReagents_absorbing(seconds_per_tick)
				var/datum/digest_mode/drain/DRM = GLOB.digest_modes[DIGEST_MODE_DRAIN]
				DRM?.consider_healthbar(L, old_nutri, living_parent)

/// Numbing mode: stamina + gentle drowsiness + periodic feedback
/datum/digest_mode/numb
	name = DIGEST_MODE_NUMB
	gurgle_noises = TRUE

/datum/digest_mode/numb/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD)
			continue
		L.adjust_stamina_loss(4 * seconds_per_tick)
		L.adjust_drowsiness_up_to(2 SECONDS, 20 SECONDS)
		if(!vore_belly.message_timers[REF(L)] || vore_belly.message_timers[REF(L)] <= world.time)
			to_chat(L, span_notice(vore_belly.get_numb_messages_prey(L)))
			vore_belly.message_timers[REF(L)] = world.time + 15 SECONDS

/// Steal mode: drains nutrition and stamina
/datum/digest_mode/steal
	name = DIGEST_MODE_STEAL
	gurgle_noises = TRUE

/datum/digest_mode/steal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	for(var/mob/living/L in vore_belly)
		if(!L.vore_can_drain() || L.stat == DEAD)
			continue
		if(L.nutrition > ABSORB_NUTRITION_BARRIER)
			var/nutrition_drain = NUTRITION_PER_DAMAGE * 2 * seconds_per_tick * (vore_belly.nutrition_percent / 100)
			L.adjust_nutrition(-nutrition_drain)
			living_parent.adjust_nutrition(nutrition_drain)
		L.adjust_stamina_loss(2 * seconds_per_tick)
		living_parent.adjust_stamina_loss(-1 * seconds_per_tick)

/// Shrink mode: shrinks prey toward belly.shrink_grow_size via /mob/living/update_transform()
/datum/digest_mode/shrink
	name = DIGEST_MODE_SHRINK
	gurgle_noises = TRUE

/datum/digest_mode/shrink/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD || !L.vore_can_resize())
			continue
		var/target = clamp(vore_belly.shrink_grow_size, VORE_MIN_SIZE, VORE_MAX_SIZE)
		if(L.current_size > target)
			var/next_size = max(target, L.current_size - (0.02 * seconds_per_tick))
			vore_belly.owner.vore_resize_mob(L, next_size)
		if(L.vore_can_drain() && L.nutrition > ABSORB_NUTRITION_BARRIER)
			var/drain = NUTRITION_PER_DAMAGE * seconds_per_tick * (vore_belly.nutrition_percent / 100)
			L.adjust_nutrition(-drain)
			living_parent.adjust_nutrition(drain)

/// Grow mode: grows prey toward belly.shrink_grow_size via /mob/living/update_transform()
/datum/digest_mode/grow
	name = DIGEST_MODE_GROW
	gurgle_noises = TRUE

/datum/digest_mode/grow/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD || !L.vore_can_resize())
			continue
		var/target = clamp(vore_belly.shrink_grow_size, VORE_MIN_SIZE, VORE_MAX_SIZE)
		if(L.current_size < target)
			var/next_size = min(target, L.current_size + (0.02 * seconds_per_tick))
			vore_belly.owner.vore_resize_mob(L, next_size)

/// Size Steal mode: shrinks prey and grows pred via /mob/living/update_transform()
/datum/digest_mode/size_steal
	name = DIGEST_MODE_SIZE_STEAL
	gurgle_noises = TRUE

/datum/digest_mode/size_steal/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	var/mob/living/living_parent = vore_belly.owner.parent
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	for(var/mob/living/L in vore_belly)
		if(L.stat == DEAD)
			continue
		if(L.vore_can_resize() && living_parent.vore_can_resize())
			var/target = clamp(vore_belly.shrink_grow_size, VORE_MIN_SIZE, VORE_MAX_SIZE)
			if(L.current_size > target && living_parent.current_size < VORE_MAX_SIZE)
				var/step_amt = 0.02 * seconds_per_tick
				vore_belly.owner.vore_resize_mob(L, max(target, L.current_size - step_amt))
				vore_belly.owner.vore_resize_mob(living_parent, min(VORE_MAX_SIZE, living_parent.current_size + step_amt))
		if(L.vore_can_drain() && L.nutrition > ABSORB_NUTRITION_BARRIER)
			var/drain = NUTRITION_PER_DAMAGE * 1.5 * seconds_per_tick * (vore_belly.nutrition_percent / 100)
			L.adjust_nutrition(-drain)
			living_parent.adjust_nutrition(drain)

/// Egg mode: encases eligible prey (and loose items) inside a real hatchable /obj/item/vore_egg
/datum/digest_mode/egg
	name = DIGEST_MODE_EGG
	gurgle_noises = TRUE

/datum/digest_mode/egg/handle_belly(obj/vore_belly/vore_belly, seconds_per_tick)
	if(gurgle_noises)
		vore_belly.try_play_gurgle_sound()
	var/mob/living/living_parent = vore_belly.owner.parent

	for(var/mob/living/L in vore_belly)
		if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE) || !L.vore_can_egg())
			continue
		var/obj/item/vore_egg/egg = vore_belly.encase_in_egg(L)
		if(egg)
			to_chat(living_parent, span_notice("Your [LOWER_TEXT(vore_belly.name)] finishes encasing [L] inside [egg]!"))
			to_chat(L, span_warning("[living_parent]'s [LOWER_TEXT(vore_belly.name)] encases you inside [egg]! Struggle or wait to hatch out."))
