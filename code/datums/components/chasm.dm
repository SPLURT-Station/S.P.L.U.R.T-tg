// Used by /turf/open/chasm and subtypes to implement the "dropping" mechanic
/datum/component/chasm
	var/turf/target_turf
	var/obj/effect/abstract/chasm_storage/storage
	var/fall_message = "GAH! Ah... where are you?"
	var/oblivion_message = "You stumble and stare into the abyss before you. It stares back, and you fall into the enveloping dark."

	/// List of refs to falling objects -> how many levels deep we've fallen
	var/static/list/falling_atoms
	var/static/list/forbidden_types = typecacheof(list(
		/obj/docking_port,
		/obj/effect/abstract,
		/obj/effect/atmos_shield,
		/obj/effect/collapse,
		/obj/effect/constructing_effect,
		/obj/effect/dummy/phased_mob,
		/obj/effect/ebeam,
		/obj/effect/fishing_float,
		/obj/effect/hotspot,
		/obj/effect/landmark,
		/obj/effect/light_emitter/tendril,
		/obj/effect/mapping_helpers,
		/obj/effect/particle_effect/ion_trails,
		/obj/effect/particle_effect/sparks,
		/obj/effect/portal,
		/obj/effect/projectile,
		/obj/effect/spectre_of_resurrection,
		/obj/effect/temp_visual,
		/obj/effect/wisp,
		/obj/energy_ball,
		/obj/narsie,
		/obj/projectile,
		/obj/singularity,
		/obj/structure/lattice,
		/obj/structure/stone_tile,
		/obj/structure/ore_vent,
	))

/datum/component/chasm/Initialize(turf/target, mapload)
	if(!isturf(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, SIGNAL_ADDTRAIT(TRAIT_CHASM_STOPPED), PROC_REF(on_chasm_stopped))
	RegisterSignal(parent, SIGNAL_REMOVETRAIT(TRAIT_CHASM_STOPPED), PROC_REF(on_chasm_no_longer_stopped))
	target_turf = target
	ADD_TRAIT(parent, TRAIT_AI_AVOID_TURF, REF(src))
	RegisterSignal(parent, COMSIG_ATOM_ABSTRACT_ENTERED, PROC_REF(entered))
	RegisterSignal(parent, COMSIG_ATOM_ABSTRACT_EXITED, PROC_REF(exited))
	RegisterSignal(parent, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON, PROC_REF(initialized_on))
	RegisterSignal(parent, COMSIG_ATOM_INTERCEPT_TELEPORTING, PROC_REF(block_teleport))
	//allow catwalks to give the turf the CHASM_STOPPED trait before dropping stuff when the turf is changed.
	//otherwise don't do anything because turfs and areas are initialized before movables.
	if(!mapload)
		addtimer(CALLBACK(src, PROC_REF(drop_stuff)), 0)
	else if(HAS_TRAIT(parent, TRAIT_CHASM_STOPPED)) // The lattice initialized before we could set our signals
		on_chasm_stopped(parent)
	parent.AddComponent(/datum/component/fishing_spot, GLOB.preset_fish_sources[/datum/fish_source/chasm])

/datum/component/chasm/UnregisterFromParent()
	REMOVE_TRAIT(parent, TRAIT_AI_AVOID_TURF, REF(src))
	storage = null

/datum/component/chasm/proc/entered(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	drop_stuff()

/datum/component/chasm/proc/exited(datum/source, atom/movable/exited)
	SIGNAL_HANDLER
	UnregisterSignal(exited, list(COMSIG_MOVETYPE_FLAG_DISABLED, COMSIG_LIVING_SET_BUCKLED, COMSIG_MOVABLE_THROW_LANDED))

/datum/component/chasm/proc/initialized_on(datum/source, atom/movable/movable, mapload)
	SIGNAL_HANDLER
	drop_stuff(movable)

/datum/component/chasm/proc/block_teleport()
	return COMPONENT_INTERCEPT_TELEPORT

/datum/component/chasm/proc/on_chasm_stopped(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXITED, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON))
	for(var/atom/movable/movable as anything in source)
		UnregisterSignal(movable, list(COMSIG_MOVETYPE_FLAG_DISABLED, COMSIG_LIVING_SET_BUCKLED, COMSIG_MOVABLE_THROW_LANDED))

/datum/component/chasm/proc/on_chasm_no_longer_stopped(datum/source)
	SIGNAL_HANDLER
	RegisterSignal(parent, COMSIG_ATOM_ENTERED, PROC_REF(entered))
	RegisterSignal(parent, COMSIG_ATOM_EXITED, PROC_REF(exited))
	RegisterSignal(parent, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON, PROC_REF(initialized_on))
	drop_stuff()

#define CHASM_NOT_DROPPING 0
#define CHASM_DROPPING 1
///Doesn't drop the movable, but registers a few signals to try again if the conditions change.
#define CHASM_REGISTER_SIGNALS 2

/datum/component/chasm/proc/drop_stuff(atom/movable/dropped_thing)
	if(HAS_TRAIT(parent, TRAIT_CHASM_STOPPED))
		return
	var/atom/atom_parent = parent
	var/to_check = dropped_thing ? list(dropped_thing) : atom_parent.contents
	for (var/atom/movable/thing as anything in to_check)
		var/dropping = droppable(thing)
		switch(dropping)
			if(CHASM_DROPPING)
				INVOKE_ASYNC(src, PROC_REF(drop), thing)
			if(CHASM_REGISTER_SIGNALS)
				RegisterSignals(thing, list(COMSIG_MOVETYPE_FLAG_DISABLED, COMSIG_LIVING_SET_BUCKLED, COMSIG_MOVABLE_THROW_LANDED), PROC_REF(drop_stuff), TRUE)

/datum/component/chasm/proc/droppable(atom/movable/dropped_thing)
	var/datum/weakref/falling_ref = WEAKREF(dropped_thing)
	// avoid an infinite loop, but allow falling a large distance
	var/falling_atom = LAZYACCESS(falling_atoms, falling_ref)
	if(falling_atom && falling_atom > 30)
		return CHASM_NOT_DROPPING
	if(is_type_in_typecache(dropped_thing, forbidden_types) || (!isliving(dropped_thing) && !isobj(dropped_thing)))
		return CHASM_NOT_DROPPING
	if(dropped_thing.GetComponent(/datum/component/chasm_ledge_grab))
		return CHASM_NOT_DROPPING // They're hanging from the ledge, not falling.
	if(dropped_thing.throwing || (dropped_thing.movement_type & MOVETYPES_NOT_TOUCHING_GROUND))
		return CHASM_REGISTER_SIGNALS
	for(var/atom/thing_to_check as anything in parent)
		if(HAS_TRAIT(thing_to_check, TRAIT_CHASM_STOPPER))
			return CHASM_NOT_DROPPING

	if(!ismob(dropped_thing))
		return CHASM_DROPPING

	//Flies right over the chasm
	var/mob/victim = dropped_thing
	if(victim.buckled && droppable(victim.buckled) != CHASM_DROPPING)
		return CHASM_REGISTER_SIGNALS
	return CHASM_DROPPING

#undef CHASM_NOT_DROPPING
#undef CHASM_DROPPING
#undef CHASM_REGISTER_SIGNALS

/datum/component/chasm/proc/drop(atom/movable/dropped_thing)
	var/datum/weakref/falling_ref = WEAKREF(dropped_thing)
	//Make sure the item is still there after our sleep
	if(!dropped_thing || !falling_ref?.resolve())
		LAZYREMOVE(falling_atoms, falling_ref)
		return

	LAZYSET(falling_atoms, falling_ref, (falling_atoms[falling_ref] || 0) + 1)
	var/turf/below_turf = target_turf
	var/atom/parent = src.parent

	if(LAZYACCESS(falling_atoms, falling_ref) > 1)
		return // We're already handling this

	if(SEND_SIGNAL(dropped_thing, COMSIG_MOVABLE_CHASM_DROPPED, parent) & COMPONENT_NO_CHASM_DROP)
		LAZYREMOVE(falling_atoms, falling_ref)
		return

	// Free (if possible) and drop all buckled mobs separately, so drivers can escape their doomed vehicle if they're not glued to it
	for(var/mob/living/buckled as anything in dropped_thing.buckled_mobs)
		dropped_thing.unbuckle_mob(buckled)
		drop_stuff(buckled)

	if(below_turf)
		if(HAS_TRAIT(dropped_thing, TRAIT_CHASM_DESTROYED))
			qdel(dropped_thing)
			return

		// send to the turf below
		dropped_thing.visible_message(span_boldwarning("[dropped_thing] falls into [parent]!"), span_userdanger("[fall_message]"))
		below_turf.visible_message(span_boldwarning("[dropped_thing] falls from above!"))
		dropped_thing.forceMove(below_turf)
		if(isliving(dropped_thing))
			var/mob/living/fallen = dropped_thing
			fallen.Paralyze(100)
			fallen.adjust_brute_loss(30)
		LAZYREMOVE(falling_atoms, falling_ref)
		return

	// Bottomless chasms give conscious players one chance to catch the ledge instead of dying instantly.
	// See /datum/component/chasm_ledge_grab below. Chasms with a turf below keep their normal (survivable) fall.
	if(ishuman(dropped_thing))
		var/mob/living/carbon/human/falling_human = dropped_thing
		if(falling_human.client && falling_human.stat == CONSCIOUS && falling_human.AddComponent(/datum/component/chasm_ledge_grab, parent))
			LAZYREMOVE(falling_atoms, falling_ref)
			return

	// send to oblivion

	if (isliving(dropped_thing))
		var/mob/living/falling_mob = dropped_thing
		ADD_TRAIT(falling_mob, TRAIT_NO_TRANSFORM, REF(src))
		falling_mob.Stun(20 SECONDS, ignore_canstun = TRUE)

		if (HAS_MIND_TRAIT(falling_mob, TRAIT_NAIVE))
			falling_mob.do_alert_animation()
			dropped_thing.visible_message(span_boldwarning("[dropped_thing] kicks [dropped_thing.p_their()] legs in the air, as if running in place!"))
			dropped_thing.Shake(1, 0, 2 SECONDS, 0.3 SECONDS)
			sleep(3 SECONDS)

		if (get_turf(falling_mob) != get_turf(parent))
			REMOVE_TRAIT(falling_mob, TRAIT_NO_TRANSFORM, REF(src))
			falling_mob.Paralyze(17 SECONDS, ignore_canstun = TRUE) // Wow nice job
			LAZYREMOVE(falling_atoms, falling_ref)
			return

	dropped_thing.visible_message(span_boldwarning("[dropped_thing] falls into [parent]!"), span_userdanger("[oblivion_message]"))

	var/oldtransform = dropped_thing.transform
	var/oldcolor = dropped_thing.color
	var/oldalpha = dropped_thing.alpha
	var/oldoffset = dropped_thing.pixel_y

	animate(dropped_thing, transform = matrix() - matrix(), alpha = 0, color = rgb(0, 0, 0), time = 10)
	for(var/i in 1 to 5)
		//Make sure the item is still there after our sleep
		if(!dropped_thing || QDELETED(dropped_thing))
			return
		dropped_thing.pixel_y--
		sleep(0.2 SECONDS)

	//Make sure the item is still there after our sleep
	if(!dropped_thing || QDELETED(dropped_thing))
		return

	if(HAS_TRAIT(dropped_thing, TRAIT_CHASM_DESTROYED))
		qdel(dropped_thing)
		return

	if(!storage)
		storage = (locate() in parent) || new(parent)

	if(storage.contains(dropped_thing))
		LAZYREMOVE(falling_atoms, falling_ref)
		return

	dropped_thing.alpha = oldalpha
	dropped_thing.color = oldcolor
	dropped_thing.transform = oldtransform
	dropped_thing.pixel_y = oldoffset

	if(!dropped_thing.forceMove(storage))
		parent.visible_message(span_boldwarning("[parent] spits out [dropped_thing]!"))
		dropped_thing.throw_at(get_edge_target_turf(parent, pick(GLOB.alldirs)), rand(1, 10), rand(1, 10))

	else if(isliving(dropped_thing))
		var/mob/living/fallen_mob = dropped_thing
		REMOVE_TRAIT(fallen_mob, TRAIT_NO_TRANSFORM, REF(src))
		if (fallen_mob.stat != DEAD)
			fallen_mob.investigate_log("has died from falling into a chasm.", INVESTIGATE_DEATHS)
			if(issilicon(fallen_mob))
				//Silicons are held together by hopes and dreams, unfortunately, I'm having a nightmare
				var/mob/living/silicon/robot/fallen_borg = fallen_mob
				fallen_borg.mmi = null
			fallen_mob.death(TRUE)
			fallen_mob.apply_damage(300)

	LAZYREMOVE(falling_atoms, falling_ref)

/**
 * Called when something has left the chasm depths storage.
 * Arguments
 *
 * * source - Chasm object holder.
 * * gone - Item which has just left the chasm contents.
 */
/datum/component/chasm/proc/left_chasm(atom/source, atom/movable/gone)
	SIGNAL_HANDLER
	UnregisterSignal(gone, COMSIG_LIVING_REVIVE)

///Global list needed to let fishermen with a rescue hook fish fallen mobs from any place
GLOBAL_LIST_EMPTY(chasm_fallen_mobs)

/**
 * An abstract object which is basically just a bag that the chasm puts people inside
 */
/obj/effect/abstract/chasm_storage
	name = "chasm depths"
	desc = "The bottom of a hole. You shouldn't be able to interact with this."
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/abstract/chasm_storage/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_SECLUDED_LOCATION, INNATE_TRAIT)

/obj/effect/abstract/chasm_storage/Entered(atom/movable/arrived)
	. = ..()
	if(isliving(arrived))
		RegisterSignal(arrived, COMSIG_LIVING_REVIVE, PROC_REF(on_revive))
		LAZYADD(GLOB.chasm_fallen_mobs[get_chasm_category(loc)], arrived)

/obj/effect/abstract/chasm_storage/Exited(atom/movable/gone)
	. = ..()
	if(isliving(gone))
		UnregisterSignal(gone, COMSIG_LIVING_REVIVE)
		LAZYREMOVE(GLOB.chasm_fallen_mobs[get_chasm_category(loc)], gone)

/obj/effect/abstract/chasm_storage/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	var/old_cat = get_chasm_category(old_turf)
	var/new_cat = get_chasm_category(new_turf)
	var/list/mobs = list()
	for(var/mob/fallen in src)
		mobs += fallen
	LAZYREMOVE(GLOB.chasm_fallen_mobs[old_cat], mobs)
	LAZYADD(GLOB.chasm_fallen_mobs[new_cat], mobs)

/**
 * Returns a key to store, remove and access fallen mobs depending on the z-level.
 * This stops rescuing people from places that are waaaaaaaay too far-fetched.
 */
/proc/get_chasm_category(turf/turf)
	var/z_level = turf?.z
	var/area/area = get_area(turf)
	if(istype(area, /area/shuttle)) //shuttle move between z-levels, so they're a special case.
		return area

	if(is_away_level(z_level))
		return ZTRAIT_AWAY
	if(is_mining_level(z_level))
		return ZTRAIT_MINING
	if(is_station_level(z_level))
		return ZTRAIT_STATION
	if(is_centcom_level(z_level))
		return ZTRAIT_CENTCOM
	if(is_reserved_level(z_level))
		return ZTRAIT_RESERVED

	return ZTRAIT_SPACE_RUINS

#define CHASM_TRAIT "chasm trait"
/**
 * Called if something comes back to life inside the pit. Expected sources are badmins and changelings.
 * Ethereals should take enough damage to be smashed and not revive.
 * Arguments
 * escapee - Lucky guy who just came back to life at the bottom of a hole.
 */
/obj/effect/abstract/chasm_storage/proc/on_revive(mob/living/escapee)
	SIGNAL_HANDLER
	var/turf/turf = get_turf(src)
	if(turf.GetComponent(/datum/component/chasm))
		turf.visible_message(span_boldwarning("After a long climb, [escapee] leaps out of [turf]!"))
	else
		playsound(turf, 'sound/effects/bang.ogg', 50, TRUE)
		turf.visible_message(span_boldwarning("[escapee] busts through [turf], leaping out of the chasm below"))
		turf.ScrapeAway(2, flags = CHANGETURF_INHERIT_AIR)
	ADD_TRAIT(escapee, TRAIT_MOVE_FLYING, CHASM_TRAIT) //Otherwise they instantly fall back in
	escapee.forceMove(turf)
	escapee.throw_at(get_edge_target_turf(turf, pick(GLOB.alldirs)), rand(1, 10), rand(1, 10))
	REMOVE_TRAIT(escapee, TRAIT_MOVE_FLYING, CHASM_TRAIT)
	escapee.Paralyze(20 SECONDS, TRUE)
	UnregisterSignal(escapee, COMSIG_LIVING_REVIVE)

#undef CHASM_TRAIT

/// How long a player needs to climb out of a chasm on their own after catching the ledge.
#define CHASM_LEDGE_SOLO_CLIMB_TIME (3 MINUTES)
/// How long the climb takes once another player is helping the hanging player up.
#define CHASM_LEDGE_HELPED_CLIMB_TIME (30 SECONDS)

/**
 * Chasm ledge grab, ported from the hypothermia event behaviour to normal chasms.
 *
 * When a conscious player falls into a bottomless chasm (one with no turf below),
 * they catch the ledge instead of dying instantly. They then climb out on their own
 * over [CHASM_LEDGE_SOLO_CLIMB_TIME], but the strain breaks one of their legs and
 * 2-3 other (non-leg) bones. If another player uses an empty hand on them, the
 * remaining climb is reduced to [CHASM_LEDGE_HELPED_CLIMB_TIME] and no bones break.
 * Dying while hanging, or losing the ledge, drops them into the chasm as normal.
 */
/datum/component/chasm_ledge_grab
	/// The chasm turf the player is hanging from.
	var/turf/chasm_turf
	/// Timer for finishing the climb, stopped and replaced when help arrives.
	var/timer_id
	/// Has another player started hauling the hanging player up?
	var/helped = FALSE
	/// Set once the grab is resolving (climbing out or falling in), to ignore our own movement signals.
	var/finished = FALSE

/datum/component/chasm_ledge_grab/Initialize(turf/ledge_turf)
	if(!ishuman(parent) || !isturf(ledge_turf))
		return COMPONENT_INCOMPATIBLE
	chasm_turf = ledge_turf
	if(!find_ledge_turf())
		return COMPONENT_INCOMPATIBLE // No solid edge within reach to grab onto.

/datum/component/chasm_ledge_grab/RegisterWithParent()
	var/mob/living/carbon/human/hanging = parent
	ADD_TRAIT(hanging, TRAIT_IMMOBILIZED, REF(src))
	RegisterSignal(hanging, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_attack_hand))
	RegisterSignal(hanging, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(hanging, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(hanging, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	hanging.visible_message(
		span_boldwarning("[hanging] catches the ledge of [chasm_turf] and hangs on for dear life!"),
		span_userdanger("You catch the ledge of the chasm! You're hanging on, but climbing out alone will take a while and wreck your body - call for help!"),
	)
	timer_id = addtimer(CALLBACK(src, PROC_REF(climb_out)), CHASM_LEDGE_SOLO_CLIMB_TIME, TIMER_STOPPABLE)

/datum/component/chasm_ledge_grab/UnregisterFromParent()
	if(timer_id)
		deltimer(timer_id)
		timer_id = null
	if(isliving(parent))
		REMOVE_TRAIT(parent, TRAIT_IMMOBILIZED, REF(src))

/// Returns a random adjacent turf the hanging player could climb out onto, or null if there is none.
/datum/component/chasm_ledge_grab/proc/find_ledge_turf()
	var/list/candidates = list()
	for(var/turf/adjacent as anything in orange(1, chasm_turf))
		if(istype(adjacent, /turf/open/chasm) || adjacent.density)
			continue
		candidates += adjacent
	return length(candidates) ? pick(candidates) : null

/datum/component/chasm_ledge_grab/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("[parent] is hanging from the ledge of a chasm! Use an empty hand on [parent.p_them()] to help [parent.p_them()] up and speed up the climb!")

/// Another player clicked the hanging player with an empty hand: the climb drops to the helped time and breaks no bones.
/datum/component/chasm_ledge_grab/proc/on_attack_hand(atom/source, mob/living/user)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/hanging = parent
	if(helped || !isliving(user) || user == hanging || user.stat != CONSCIOUS)
		return
	helped = TRUE
	deltimer(timer_id)
	timer_id = addtimer(CALLBACK(src, PROC_REF(climb_out)), CHASM_LEDGE_HELPED_CLIMB_TIME, TIMER_STOPPABLE)
	hanging.visible_message(
		span_notice("[user] grabs [hanging]'s arms and starts hauling [hanging.p_them()] out of the chasm!"),
		span_notice("[user] grabs your arms and starts hauling you out of the chasm!"),
	)
	to_chat(user, span_notice("You start hauling [hanging] out of the chasm!"))
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/component/chasm_ledge_grab/proc/on_death()
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(fall_in))

/// If something else moves the hanging player off the chasm (rescue hook, jaunter, adminbus), the grab simply ends.
/datum/component/chasm_ledge_grab/proc/on_moved(atom/movable/source, atom/old_loc)
	SIGNAL_HANDLER
	if(finished)
		return
	if(get_turf(parent) != chasm_turf)
		finished = TRUE
		qdel(src)

/// The climb timer ran out: the player gets out, paying the bone price if they climbed solo.
/datum/component/chasm_ledge_grab/proc/climb_out()
	timer_id = null
	var/mob/living/carbon/human/hanging = parent
	if(QDELETED(hanging))
		qdel(src)
		return
	if(hanging.stat == DEAD)
		fall_in()
		return
	var/turf/ledge_turf = find_ledge_turf()
	if(!ledge_turf)
		fall_in()
		return
	finished = TRUE
	hanging.forceMove(ledge_turf)
	if(!helped)
		break_bones_for_climb(hanging)
	hanging.visible_message(
		span_notice("[hanging] hauls [hanging.p_themselves()] out of the chasm and collapses on solid ground!"),
		span_notice("You haul yourself out of the chasm and collapse on solid ground!"),
	)
	hanging.Paralyze(5 SECONDS)
	qdel(src)

/// Let go and drop into the chasm for real, through the normal chasm component.
/datum/component/chasm_ledge_grab/proc/fall_in()
	if(finished)
		return
	finished = TRUE
	var/mob/living/carbon/human/hanging = parent
	var/datum/component/chasm/chasm_component = chasm_turf?.GetComponent(/datum/component/chasm)
	qdel(src)
	chasm_component?.drop(hanging)

/// Solo climbers wreck themselves hauling their body weight over the ledge: one broken leg, plus 2-3 broken non-leg bones.
/datum/component/chasm_ledge_grab/proc/break_bones_for_climb(mob/living/carbon/human/climber)
	var/list/legs = list()
	var/list/others = list()
	for(var/obj/item/bodypart/limb as anything in climber.get_bodyparts())
		if(limb.body_zone == BODY_ZONE_L_LEG || limb.body_zone == BODY_ZONE_R_LEG)
			legs += limb
		else
			others += limb
	if(length(legs))
		climber.cause_wound_of_type_and_severity(WOUND_BLUNT, pick(legs), WOUND_SEVERITY_CRITICAL)
	if(length(others))
		shuffle_inplace(others)
		for(var/i in 1 to min(rand(2, 3), length(others)))
			climber.cause_wound_of_type_and_severity(WOUND_BLUNT, others[i], WOUND_SEVERITY_SEVERE)
	to_chat(climber, span_userdanger("Your bones crack under the strain as you drag yourself over the ledge!"))

#undef CHASM_LEDGE_SOLO_CLIMB_TIME
#undef CHASM_LEDGE_HELPED_CLIMB_TIME
