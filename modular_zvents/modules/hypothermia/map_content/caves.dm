#define SNEAK_POD_SEE_THROUGH_MAP "sneak_pod_3x3"

GLOBAL_LIST_EMPTY(sneak_pod_list)
#define TRAIT_CREVICE_CRAWLER "crevice_crawler"

/obj/structure/sneak_pod
	name = "narrow crevice"
	desc = "A tight gap in the frozen rock, barely enough to squeeze through by crawling or going sideways. Movement requires careful maneuvering."
	// icon = 'icons/obj/structures.dmi'
	icon_state = "crevice"
	density = TRUE
	opacity = TRUE

	anchored = TRUE
	max_integrity = 200
	armor_type = /datum/armor/none
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

	// List of mobs currently crawling inside
	var/list/crawlers = list()
	// Maximum number of small mobs
	var/max_crawlers = 3
	// Associative list: mob → list(x, y, transform)
	var/list/crawler_pixel_offsets = list()
	var/datum/component/seethrough/filtered/seethrough

/obj/structure/sneak_pod/Initialize(mapload)
	. = ..()
	// Seethrough now takes a map key, so register our 3x3 centred shape once
	if(!GLOB.see_through_maps[SNEAK_POD_SEE_THROUGH_MAP])
		GLOB.see_through_maps[SNEAK_POD_SEE_THROUGH_MAP] = list(
			list(-1, 1, 0), list(0, 1, 0), list(1, 1, 0),
			list(-1, 0, 0), list(0, 0, 0), list(1, 0, 0),
			list(-1, -1, 0), list(0, -1, 0), list(1, -1, 0)
		)
	seethrough = AddComponent(__IMPLIED_TYPE__, SNEAK_POD_SEE_THROUGH_MAP)
	GLOB.sneak_pod_list += src
	var/static/list/loc_connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/structure/sneak_pod/Destroy()
	GLOB.sneak_pod_list -= src
	for(var/mob/living/C in crawlers)
		end_crawl(C, forced = TRUE)
	return ..()

/obj/structure/sneak_pod/mouse_drop_receive(mob/living/M, mob/user, params)
	if(M != user || !M.Adjacent(src))
		return
	if(!M.resting)
		M.set_resting(TRUE)
	if(can_crawl_into(M, src))
		M.Move(loc, get_dir(M, src))

/obj/structure/sneak_pod/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(. || !isliving(mover))
		return
	return can_crawl_into(mover, src, silent = TRUE)

/obj/structure/sneak_pod/proc/on_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	// Crevice to crevice moves are handed over in on_crawler_moved
	if(isliving(arrived) && !HAS_TRAIT(arrived, TRAIT_CREVICE_CRAWLER))
		begin_crawl(arrived)

/obj/structure/sneak_pod/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(tool.tool_behaviour != TOOL_MINING)
		return ..()
	balloon_alert(user, "digging out...")
	if(!tool.use_tool(src, user, 25 SECONDS, volume = 50))
		return ITEM_INTERACT_BLOCKING
	user.visible_message(span_notice("[user] widens [src] into a passage."), span_notice("You dig [src] out into a proper passage."))
	playsound(src, 'sound/effects/break_stone.ogg', 50, TRUE)
	qdel(src)
	return ITEM_INTERACT_SUCCESS

/obj/structure/sneak_pod/proc/register_to_crawler(mob/living/crawler)
	RegisterSignal(crawler, COMSIG_MOVABLE_MOVED, PROC_REF(on_crawler_moved))
	RegisterSignal(crawler, COMSIG_QDELETING, PROC_REF(on_crawler_qdel))
	RegisterSignal(crawler, COMSIG_LIVING_DEATH, PROC_REF(on_crawler_death))
	RegisterSignal(crawler, COMSIG_LIVING_RESTING, PROC_REF(on_crawler_rest_change))

	for(var/obj/structure/sneak_pod/sneaky as anything in GLOB.sneak_pod_list)
		sneaky.seethrough.add_valid_target(crawler)

/obj/structure/sneak_pod/proc/unregister_from_crawler(mob/living/crawler)
	UnregisterSignal(crawler, list(
		COMSIG_MOVABLE_MOVED,
		COMSIG_QDELETING,
		COMSIG_LIVING_DEATH,
		COMSIG_LIVING_RESTING
	))
	for(var/obj/structure/sneak_pod/sneaky as anything in GLOB.sneak_pod_list)
		sneaky.seethrough.remove_valid_target(crawler)

/obj/structure/sneak_pod/proc/begin_crawl(mob/living/crawler, silent = FALSE)
	if(crawler in crawlers)
		return
	crawlers += crawler
	crawler.pass_flags |= PASSMOB | PASSTABLE
	crawler.add_traits(list(TRAIT_FLOORED, TRAIT_CREVICE_CRAWLER), REF(src))
	crawler.add_movespeed_modifier(/datum/movespeed_modifier/crevice_crawl)
	register_to_crawler(crawler)
	if(!silent)
		balloon_alert(crawler, "You squeeze into the crevice, crawling forward...")


/obj/structure/sneak_pod/proc/end_crawl(mob/living/crawler, forced = FALSE)
	if(!(crawler in crawlers))
		return
	crawlers -= crawler
	unregister_from_crawler(crawler)
	crawler.pass_flags &= ~(PASSMOB | PASSTABLE)
	crawler.remove_traits(list(TRAIT_FLOORED, TRAIT_CREVICE_CRAWLER), REF(src))
	crawler.remove_movespeed_modifier(/datum/movespeed_modifier/crevice_crawl)
	if(!forced)
		balloon_alert(crawler, "You climb out of the crevice.")


/obj/structure/sneak_pod/Bumped(atom/movable/bumped_atom)
	. = ..()
	if(isliving(bumped_atom) && !HAS_TRAIT(bumped_atom, TRAIT_CREVICE_CRAWLER))
		can_crawl_into(bumped_atom, src) // only here for the feedback balloon

/obj/structure/sneak_pod/proc/can_crawl_into(mob/living/C, atom/newloc, silent = FALSE)
	var/obj/structure/sneak_pod/next_pod
	if(!istype(newloc, /obj/structure/sneak_pod))
		next_pod = locate() in newloc
	else
		next_pod = newloc

	if(!next_pod)
		return FALSE
	if(IS_UNCONSCIOUS_OR_CRIT(C))
		return
	if(HAS_TRAIT(C, TRAIT_GIANT))
		if(!silent)
			C.balloon_alert(C, "I'm too big!")
		return
	var/body_size = 1
	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		body_size = H.dna.features["body_size"] || 1
	if(body_size >= 1)
		for(var/mob/living/other in next_pod.crawlers)
			var/other_size = 1
			if(ishuman(other))
				var/mob/living/carbon/human/OH = other
				other_size = OH.dna.features["body_size"] || 1
			if(other_size >= 1 && other != C)
				if(!silent)
					balloon_alert(C, "The next crevice is too crowded!")
				return FALSE
	if(length(next_pod.crawlers) >= next_pod.max_crawlers && !(C in next_pod.crawlers))
		if(!silent)
			balloon_alert(C, "The crevice is full!")
		return FALSE
	if(!C.resting)
		if(!silent)
			balloon_alert(C, "You need to lie down!")
		return FALSE
	return TRUE

/obj/structure/sneak_pod/proc/on_crawler_moved(datum/source, atom/oldloc, dir, forced)
	SIGNAL_HANDLER
	var/mob/living/C = source
	if(!(C in crawlers))
		return
	var/obj/structure/sneak_pod/next_pod = locate() in C.loc
	if(next_pod == src)
		return
	end_crawl(C, !!next_pod)
	next_pod?.begin_crawl(C, TRUE)

/obj/structure/sneak_pod/proc/on_crawler_qdel(datum/source)
	SIGNAL_HANDLER
	end_crawl(source, TRUE)

/obj/structure/sneak_pod/proc/on_crawler_death(datum/source)
	SIGNAL_HANDLER
	end_crawl(source, TRUE)

/obj/structure/sneak_pod/proc/on_crawler_rest_change(datum/source, resting)
	SIGNAL_HANDLER
	var/mob/living/C = source
	if(!resting && (C in crawlers))
		balloon_alert(C, "You can't stand up here!")
		C.set_resting(TRUE, TRUE, TRUE)

/obj/structure/sneak_pod/proc/is_still_crawling(mob/living/C)
	return (C in crawlers && C.resting)

#undef TRAIT_CREVICE_CRAWLER

/// On top of the normal crawling slowdown
/datum/movespeed_modifier/crevice_crawl
	multiplicative_slowdown = 3
	flags = IGNORE_NOSLOW

/obj/structure/sneak_pod/iced
	name = "iced-over crevice"
	icon = 'modular_zvents/icons/structures/crevice.dmi'
	icon_state = "iced"

/obj/structure/sneak_pod/iced/enterence
	name = "iced-over crevice"
	icon = 'modular_zvents/icons/structures/crevice.dmi'
	icon_state = "iced_enterence"

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/sneak_pod/iced/enterence, 27)

/obj/structure/sneak_pod/rock
	name = "rocky crevice"
	icon = 'modular_zvents/icons/structures/crevice.dmi'
	icon_state = "rock"

/obj/structure/sneak_pod/rock/enterence
	icon = 'modular_zvents/icons/structures/crevice.dmi'
	icon_state = "rock_enterence"

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/sneak_pod/rock/enterence, 27)

#undef SNEAK_POD_SEE_THROUGH_MAP
