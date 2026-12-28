// SPLURT MODULAR EDIT START - Chomp/Vorestation port
/// A single-occupant egg laid by an Egg-mode vore belly. Simplified port of
/// Vorestation's /obj/item/storage/vore_egg (and the egg handling in Chomp's
/// put_in_egg), trimmed down so it doesn't require a holder/resize module:
/// the occupant is simply moved into the egg and pops back out when hatched.
///
/// Hatching: attack the egg with anything in hand and hold still for a moment.
/obj/item/storage/vore_egg
	name = "egg"
	desc = "It's an egg; it's smooth to the touch."
	icon = 'icons/obj/food/egg.dmi'
	icon_state = "egg"
	inhand_icon_state = "egg"
	w_class = WEIGHT_CLASS_SMALL
	/// The mob being gestated inside this egg
	var/mob/living/occupant
	/// Custom name given by the belly that laid this egg
	var/egg_name

/obj/item/storage/vore_egg/Initialize(mapload)
	. = ..()
	if(egg_name)
		name = egg_name

/obj/item/storage/vore_egg/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(!ismob(arrived) || occupant)
		return
	occupant = arrived
	desc = initial(desc) + " You can feel something moving inside."

/obj/item/storage/vore_egg/Exited(atom/movable/gone, direction)
	. = ..()
	if(occupant == gone)
		occupant = null
		desc = initial(desc)

/// Makes sure an egg that gets deleted doesn't take its occupant with it
/obj/item/storage/vore_egg/Destroy(force)
	if(occupant)
		occupant.forceMove(drop_location())
		occupant.reset_perspective()
		occupant = null
	return ..()

/obj/item/storage/vore_egg/attackby(obj/item/W, mob/living/user, params)
	. = ..()
	if(. || !occupant)
		return
	// Cracking it open with basically anything
	visible_message(span_warning("[src] begins to shake as something pushes out from within!"))
	if(do_after(user, EGG_HATCH_TIME, target = src))
		hatch(user)

/// Releases the egg's occupant back onto the ground
/obj/item/storage/vore_egg/proc/hatch(mob/living/user)
	if(!occupant)
		return
	var/mob/living/M = occupant
	occupant = null
	desc = initial(desc)

	M.forceMove(drop_location())
	M.reset_perspective()
	M.visible_message(span_notice("[M] breaks out of [src]!"))
	if(istype(user))
		to_chat(user, span_notice("You crack open [src], releasing [M]!"))
// SPLURT MODULAR EDIT END