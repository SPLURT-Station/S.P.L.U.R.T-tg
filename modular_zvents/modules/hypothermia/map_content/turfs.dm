/*
	Turfs
*/
/turf/open/openspace/icy_planet
	planetary_atmos = TRUE
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	can_build_on = FALSE
	baseturfs = /turf/open/openspace/icy_planet

/turf/open/misc/dirt/icy_planet
	planetary_atmos = TRUE
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	baseturfs = /turf/open/misc/dirt/icy_planet

/turf/open/misc/dirt/icy_planet/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/diggable, /obj/item/stack/ore/glass, 2, 0)

/turf/open/misc/icy_planet
	planetary_atmos = TRUE
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	flags_1 = NO_SCREENTIPS_1 | CAN_BE_DIRTY_1
	turf_flags = IS_SOLID | NO_RUST | NO_RUINS
	underfloor_accessibility = UNDERFLOOR_VISIBLE

/turf/open/chasm/icy_planet
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	planetary_atmos = TRUE
	baseturfs = /turf/open/chasm/icy_planet

/turf/open/chasm/icy_planet/TerraformTurf(path, new_baseturf, flags)
	return

/turf/open/chasm/icy_planet/rcd_act(mob/user, obj/item/construction/rcd/the_rcd, list/rcd_data)
	return

/turf/open/chasm/icy_planet/Melt()
	to_be_destroyed = FALSE
	return src

/turf/open/chasm/icy_planet/attackby(obj/item/C, mob/user, list/modifiers, list/attack_modifiers)
	rescue(user)

/turf/open/chasm/icy_planet/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(!.)
		return rescue(user)

/turf/open/chasm/icy_planet/examine(mob/user)
	. = ..()
	. += span_notice("A fall won't kill outright. Reach in to haul up anyone stuck down there.")

/// Whether a mob that fell in lives to climb back out
/turf/open/chasm/proc/survive_fall(mob/living/fallen)
	return FALSE

/turf/open/chasm/icy_planet/survive_fall(mob/living/fallen)
	if(!ishuman(fallen) || fallen.stat == DEAD)
		return FALSE
	fallen.SetStun(0, ignore_canstun = TRUE)
	fallen.Paralyze(4 SECONDS)
	fallen.adjust_brute_loss(20)
	// Landing on a limb usually breaks it, padding on that limb is what saves it
	var/mob/living/carbon/human/victim = fallen
	var/obj/item/bodypart/limb = victim.get_bodypart(pick(GLOB.limb_zones))
	if(limb && prob(CREVASSE_FRACTURE_CHANCE - victim.getarmor(limb.body_zone, MELEE) * CREVASSE_ARMOR_FACTOR))
		victim.cause_wound_of_type_and_severity(WOUND_BLUNT, limb, WOUND_SEVERITY_SEVERE, wound_source = "fall into a crevasse")
	to_chat(fallen, span_userdanger("You slam into an ice ledge partway down the crevasse!"))
	to_chat(fallen, span_notice("Try to move to climb out. It is a long climb, and far longer without a pickaxe or climbing gear on you. Anyone at the edge can reach in to pull you up."))
	return TRUE

/// Pickaxes and climbing hooks anywhere on the mob count
/turf/open/chasm/icy_planet/proc/has_climbing_gear(mob/living/climber)
	for(var/obj/item/thing in climber.get_all_contents())
		if(thing.tool_behaviour == TOOL_MINING || istype(thing, /obj/item/climbing_hook))
			return TRUE
	return FALSE

/// Clicking the crevasse hauls up the nearest mob stuck in it, bodies included
/turf/open/chasm/icy_planet/proc/rescue(mob/living/user)
	if(!isliving(user) || DOING_INTERACTION_WITH_TARGET(user, src))
		return FALSE
	for(var/mob/living/fallen as anything in GLOB.chasm_fallen_mobs[get_chasm_category(src)])
		var/turf/open/chasm/icy_planet/depths = get_turf(fallen)
		if(fallen == user || !istype(depths) || get_dist(src, depths) > CREVASSE_RESCUE_RANGE)
			continue
		INVOKE_ASYNC(src, PROC_REF(climb_out), fallen, user)
		return TRUE
	balloon_alert(user, "nobody down there!")
	return FALSE

/// climber leaves the crevasse, on their own or hauled up by helper
/turf/open/chasm/icy_planet/proc/climb_out(mob/living/climber, mob/living/helper)
	var/alone = (climber == helper)
	var/geared = alone && has_climbing_gear(climber)
	var/delay = alone ? (geared ? CREVASSE_GEAR_CLIMB_TIME : CREVASSE_CLIMB_TIME) : CREVASSE_RESCUE_TIME
	if(alone)
		to_chat(climber, geared ? span_notice("You dig your gear into the ice and start climbing.") : span_warning("You start clawing your way up the ice bare-handed. This will take a long while."))
	else
		helper.visible_message(span_notice("[helper] reaches down into [src]."), span_notice("You start hauling [climber] up."))
		to_chat(climber, span_notice("[helper] is hauling you up!"))
	if(!do_after(helper, delay, src) || QDELETED(climber) || !istype(climber.loc, /obj/effect/abstract/chasm_storage))
		return
	var/turf/exit = alone ? null : get_turf(helper)
	if(alone)
		for(var/turf/open/option in RANGE_TURFS(CREVASSE_EXIT_RANGE, src))
			if(ischasm(option) || option.is_blocked_turf())
				continue
			if(!exit || get_dist(src, option) < get_dist(src, exit))
				exit = option
	if(!exit || ischasm(exit))
		to_chat(climber, span_warning("There's no solid edge within reach."))
		return
	climber.forceMove(exit)
	climber.Knockdown(2 SECONDS)
	climber.visible_message(span_notice("[climber] is dragged out of [src]."), span_notice("You make it out of the crevasse."))

/// Shows whoever is stuck in a crevasse as small, dimmed figures down in it
/obj/effect/abstract/chasm_storage/proc/show_fallen(mob/living/leaving)
	cut_overlays()
	if(!istype(loc, /turf/open/chasm/icy_planet))
		return
	var/count = 0
	for(var/mob/living/fallen in src)
		if(fallen == leaving)
			continue
		var/mutable_appearance/figure = new(fallen)
		figure.transform = matrix().Scale(0.5)
		figure.color = "#8a8a99"
		figure.pixel_x = (count % 3 - 1) * 8
		figure.pixel_y = -4
		figure.pixel_w = 0
		figure.pixel_z = 0
		add_overlay(figure)
		count++

/obj/effect/abstract/chasm_storage/Entered(atom/movable/arrived)
	. = ..()
	if(isliving(arrived))
		show_fallen()
		// Admin jumps and other abstract moves skip Exited, so watch the mob itself
		RegisterSignal(arrived, COMSIG_MOVABLE_MOVED, PROC_REF(fallen_moved), override = TRUE)

/// Cleans up after a mob that left by any means, including ones that never call Exited
/obj/effect/abstract/chasm_storage/proc/fallen_moved(mob/living/source)
	SIGNAL_HANDLER
	if(source.loc == src)
		return
	UnregisterSignal(source, list(COMSIG_MOVABLE_MOVED, COMSIG_LIVING_REVIVE))
	LAZYREMOVE(GLOB.chasm_fallen_mobs[get_chasm_category(loc)], source)
	show_fallen(source)

/obj/effect/abstract/chasm_storage/Exited(atom/movable/gone)
	. = ..()
	if(isliving(gone))
		show_fallen(gone)

/// Moving while stuck in a crevasse starts the climb
/obj/effect/abstract/chasm_storage/relaymove(mob/living/user, direction)
	var/turf/open/chasm/icy_planet/crevasse = loc
	if(!istype(crevasse) || DOING_INTERACTION_WITH_TARGET(user, crevasse))
		return ..()
	INVOKE_ASYNC(crevasse, TYPE_PROC_REF(/turf/open/chasm/icy_planet, climb_out), user, user)

/turf/open/chasm/icy_planet/build_with_rods(obj/item/stack/rods/used_rods, mob/user)
	return

/turf/open/misc/icy_planet/snow
	gender = PLURAL
	name = "snow"
	desc = "Looks cold."
	icon = 'modular_zvents/icons/turf/snow.dmi'
	icon = 'modular_zvents/icons/turf/snow.dmi'
	baseturfs = /turf/open/misc/icy_planet/snow
	icon_state = "snow_2_1"
	base_icon_state = "snow"

	slowdown = 2
	bullet_sizzle = TRUE
	bullet_bounce_sound = null

	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND
	heavyfootstep = FOOTSTEP_SAND
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY

/turf/open/misc/icy_planet/snow/Initialize(mapload)
	. = ..()
	// If only one state, this can be removed; pick_weight allows easy expansion
	icon_state = "snow_" + pick_weight(list(
		pick_weight(list(
			"2_1" = 5,
			"2_2" = 5,
			"2_3" = 5,
			"2_4" = 5,
			"2_5" = 5,
			"2_6" = 5,
		)) = 90,
		pick_weight(list(
			"1_1" = 5,
			"1_2" = 5,
			"1_3" = 5,
			"1_4" = 5,
			"1_5" = 5,
			"1_6" = 5,
		)) = 15
	))

	AddElement(/datum/element/diggable, /obj/item/stack/sheet/mineral/snow, 2)





/turf/open/misc/icy_planet/snow/proc/on_step(mob/living/stepper)
	// Optional: Footprint or crunch sound on step
	if(ishuman(stepper))
		var/mob/living/carbon/human/H = stepper
		if(HAS_TRAIT(H, TRAIT_LIGHT_STEP))
			return
		// playsound(src, 'sound/effects/snow_step.ogg', 50, TRUE)
		// Leave temporary footprint overlay
		// new /obj/effect/decal/cleanable/snowprint(src)


/turf/open/misc/icy_planet/snow/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(isliving(arrived))
		var/mob/living/l = arrived
		on_step(l)


/turf/open/misc/icy_planet/ice
	gender = NEUTER
	name = "ice"
	desc = "Thin, slippery ice. Watch your step."
	icon = 'icons/turf/snow.dmi'
	damaged_dmi = 'icons/turf/snow.dmi'
	baseturfs = /turf/open/misc/icy_planet/snow
	icon_state = "ice"
	base_icon_state = "ice"

	slowdown = 1.5
	bullet_sizzle = TRUE

	barefootstep = FOOTSTEP_HARD_BAREFOOT
	clawfootstep = FOOTSTEP_HARD_CLAW
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY



/turf/open/misc/icy_planet/ice/Initialize(mapload)
	. = ..()

	// Random cracks or variants
	icon_state = "ice" + pick_weight(list(
		"1" = 70,
		"cracked" = 30
	))

	air.temperature = TM70C
	AddComponent(/datum/component/slippery, min_slip_time = 4 SECONDS, max_slip_time = 8 SECONDS, floor_type = src, silent = FALSE)



// Subtype for cave floor (from frozen_caves generator)
/turf/open/misc/icy_planet/ice_cave_floor
	name = "frozen cave floor"
	desc = "A thin layer of ice over rocky ground. Echoey and cold."
	icon = 'icons/turf/snow.dmi'
	icon_state = "ice_cave"
	base_icon_state = "ice_cave"
	baseturfs = /turf/open/misc/icy_planet/ice_cave_floor

	slowdown = 1


/turf/open/misc/icy_planet/ice_cave_floor/Initialize(mapload)
	. = ..()
	air.temperature = TM90C


// Closed turf, mineral

/turf/closed/mineral/random/icy_planet
	name = "rock"
	icon = MAP_SWITCH('icons/turf/walls/icerock_wall.dmi', 'icons/turf/mining.dmi')
	base_icon_state = "icerock_wall"
	baseturfs = /turf/open/misc/icy_planet/snow
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	mineral_chance = 5
	exposure_based = FALSE

/turf/closed/mineral/random/icy_planet/mineral_chances()
	return list(
		/obj/item/stack/ore/gold = 1,
		/obj/item/stack/ore/iron = 30,
		/obj/item/stack/ore/silver = 6,
		/obj/item/stack/ore/titanium = 2,
		/obj/item/stack/ore/uranium = 1,
	)

/turf/closed/mineral/random/icy_planet/snow
	name = "snowy mountainside"
	icon = MAP_SWITCH('icons/turf/walls/mountain_wall.dmi', 'icons/turf/mining.dmi')
	icon_state = "mountainrock"
	base_icon_state = "mountain_wall"
	smoothing_flags = SMOOTH_BITMASK | SMOOTH_BORDER
	canSmoothWith = SMOOTH_GROUP_CLOSED_TURFS


/turf/closed/mineral/random/icy_planet/iron_rich
	mineral_chance = 75

/turf/closed/mineral/random/icy_planet/iron_rich/mineral_chances()
	return list(/obj/item/stack/ore/iron = 1)

/turf/closed/mineral/random/icy_planet/snow/iron_rich
	mineral_chance = 75

/turf/closed/mineral/random/icy_planet/snow/iron_rich/mineral_chances()
	return list(/obj/item/stack/ore/iron = 1)

/turf/closed/mineral/random/icy_planet/cave
	name = "mountainside"
	icon = MAP_SWITCH('icons/turf/smoothrocks.dmi', 'icons/turf/mining.dmi')
	icon_state = "rock"
	smoothing_groups = SMOOTH_GROUP_CLOSED_TURFS + SMOOTH_GROUP_MINERAL_WALLS
	canSmoothWith = SMOOTH_GROUP_MINERAL_WALLS
	smoothing_flags = SMOOTH_BITMASK | SMOOTH_BORDER
	baseturfs = /turf/open/misc/dirt/station

/obj/effect/mapping_helpers/turf_cracks
	name = "Turf cracks (black)"
	desc = "Places black cracks overlay on the turf."
	icon = 'icons/obj/structures.dmi'
	icon_state = "damage25"


	var/crack_alpha = 255
	var/crack_blend = ICON_OVERLAY

/obj/effect/mapping_helpers/turf_cracks/Initialize(mapload)
	. = ..()
	if(!mapload)
		return

	var/turf/T = get_turf(src)
	if(!T)
		return

	var/mutable_appearance/crack = mutable_appearance('icons/obj/structures.dmi', icon_state, DAMAGE_LAYER)
	crack.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	crack.color = "#000000"
	crack.alpha = crack_alpha
	// crack.blend_mode = crack_blend

	T.add_overlay(crack)
	qdel(src)


/obj/effect/mapping_helpers/turf_cracks/light
	name = "Turf cracks – light (black)"
	icon_state = "damage25"

/obj/effect/mapping_helpers/turf_cracks/heavy
	name = "Turf cracks – heavy (black)"
	icon_state = "damage50"

/obj/effect/mapping_helpers/turf_cracks/severe
	name = "Turf cracks – severe (black)"
	icon_state = "damage75"

