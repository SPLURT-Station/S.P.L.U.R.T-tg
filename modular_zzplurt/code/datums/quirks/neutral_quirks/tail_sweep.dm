/// Maximum amount of items that tail sweep can affect at once
#define TAILSWEEP_MAX_OBJECTS 4

/// The amount of seconds between being able to tail sweep again- in seconds
#define TAILSWEEP_DELAY 20

/// % chance out of 100 that a tail sweep will occur when turning
#define TAILSWEEP_CHANCE 25

/// % chance out of 100 that a swept item is physically knocked off the table instead of only spinning in place
#define TAILSWEEP_THROW_CHANCE 10

/// Duration of a single 360-degree visual spin when an item is brushed by a tail
#define TAILSWEEP_SPIN_SPEED (0.5 SECONDS)

/datum/quirk/tail_sweep
	name = "Clumsy Tail"
	desc = "For as long as you can remember, you've had a habit of brushing your tail across tables when turning, spinning items in place and occasionally knocking one off."
	value = 0
	gain_text = span_notice("You feel an urge to sweep things across tables with your tail.")
	lose_text = span_notice("You feel less inclined to sweep things across tables with your tail.")
	medical_record_text = "Patient has a habit of clumsily brushing their tail across tables when turning."
	icon = FA_ICON_ARROWS_H
	COOLDOWN_DECLARE(swipe_cooldown)

/datum/quirk/tail_sweep/add(client/client_source)
	RegisterSignal(quirk_holder, COMSIG_ATOM_POST_DIR_CHANGE, PROC_REF(on_dir_change))

/datum/quirk/tail_sweep/remove()
	UnregisterSignal(quirk_holder, COMSIG_ATOM_POST_DIR_CHANGE)

/datum/quirk/tail_sweep/proc/on_dir_change(mob/living/carbon/affected_mob, old_dir, new_dir)
	SIGNAL_HANDLER
	if(affected_mob.stat == DEAD)
		return
	if(old_dir == new_dir)
		return
	if(affected_mob.resting)
		return
	var/obj/item/organ/tail/tail = affected_mob.get_organ_slot(ORGAN_SLOT_EXTERNAL_TAIL)
	if(isnull(tail))
		return
	if(!prob(TAILSWEEP_CHANCE))
		return
	if(!COOLDOWN_FINISHED(src, swipe_cooldown))
		return
	var/turf/pos_to_check = get_step(affected_mob, REVERSE_DIR(affected_mob.dir))
	var/obj/structure/table/tabled = locate(/obj/structure/table, pos_to_check)
	if(isnull(tabled))
		return
	// And one final check, to stop it from triggering through windoors and railings.
	if(!affected_mob.Adjacent(pos_to_check))
		return

	var/list/items_to_move = list()
	for(var/obj/item/possible_move in pos_to_check.contents)
		if(possible_move.anchored)
			continue
		items_to_move += possible_move

	// Nothing to move? No problem. Shouldn't bother.
	if(!length(items_to_move))
		return

	var/knocked_off = FALSE
	for(var/i in 1 to TAILSWEEP_MAX_OBJECTS)
		if(!length(items_to_move))
			break
		var/obj/item/sweeped = pick_n_take(items_to_move)
		if(prob(TAILSWEEP_THROW_CHANCE))
			sweeped.throw_at(get_ranged_target_turf(sweeped, pick(GLOB.cardinals - new_dir), range = 1), range = 1, speed = 1)
			knocked_off = TRUE
		else
			sweeped.SpinAnimation(speed = TAILSWEEP_SPIN_SPEED, loops = 1, clockwise = prob(50))

	playsound(pos_to_check, SFX_RUSTLE, 50, TRUE, -5)
	if(knocked_off)
		affected_mob.visible_message(span_danger("[affected_mob] turns, sweeping their tail across \the [tabled]!"), span_notice("You turn, sweeping your tail across \the [tabled]."))
	else
		affected_mob.visible_message(span_notice("[affected_mob] turns, brushing their tail across \the [tabled] and spinning items in place."), span_notice("You turn, brushing your tail across \the [tabled]."))

	COOLDOWN_START(src, swipe_cooldown, TAILSWEEP_DELAY SECONDS)

#undef TAILSWEEP_MAX_OBJECTS
#undef TAILSWEEP_DELAY
#undef TAILSWEEP_CHANCE
#undef TAILSWEEP_THROW_CHANCE
#undef TAILSWEEP_SPIN_SPEED
