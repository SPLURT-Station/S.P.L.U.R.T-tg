/datum/action/innate/vore_mode
	default_button_position = "EAST-4:22,SOUTH+1:7"

/// Rogue Star spontaneous vore helpers (slipvore, stumblevore, vertical nom)
/datum/component/vore/proc/try_slipvore(mob/living/target)
	if(!target || !parent || target == parent)
		return FALSE
	if(!LAZYLEN(vore_bellies))
		return FALSE
	var/obj/vore_belly/B = vore_bellies[1]
	if(!istype(B))
		return FALSE
	target.forceMove(B)
	B.show_fullscreen(target)
	return TRUE

/datum/component/vore/proc/try_stumblevore(mob/living/target)
	return try_slipvore(target)

/datum/component/vore/proc/try_vertical_nom(mob/living/target)
	return try_slipvore(target)
