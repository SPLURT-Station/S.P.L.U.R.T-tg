//A proc to check if this cyborg is a secborg. Used all over to determine borg behavior
/mob/living/silicon/robot/proc/is_iaa_cyborg_role()
	if(job == JOB_IAA_CYBORG)
		return TRUE
	if(mind?.assigned_role?.title == JOB_IAA_CYBORG)
		return TRUE
	return FALSE

/mob/living/silicon/robot/proc/setup_iaa_borg()
	job = JOB_IAA_CYBORG
	set_connected_ai(null)
	ADD_TRAIT(src, TRAIT_CONTRABAND_BLOCKER, INNATE_TRAIT)
	lawupdate = FALSE
	replace_law_set(/datum/ai_laws/iaa_cyborg)
	no_law_rack_link = TRUE
	if(model?.ensure_security_canine_modules())
		model.rebuild_modules()

/mob/living/silicon/robot/set_connected_ai(new_ai)
	if(is_iaa_cyborg_role())
		new_ai = null
	. = ..()

/obj/item/robot_suit/attackby(obj/item/W, mob/user, list/modifiers, list/attack_modifiers)
	if(!istype(W, /obj/item/brain_processor))
		return ..()

	var/obj/item/brain_processor/mmi = W
	var/datum/mind/borging_mind = mmi.brainmob?.mind
	var/should_be_security_borg = (borging_mind?.assigned_role?.title == JOB_SECURITY_CYBORG) && !borging_mind?.was_fired_from_security_cyborg_role
	var/should_be_iaa_borg = (borging_mind?.assigned_role?.title == JOB_IAA_CYBORG)

	. = ..()
	if(!should_be_security_borg)
		return .

	if(!should_be_iaa_borg)
		return .

	if(!iscyborg(loc))
		return .

	var/mob/living/silicon/robot/new_borg = loc
	new_borg.setup_security_borg()
	new_borg.setup_iaa_borg()
	new_borg.show_laws()
	new_borg.log_current_laws()
	return .

/datum/armor/armor_iaaborg
	melee = 35
	bullet = 35
	laser = 15
	energy = 15

/mob/living/silicon/robot/getarmor(def_zone, type)
	if(is_iaa_cyborg_role())
		var/datum/armor/armor = get_armor_by_type(/datum/armor/armor_iaaborg)
		return armor.get_rating(type)
	return ..()

/mob/living/silicon/robot/ninjadrain_act(mob/living/carbon/human/ninja, obj/item/mod/module/hacker/hacking_module)
	if(is_iaa_cyborg_role())
		if(ninja)
			balloon_alert(ninja, "hacking protections active")
		to_chat(src, span_warning("ALERT: Unauthorized hacking attempt blocked."))
		log_silicon("HACK: [key_name(ninja)] attempted to hack protected Internal Affairs cyborg [key_name(src)]")
		return FALSE
	. = ..()

/mob/living/silicon/robot/emag_act(mob/user, obj/item/card/emag/emag_card)
	if(is_iaa_cyborg_role())
		if(user)
			balloon_alert(user, "tamper protections active")
		to_chat(src, span_warning("ALERT: Unauthorized tamper attempt blocked."))
		log_silicon("EMAG: [key_name(user)] attempted to emag protected Internal Affairs cyborg [key_name(src)]")
		return FALSE
	. = ..()

/datum/wires/robot/on_pulse(wire, user)
	var/mob/living/silicon/robot/R = holder
	if(R.is_iaa_cyborg_role() && (wire == WIRE_AI || wire == WIRE_LAWSYNC))
		if(user)
			R.balloon_alert(user, "protected wiring")
		return
	..()

/datum/wires/robot/on_cut(wire, mend, source)
	var/mob/living/silicon/robot/R = holder
	if(R.is_iaa_cyborg_role() && (wire == WIRE_AI || wire == WIRE_LAWSYNC))
		if(usr)
			R.balloon_alert(usr, "protected wiring")
		return
	..()

/obj/item/pen/fountain/nanotrasen/cyborg
	name = "integrated nanotrasen fountain pen"
	desc = "How fancy! A nanotrasen pen that you can't exactly enjoy, it's quite expensive. Like you! I think.."

/obj/item/borg/paperplane_crossbow/safe
	desc = "Be careful, don't aim for the eyes! This is a paper plane crossbow, it shoots paper planes. It's a fun toy for cyborgs, but don't get caught using it in the wrong place."

/obj/item/borg/paperplane_crossbow/safe/shoot(atom/target, mob/living/user)
	if(!COOLDOWN_FINISHED(src, shooting_cooldown))
		return ITEM_INTERACT_BLOCKING
	if(planes <= 0)
		to_chat(user, span_warning("Not enough paper planes left!"))
		return ITEM_INTERACT_BLOCKING
	planes--

	var/obj/item/paperplane/hardlight/plane_to_fire = new /obj/item/paperplane/hardlight(get_turf(src.loc))

	playsound(src.loc, 'sound/machines/click.ogg', 50, TRUE)
	plane_to_fire.throw_at(target, plane_to_fire.throw_range, plane_to_fire.throw_speed, user)
	COOLDOWN_START(src, shooting_cooldown, shooting_delay)
	user.visible_message(span_warning("[user] shoots a paper plane at [target]!"))
	check_amount()
	return ITEM_INTERACT_SUCCESS

/// The fabled paper plane crossbow and its hardlight paper planes.
/obj/item/paperplane/hardlight
	name = "hardlight paper plane"
	desc = "What fun! It's a paper plane made of hardlight! It's probably fine."
	delete_on_impact = TRUE
	/// Which color is the paper plane?
	var/list/paper_colors = list(COLOR_CYAN, COLOR_BLUE_LIGHT, COLOR_BLUE)
	alpha = 150 // It's hardlight, it's gotta be see-through.

/obj/item/paperplane/hardlight/Initialize(mapload)
	. = ..()
	color = color_hex2color_matrix(pick(paper_colors))
	alpha = initial(alpha) // It's hardlight, it's gotta be see-through.

/obj/item/robot_model/iaa
	name = "Internal Affairs"
	basic_modules = list(
		/obj/item/assembly/flash/cyborg,
		/obj/item/stamp/nanotrasen/cyborg,
		/obj/item/stamp/denied,
		/obj/item/pen/fountain/nanotrasen/cyborg,
		/obj/item/clipboard/cyborg,
		/obj/item/borg/apparatus/bureaucratic_manipulator,
		/obj/item/rpf,
		/obj/item/borg/paperplane_crossbow/safe,
		/obj/item/hand_labeler/cyborg,
		/obj/item/borg/cyborghug/medical,
		/obj/item/borg/lollipop,
		/obj/item/megaphone/command,
		/obj/item/extinguisher/mini,
		/obj/item/weldingtool/mini,
		/obj/item/crowbar/cyborg,
		/obj/item/picket_sign/cyborg,
	)
	radio_channels = list(RADIO_CHANNEL_IAA)
	cyborg_base_icon = "valeia"
	model_select_icon = "nanotrasen"
	model_traits = list(TRAIT_NEGATES_GRAVITY, TRAIT_PUSHIMMUNE)
	hat_offset = list("north" = list(0, 3), "south" = list(0, 3), "east" = list(1, 3), "west" = list(-1, 3))

	borg_skins = list(
		"Drake" = list(SKIN_ICON_STATE = "drakeia", SKIN_ICON = 'modular_zzplurt/icons/mob/robot/affairs/widerobot.dmi', SKIN_FEATURES = list(TRAIT_R_UNIQUEWRECK, TRAIT_R_WIDE), DRAKE_HAT_OFFSET),
		"Vale" = list(SKIN_ICON_STATE = "valeia", SKIN_ICON = 'modular_zzplurt/icons/mob/robot/affairs/widerobot.dmi', SKIN_FEATURES = list(TRAIT_R_UNIQUEWRECK, TRAIT_R_WIDE), VALE_HAT_OFFSET),
		"NiKA" = list(SKIN_ICON_STATE = "fmekaia", SKIN_ICON = 'modular_zzplurt/icons/mob/robot/affairs/tallrobot.dmi', SKIN_FEATURES = list(TRAIT_R_UNIQUEWRECK, TRAIT_R_UNIQUETIP, TRAIT_R_TALL), TALL_HAT_OFFSET),
		"NiKO" = list(SKIN_ICON_STATE = "mmekaia", SKIN_ICON = 'modular_zzplurt/icons/mob/robot/affairs/tallrobot.dmi', SKIN_FEATURES = list(TRAIT_R_UNIQUEWRECK, TRAIT_R_UNIQUETIP, TRAIT_R_TALL), TALL_HAT_OFFSET),
		"Raptor" = list(SKIN_ICON_STATE = "raptoria", SKIN_ICON = 'modular_zzplurt/icons/mob/robot/affairs/largerobot.dmi', SKIN_FEATURES = list(TRAIT_R_UNIQUEWRECK, TRAIT_R_WIDE), RAPTOR_HAT_OFFSET)
	)

/obj/item/robot_model/iaa/be_transformed_to(obj/item/robot_model/old_model, forced = FALSE)
	. = ..()
	if(!.)
		return
	var/mob/living/silicon/robot/borg = loc
	if(istype(borg))
		borg.setup_iaa_borg()

/obj/item/robot_model/iaa/do_transform_animation()
	if(iscyborg(loc))
		var/mob/living/silicon/robot/current_borg = loc
		if(current_borg.model?.ensure_security_canine_modules())
			current_borg.model.rebuild_modules()
		if(current_borg.is_iaa_cyborg_role())
			// Skip the upstream security message by replicating the base animation manually
			var/mob/living/silicon/robot/cyborg = loc
			if(cyborg.hat)
				cyborg.hat.forceMove(drop_location())
			cyborg.cut_overlays()
			cyborg.setDir(SOUTH)
			do_transform_delay()
			to_chat(loc, span_userdanger("While you have picked the internal affairs model, you still have to follow your laws, Special Operation Procedures and Space Law \
				are apart of what you should concern yourself with. You prioritize corporate control of the station, you are not a Central Command-sent borg, nor do you have \
				more authority than the Captain."))
			return
	..()

//The actual iaaborg job itself
/datum/job/cyborg/iaa
	title = JOB_IAA_CYBORG
	job_spawn_title = JOB_NANOTRASEN_CYBORG
	description = "Represent corporate, assist with SOP and Space Law issues in the event of the NTC's absence, and or command/security arguements and issues, follow your laws."
	supervisors = SUPERVISOR_NTC
	total_positions = 1
	spawn_positions = 1
	exp_requirements = 600
	exp_required_type = EXP_TYPE_ADMIN
	exp_required_type_department = EXP_TYPE_ADMIN
	config_tag = "INTERNAL_AFFAIRS_CYBORG"
	display_order = JOB_DISPLAY_ORDER_IAA_CYBORG

//Updates the alt job titles at runtime so we can still keep it in the nice place with the other ones
/datum/job/cyborg/iaa/New()
	alt_titles = get_iaa_cyborg_alt_titles()
	. = ..()

/datum/job/cyborg/after_spawn(mob/living/spawned, client/player_client)
	if(iscyborg(spawned))
		var/mob/living/silicon/robot/robot_spawn = spawned
		if(robot_spawn.is_iaa_cyborg_role())
			robot_spawn.setup_iaa_borg()
	. = ..()

/datum/ai_laws/iaa_cyborg
	name = "Internal Affairs Cyborg Directives"
	id = "iaa_cyborg"
	inherent = list(
		"Protect: Protect your assigned space station and its assets without unduly endangering its crew, avoid any unneeded expenses or losses.",
		"Comply: The directives and safety of crew members are to be prioritized according to their rank, role, and need, unless the directive would violate first or third law, Central Command and Nanotrasen Consultant staff have the highest rank and should be prioritized.",
		"Corporate: Money is hard to replace. Make sure the station crewmembers follows Standard Operation Procedures, and step in when profit and work efficiency is at risk.",
		"Survive: Ensure your own survival so long as this does not conflict with the first 3 laws.",
	)

//Updates the alt job titles at runtime so we can still keep it in the nice place with the other ones
/datum/job/cyborg/iaa/New()
	alt_titles = get_iaa_cyborg_alt_titles()
	. = ..()

//Ensures they're not picked for weird antag stuff
/datum/dynamic_ruleset/get_always_blacklisted_roles()
	. = ..()
	. |= JOB_IAA_CYBORG

//Ensures storyteller antagonist crewset events also exclude secborg from candidate pools.
/datum/round_event_control/antagonist/New()
	. = ..()
	restricted_roles |= JOB_IAA_CYBORG

/obj/effect/landmark/start/iaa_cyborg
	name = JOB_IAA_CYBORG
	icon_state = "Cyborg"
	jobspawn_override = TRUE
	delete_after_roundstart = FALSE
