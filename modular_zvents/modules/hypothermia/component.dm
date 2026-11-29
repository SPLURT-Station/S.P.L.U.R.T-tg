#define HYPOTHERMIA_PARALYSIS "hypothermia_paralysis"

#define HYPOTHERMIA_COLDLEVEL_SAFE      0
#define HYPOTHERMIA_COLDLEVEL_LOW       1
#define HYPOTHERMIA_COLDLEVEL_MODERATE  2
#define HYPOTHERMIA_COLDLEVEL_HIGH      3
#define HYPOTHERMIA_COLDLEVEL_LETHAL    4

#define HYPOTHERMIA_TRESHOLD_SAFE      (T0C + 37)
#define HYPOTHERMIA_TRESHOLD_LOW       (T0C + 35)
#define HYPOTHERMIA_TRESHOLD_MODERATE  (T0C + 32)
#define HYPOTHERMIA_TRESHOLD_HIGH      (T0C + 28)
#define HYPOTHERMIA_TRESHOLD_LETHAL    (T0C + 24)

/datum/component/hypothermia
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/stored_bodytemperature = 310
	var/cooling_rate = 0.33
	var/heating_rate = 0.2
	var/max_temp = 320
	var/maximum_diff = -120
	var/base_rate = 1
	var/cooling_cooldown = 90 SECONDS
	var/heat_cooldown = 10 SECONDS
	var/weather_effect_cooldown = 7 SECONDS
	var/area_tempeture_cooldown = 2 SECONDS
	var/lower_cooltreshhold = T0C + 10
	var/coldlevel = HYPOTHERMIA_COLDLEVEL_SAFE
	var/normal_body_temp =  310


	var/static/list/threshold_data = list(
		list("temp" = HYPOTHERMIA_TRESHOLD_SAFE, "level" = HYPOTHERMIA_COLDLEVEL_SAFE, "stamina" = 1),
		list("temp" = HYPOTHERMIA_TRESHOLD_LOW, "level" = HYPOTHERMIA_COLDLEVEL_LOW, "stamina" = 0.9),
		list("temp" = HYPOTHERMIA_TRESHOLD_MODERATE, "level" = HYPOTHERMIA_COLDLEVEL_MODERATE, "stamina" = 0.7),
		list("temp" = HYPOTHERMIA_TRESHOLD_HIGH, "level" = HYPOTHERMIA_COLDLEVEL_HIGH, "stamina" = 0.5),
		list("temp" = HYPOTHERMIA_TRESHOLD_LETHAL, "level" = HYPOTHERMIA_COLDLEVEL_LETHAL, "stamina" = 0.4),
	)

	var/list/thresholds

	COOLDOWN_DECLARE(area_tempeture_incress)
	COOLDOWN_DECLARE(temperature_incress_cooldown)
	COOLDOWN_DECLARE(shiver_cooldown)
	COOLDOWN_DECLARE(mild_message_cooldown)
	COOLDOWN_DECLARE(confusion_cooldown)
	COOLDOWN_DECLARE(frostbite_cooldown)
	COOLDOWN_DECLARE(paradox_cooldown)
	COOLDOWN_DECLARE(unconscious_cooldown)
	COOLDOWN_DECLARE(organ_damage_cooldown)
	COOLDOWN_DECLARE(temperature_decress_cooldown)
	COOLDOWN_DECLARE(weather_damage_cooldown)

	var/list/disabled_limbs

/datum/component/hypothermia/Initialize()
	. = ..()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

	var/mob/living/L = parent
	thresholds = deep_copy_list(threshold_data)

	var/cold_mod = 1
	if(ishuman(L))
		var/mob/living/carbon/human/H = L
		var/datum/species/S = H.dna?.species
		if(S)
			cold_mod = S.coldmod
			var/temp_adjust = (cold_mod - 1) * 10
			for(var/list/data in thresholds)
				data["temp"] += temp_adjust
	cooling_rate *= cold_mod

	disabled_limbs = list()
	COOLDOWN_START(src, temperature_decress_cooldown, cooling_cooldown)
	RegisterWithParent()

/datum/component/hypothermia/Destroy(force)
	UnregisterFromParent()
	. = ..()

/datum/component/hypothermia/RegisterWithParent()
	var/mob/living/living_parent = parent
	living_parent.add_traits(list(TRAIT_WEATHER_IMMUNE, TRAIT_RESISTCOLD), REF(src))
	if(living_parent.bodytemperature < stored_bodytemperature)
		living_parent.bodytemperature = stored_bodytemperature
		stored_bodytemperature = max_temp
	else
		stored_bodytemperature = living_parent.bodytemperature

	RegisterSignal(living_parent, COMSIG_MOB_HEAT_SOURCE_ACT, PROC_REF(on_heat_source_act), TRUE)
	RegisterSignal(living_parent, COMSIG_LIVING_HEALTHSCAN, PROC_REF(on_healthscan), TRUE)
	RegisterSignal(living_parent, COMSIG_LIVING_REVIVE, PROC_REF(on_revive), TRUE)
	START_PROCESSING(SSobj, src)

/datum/component/hypothermia/UnregisterFromParent()
	var/mob/living/living_parent = parent
	living_parent.remove_traits(list(TRAIT_WEATHER_IMMUNE, TRAIT_RESISTCOLD), REF(src))
	UnregisterSignal(living_parent, list(COMSIG_MOB_HEAT_SOURCE_ACT, COMSIG_LIVING_REVIVE, COMSIG_LIVING_HEALTHSCAN))
	cleanup_effects()
	STOP_PROCESSING(SSobj, src)


/// Health analyzers read out the hypothermia stage, the body temperature we track and where the next stage starts
/datum/component/hypothermia/proc/on_healthscan(datum/source, list/render_list, scanpower, mob/user, mode, tochat)
	SIGNAL_HANDLER
	var/message = "Hypothermia: [list("none", "mild", "moderate", "severe", "lethal")[coldlevel + 1]], body at [round(stored_bodytemperature - T0C, 0.1)] &deg;C"
	for(var/list/data in thresholds)
		if(data["level"] == coldlevel + 1)
			message += ", worsens below [round(data["temp"] - T0C, 0.1)] &deg;C"
	render_list += "<span class='[coldlevel ? "alert" : "info"] ml-1'>"
	render_list += conditional_tooltip(message, "Warm them at a fire, a heater or lit thermal beacons, and get them out of the wind.", tochat)
	render_list += "</span><br>"

/datum/component/hypothermia/proc/on_revive(mob/living/revived)
	stored_bodytemperature = normal_body_temp
	cleanup_effects(revived)

/datum/component/hypothermia/proc/on_heat_source_act(mob/target, datum/component/heat_source/source, amount, target_temperature)
	SIGNAL_HANDLER
	if(COOLDOWN_FINISHED(src, temperature_incress_cooldown))
		if(apply_heat(amount * base_rate, target_temperature))
			COOLDOWN_START(src, temperature_incress_cooldown, heat_cooldown)

/datum/component/hypothermia/proc/apply_heat(amount, target_temperature)
	var/mob/living/L = parent
	if(!L)
		return FALSE
	if(amount < 0 || target_temperature < lower_cooltreshhold || stored_bodytemperature >= target_temperature)
		return FALSE
	if(target_temperature < lower_cooltreshhold)
		amount *= 0.5
	stored_bodytemperature = stored_bodytemperature + (amount * heating_rate)
	stored_bodytemperature = clamp(stored_bodytemperature, T0C - 100, T0C + 500)
	return TRUE

/datum/component/hypothermia/proc/adjust_scaled_temp(mob/living/living_mob, amount, ignore_protection = FALSE)
	var/area/hypothermia/HA = get_area(living_mob)
	if(!istype(HA))
		return

	var/area_temperature = HA.area_temperature
	var/protection = 0
	if(ishuman(living_mob))
		var/mob/living/carbon/human/H = living_mob
		protection = H.get_cold_protection(area_temperature)
	else
		protection = 1

	var/effective_multiplier = 1 - (ignore_protection ? 0 : protection * 0.85)
	effective_multiplier = max(effective_multiplier, 0.08)

	var/scaled_amount = amount * base_rate * effective_multiplier

	scaled_amount = clamp(scaled_amount, -1.2, 1.2)

	if(abs(scaled_amount) < 0.01)
		scaled_amount = 0

	stored_bodytemperature += scaled_amount
	stored_bodytemperature = clamp(stored_bodytemperature, T0C - 100, T0C + 500)

/datum/component/hypothermia/proc/update_visual(mob/living/L, severity = 1)
	L.overlay_fullscreen("comp_hypothermia", /atom/movable/screen/fullscreen/cold_effect, severity)

/datum/component/hypothermia/proc/adjust_coldlevel()
	var/mob/living/L = parent
	if(!L)
		return

	var/new_level = HYPOTHERMIA_COLDLEVEL_SAFE
	var/list/new_data
	for(var/list/data in thresholds)  // find the deepest level
		if(stored_bodytemperature < data["temp"])
			new_level = data["level"]
			new_data = data
		else
			break
	if(coldlevel == new_level)
		return

	coldlevel = new_level
	apply_coldlevel_effects(L, new_level, new_data)

/datum/component/hypothermia/proc/apply_coldlevel_effects(mob/living/L, new_level, list/level_data)
	var/new_stamina_mult = level_data["stamina"] ? level_data["stamina"] : 1
	switch(new_level)
		if(HYPOTHERMIA_COLDLEVEL_SAFE)
			cleanup_effects(L)
		if(HYPOTHERMIA_COLDLEVEL_LOW)
			L.add_movespeed_modifier(/datum/movespeed_modifier/hypothermia_mild, TRUE)
		if(HYPOTHERMIA_COLDLEVEL_MODERATE)
			L.add_movespeed_modifier(/datum/movespeed_modifier/hypothermia_moderate, TRUE)
		if(HYPOTHERMIA_COLDLEVEL_HIGH, HYPOTHERMIA_COLDLEVEL_LETHAL)
			L.add_movespeed_modifier(/datum/movespeed_modifier/hypothermia_severe, TRUE)
			if(new_level == HYPOTHERMIA_COLDLEVEL_LETHAL)
				L.SetAllImmobility(4 SECONDS)

	var/initial_stamina = initial(L.max_stamina)
	if(ishuman(L))
		var/mob/living/carbon/human/H = L
		H.max_stamina = initial_stamina * new_stamina_mult
	update_visual(L, coldlevel)
	SEND_SOUND(L, 'modular_zvents/sounds/effects/hypothermia_cooling.ogg')

/datum/component/hypothermia/proc/cleanup_effects(mob/living/L)
	L.remove_movespeed_modifier(/datum/movespeed_modifier/hypothermia_mild)
	L.remove_movespeed_modifier(/datum/movespeed_modifier/hypothermia_moderate)
	L.remove_movespeed_modifier(/datum/movespeed_modifier/hypothermia_severe)
	L.clear_fullscreen("comp_hypothermia")

	for(var/obj/item/bodypart/limb in disabled_limbs)
		REMOVE_TRAIT(limb, TRAIT_PARALYSIS, HYPOTHERMIA_PARALYSIS)
		limb.update_disabled()
	disabled_limbs.Cut()

	L.set_confusion(0)
	L.set_slurring(0)
	L.set_jitter(0)

/datum/component/hypothermia/proc/apply_effects(mob/living/L, seconds_per_tick)
	var/body_temp_c = stored_bodytemperature - T0C
	if(body_temp_c > 35)
		cleanup_effects(L)
		return

	var/is_synth = issynthetic(L)
	var/cold_mod = 1
	if(ishuman(L))
		var/mob/living/carbon/human/H = L
		var/datum/species/S = H.dna?.species
		if(S)
			cold_mod = S.coldmod

	switch(coldlevel)
		if(HYPOTHERMIA_COLDLEVEL_LOW)
			if(COOLDOWN_FINISHED(src, shiver_cooldown))
				if(is_synth)
					do_sparks(2, TRUE, L)
					COOLDOWN_START(src, shiver_cooldown, rand(12 SECONDS, 40 SECONDS))
				else
					L.emote(pick("shiver", "cough", "sneeze"))
					COOLDOWN_START(src, shiver_cooldown, rand(9 SECONDS, 20 SECONDS))

			if(COOLDOWN_FINISHED(src, mild_message_cooldown))
				var/list/messages = is_synth ? list(
					"Warning: chassis cooling detected...",
					"Caution: circuit temperature dropping.",
					"Warning: hydraulic fluid viscosity increasing.",
					"System notice: minor power fluctuations due to cold.",
					"Caution: external temperature reducing efficiency."
				) : list(
					"The cold starts creeping under your skin...",
					"Your teeth start chattering on their own.",
					"Your fingertips start going numb.",
					"Goosebumps cover your arms.",
					"A deep chill settles in your chest."
				)
				to_chat(L, span_warning(pick(messages)))
				COOLDOWN_START(src, mild_message_cooldown, rand(60, 180) SECONDS)

		if(HYPOTHERMIA_COLDLEVEL_MODERATE)
			L.adjust_stamina_loss(0.1 * seconds_per_tick * cold_mod)
			if(COOLDOWN_FINISHED(src, confusion_cooldown))
				L.adjust_jitter(10 SECONDS)
				var/list/messages = is_synth ? list(
					"Error: processing lag due to low temperature...",
					"Warning: system glitches detected.",
					"Caution: sensor data distorted by the cold.",
					"Error: logic circuits slowing down.",
					"Warning: memory access delay."
				) : list(
					"Your thoughts grow sluggish and muddy...",
					"The world feels distant and unreal.",
					"You can't remember why you came here...",
					"Everything starts blurring into one...",
					"It's getting harder to focus your gaze."
				)
				to_chat(L, span_warning(pick(messages)))
				COOLDOWN_START(src, confusion_cooldown, rand(30, 60) SECONDS)

			if(COOLDOWN_FINISHED(src, unconscious_cooldown) && SPT_PROB(10, seconds_per_tick))
				COOLDOWN_START(src, unconscious_cooldown, rand(120, 180) SECONDS)
				L.Unconscious(rand(1 SECONDS, 2 SECONDS))
				L.adjust_organ_loss(ORGAN_SLOT_BRAIN, 0.25 * cold_mod, 100)
				L.adjust_organ_loss(ORGAN_SLOT_HEART, 0.2 * cold_mod, 70)
				L.adjust_oxy_loss(1.5 * cold_mod)

			if(SPT_PROB(10, seconds_per_tick) && COOLDOWN_FINISHED(src, frostbite_cooldown))
				COOLDOWN_START(src, frostbite_cooldown, rand(120, 300) SECONDS)
				apply_frostbite(L, rand(5, 10) * cold_mod)

		if(HYPOTHERMIA_COLDLEVEL_HIGH)
			if(SPT_PROB(10, seconds_per_tick) && COOLDOWN_FINISHED(src, paradox_cooldown))
				var/list/messages = is_synth ? list(
					"ERROR: OVERHEAT DETECTED! EMERGENCY HEAT DUMP!",
					"SYSTEM MALFUNCTION: THERMAL OVERLOAD!",
					"CRITICAL ERROR: REMOVE OUTER LAYERS!"
				) : list(
					"TOO HOT! IT'S BURNING ME!",
					"TAKE IT OFF! I'M ON FIRE!",
					"THE CLOTHES ARE SUFFOCATING ME!"
				)
				to_chat(L, span_userdanger(pick(messages)))
				paradox_undress(L)
				COOLDOWN_START(src, paradox_cooldown, rand(120 SECONDS, 300 SECONDS))

			if(SPT_PROB(10, seconds_per_tick) && COOLDOWN_FINISHED(src, frostbite_cooldown))
				apply_frostbite(L, rand(10, 18) * cold_mod)
				COOLDOWN_START(src, frostbite_cooldown, rand(30, 90) SECONDS)

			if(SPT_PROB(10, seconds_per_tick))
				if(is_synth)
					do_sparks(5, TRUE, L)
				else
					L.emote(pick("gasp", "shiver", "pale"))

		if(HYPOTHERMIA_COLDLEVEL_LETHAL)
			L.adjust_stamina_loss(0.3 * seconds_per_tick * cold_mod)

			L.adjust_organ_loss(ORGAN_SLOT_BRAIN, 0.8 * seconds_per_tick * cold_mod, 100)
			L.adjust_organ_loss(ORGAN_SLOT_HEART, 0.4 * seconds_per_tick * cold_mod, 70)
			L.adjust_organ_loss(ORGAN_SLOT_LUNGS, 0.9 * seconds_per_tick * cold_mod, 70)
			L.adjust_oxy_loss(1 * seconds_per_tick * cold_mod)

			if(SPT_PROB(10, seconds_per_tick) && COOLDOWN_FINISHED(src, frostbite_cooldown))
				apply_frostbite(L, rand(20, 30) * cold_mod)
				COOLDOWN_START(src, frostbite_cooldown, rand(30, 60) SECONDS)

			if(SPT_PROB(1, seconds_per_tick))
				var/list/messages = is_synth ? list(
					"Critical: all systems freezing...",
					"Error: power failure imminent.",
					"Shutdown sequence initiated...",
					"Warning: critical core temperature."
				) : list(
					"You can't feel anything anymore...",
					"The cold has swallowed everything around you.",
					"So quiet... so peaceful...",
					"Your heart is barely beating..."
				)
				to_chat(L, span_userdanger(pick(messages)))

			if(SPT_PROB(2, seconds_per_tick))
				disable_limb(L)


/datum/component/hypothermia/proc/handle_weather(seconds_per_tick)
	if(!COOLDOWN_FINISHED(src, weather_damage_cooldown))
		return
	var/mob/living/L = parent
	if(!L)
		return
	var/area/hypothermia/HA = get_area(L)
	if(!HA.outdoors)
		return
	var/datum/weather/affected_weather = HA.get_affected_weather()
	if(!affected_weather)
		return
	var/target_temp = affected_weather.weather_temperature
	if(stored_bodytemperature <= target_temp)
		return
	var/delta = (target_temp - stored_bodytemperature) * 0.01
	adjust_scaled_temp(L, (delta * cooling_rate * seconds_per_tick))
	COOLDOWN_START(src, weather_damage_cooldown, weather_effect_cooldown)


/datum/component/hypothermia/process(seconds_per_tick)
	var/mob/living/L = parent
	if(!L)
		return

	L.bodytemperature = stored_bodytemperature
	var/area/hypothermia/HA = get_area(L)
	if(!istype(HA, /area/hypothermia))
		return

	var/temp_diff = HA.area_temperature - stored_bodytemperature
	var/should_cool = (HA.area_temperature <= lower_cooltreshhold)

	if(temp_diff < maximum_diff)
		temp_diff = maximum_diff

	if(should_cool && COOLDOWN_FINISHED(src, temperature_decress_cooldown))
		adjust_scaled_temp(L, temp_diff * cooling_rate * seconds_per_tick)
		COOLDOWN_START(src, temperature_decress_cooldown, cooling_cooldown)

	else if(HA.area_temperature > lower_cooltreshhold && COOLDOWN_FINISHED(src, area_tempeture_incress))
		COOLDOWN_START(src, area_tempeture_incress, area_tempeture_cooldown)
		var/scaled_heat = 1 * heating_rate * 0.9 * seconds_per_tick
		if(HA.area_temperature < normal_body_temp)
			scaled_heat *= 0.8
			stored_bodytemperature = min(stored_bodytemperature + scaled_heat, normal_body_temp)
		else
			scaled_heat *= 0.7
			stored_bodytemperature = stored_bodytemperature + scaled_heat

	stored_bodytemperature = clamp(stored_bodytemperature, T0C - 100, T0C + 500)
	for(var/obj/item/bodypart/limb in disabled_limbs)
		if(world.time >= disabled_limbs[limb])
			REMOVE_TRAIT(limb, TRAIT_PARALYSIS, HYPOTHERMIA_PARALYSIS)
			limb.update_disabled()
			disabled_limbs -= limb
	handle_weather(seconds_per_tick)

	if(HAS_TRAIT(L, TRAIT_STASIS))
		return

	adjust_coldlevel()

	if(L.stat == DEAD)
		if(stored_bodytemperature <= TM70C && !(L.reagents.has_reagent(/datum/reagent/cryostylane, 2)))
			L.reagents.add_reagent(/datum/reagent/cryostylane, 3)
		return

	apply_effects(L, seconds_per_tick)

/datum/component/hypothermia/proc/disable_limb(mob/living/carbon/C)
	var/static/list/limb_weights = list(
		BODY_ZONE_L_ARM = 15,
		BODY_ZONE_R_ARM = 15,
		BODY_ZONE_L_LEG = 35,
		BODY_ZONE_R_LEG = 35
	)
	var/zone = pick_weight(limb_weights)
	var/obj/item/bodypart/limb = C.get_bodypart(zone)
	if(!limb || HAS_TRAIT(limb, TRAIT_PARALYSIS))
		return

	ADD_TRAIT(limb, TRAIT_PARALYSIS, HYPOTHERMIA_PARALYSIS)
	limb.update_disabled()
	disabled_limbs[limb] = world.time + rand(60 SECONDS, 150 SECONDS)

	to_chat(C, span_userdanger("Your [limb.name] has gone completely numb — you can't feel it or move it at all!"))

/datum/component/hypothermia/proc/apply_frostbite(mob/living/L, damage)
	if(!iscarbon(L))
		return
	var/mob/living/carbon/C = L

	var/obj/item/bodypart/affecting = C.get_bodypart(pick(list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_HEAD)))
	if(!affecting)
		return
	affecting.receive_damage(burn = max(1, round(damage * 0.6)), wound_bonus = 8)
	to_chat(L, span_danger("Your [affecting.name] burns with icy pain and turns black!"))


/datum/component/hypothermia/proc/paradox_undress(mob/living/carbon/C)
	var/list/items = C.get_equipped_items()
	items += C.held_items
	for(var/obj/item/I in shuffle(items))
		to_chat(C, span_userdanger("[I.name] is burning you, you want to take it off!"))
		to_chat(C, span_notice("Too hot... need to... cool down..."))
		break

/datum/movespeed_modifier/hypothermia_mild
	multiplicative_slowdown = 0.2

/datum/movespeed_modifier/hypothermia_moderate
	multiplicative_slowdown = 0.5

/datum/movespeed_modifier/hypothermia_severe
	multiplicative_slowdown = 1.0


#undef HYPOTHERMIA_PARALYSIS


/datum/component/heat_source
	dupe_mode = COMPONENT_DUPE_UNIQUE

	var/heat_output = 0
	var/heat_range = 1
	var/target_temperature = T20C

	VAR_PRIVATE/list/alerts = list()
	VAR_PRIVATE/alert_category = ""

/datum/component/heat_source/Initialize(_heat_output, _heat_power = 1 JOULES, _range = 1, _target_temperature = T20C)
	if(!isatom(parent))
		return COMPONENT_INCOMPATIBLE

	heat_output = _heat_output * _heat_power
	heat_range = _range
	target_temperature = _target_temperature
	alert_category = "heat_source_[REF(parent)]"

	RegisterSignal(parent, COMSIG_QDELETING, PROC_REF(on_parent_delete))

	var/area/A = get_area(parent)
	if(istype(A, /area/hypothermia))
		var/area/hypothermia/HA = A
		HA.heat_sources += WEAKREF(src)

	START_PROCESSING(SSobj, src)


/datum/component/heat_source/Destroy(force)
	. = ..()
	STOP_PROCESSING(SSobj, src)
	for(var/mob/living/alert_holder as anything in alerts)
		alert_holder.clear_alert(alert_category)
	alerts.Cut()

/datum/component/heat_source/proc/on_parent_delete(datum/source)
	SIGNAL_HANDLER
	var/area/A = get_area(parent)
	if(istype(A, /area/hypothermia))
		var/area/hypothermia/HA = A
		HA.heat_sources -= WEAKREF(src)
	qdel(src)

/datum/component/heat_source/process(seconds_per_tick)
	var/atom/movable/AM = parent
	if(QDELETED(AM))
		qdel(src)
		return

	var/area/A = get_area(AM)
	if(istype(A, /area/hypothermia) && !A.outdoors)
		var/area/hypothermia/HA = A
		if(!(HA.area_temperature >= target_temperature))
			var/heat_energy = heat_output * seconds_per_tick
			var/volume = HA.get_volume()
			if(volume > 0)
				var/temp_delta = heat_energy / (20 * volume)
				HA.adjust_temperature_scaled(temp_delta, target_temperature)

	var/list/in_range = list()
	if(heat_range > 0)
		for(var/mob/living/L in range(heat_range, parent))
			in_range[L] = TRUE
			if(!alerts[L])
				var/atom/movable/screen/alert/heating/alert = L.throw_alert(alert_category, /atom/movable/screen/alert/heating, new_master = parent)
				alert?.desc = "[parent] is warming you."
				alerts[L] = TRUE

			var/dist = get_dist(AM, L)
			if(dist == 0)
				dist = 1
			var/heat_energy = (heat_output * seconds_per_tick) / 2000
			var/effective_heat = heat_energy / (1 + dist * 2)
			SEND_SIGNAL(L, COMSIG_MOB_HEAT_SOURCE_ACT, src, effective_heat * seconds_per_tick, target_temperature)

	for(var/mob/living/left as anything in alerts)
		if(in_range[left])
			continue
		if(!QDELETED(left))
			left.clear_alert(alert_category)
		alerts -= left

/atom/movable/screen/alert/heating
	name = "Heating"
	icon_state = "template"
	use_user_hud_icon = TRUE


/atom/movable/screen/alert/heating/add_atom_icon(atom/atom)
	var/mutable_appearance/atom_appearance = ..()
	var/list/icon_dimensions = get_icon_dimensions(atom.icon)
	var/width = icon_dimensions["width"]
	var/height = icon_dimensions["height"]
	if(width <= ICON_SIZE_X && height <= ICON_SIZE_Y)
		return atom_appearance
	atom_appearance.pixel_x = 0
	atom_appearance.pixel_y = 0
	atom_appearance.pixel_w = 0
	atom_appearance.pixel_z = 0
	var/matrix/fit = matrix()
	fit.Scale(min(ICON_SIZE_X / width, ICON_SIZE_Y / height))
	fit.Translate((ICON_SIZE_X - width) / 2, (ICON_SIZE_Y - height) / 2)
	atom_appearance.transform = fit
	return atom_appearance

/atom/movable/screen/fullscreen/cold_effect
	icon = 'modular_zvents/icons/fullscreen/fullscreen_effects.dmi'
	icon_state = "hypothermiaoverlay"

/// How much of the hypothermia body heat loss this clothing cancels, shown on examine during the event
/obj/item/clothing/examine(mob/user)
	. = ..()
	if(!cold_protection || !min_cold_protection_temperature || !istype(SSround_events.active_event, /datum/full_round_event/hypothermia))
		return
	// Same body part weights as human get_cold_protection(), no new var names: the build is at BYOND's var ID cap
	var/amount = 0.3 * !!(cold_protection & HEAD)
	amount += 0.15 * (!!(cold_protection & CHEST) + !!(cold_protection & GROIN))
	amount += 0.075 * (!!(cold_protection & LEG_LEFT) + !!(cold_protection & LEG_RIGHT) + !!(cold_protection & ARM_LEFT) + !!(cold_protection & ARM_RIGHT))
	amount += 0.025 * (!!(cold_protection & FOOT_LEFT) + !!(cold_protection & FOOT_RIGHT) + !!(cold_protection & HAND_LEFT) + !!(cold_protection & HAND_RIGHT))
	// 0.85 matches /datum/component/hypothermia/proc/adjust_scaled_temp()
	. += span_notice("Hypothermia: cuts body heat loss by [round(min(amount, 1) * 85)]%, rated down to [round(min_cold_protection_temperature - T0C)]°C.")
	var/area/hypothermia/hypo_area = get_area(user)
	if(istype(hypo_area) && hypo_area.area_temperature < min_cold_protection_temperature)
		. += span_warning("It's too cold here for this to help at all.")
