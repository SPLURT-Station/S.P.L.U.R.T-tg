#define HYPOTHERMIA_TITLE_SCREEN 'modular_zvents/icons/lobby/hypothermia.png'

/datum/award/achievement/safe_landing
	name = "Soft Landing"
	desc = "You survived the shipwreck. Maybe you should have taken the interlink shuttle this time?"
	database_id = "evt_hypothermia_safelanding"

/datum/award/achievement/very_safe_landing
	name = "A Truly Soft Landing"
	desc = "You survived the shipwreck without a single scratch — a true miracle!"
	database_id = "evt_hypothermia_safelanding_sup"

/datum/award/achievement/petrov_kill
	name = "One Last Favor"
	desc = "You defeated the chief engineer and got the key to salvation. Great work!"
	database_id = "evt_hypothermia_petrov_kill"

/datum/award/achievement/laststand
	name = "The Town Must Survive"
	desc = "A big storm is coming — the town must survive!"
	database_id = "evt_hypothermia_c150fp"

/datum/award/achievement/safe_launch
	name = "Let's Go!"
	desc = "You escaped on the Buran shuttle — it finally took off!"
	database_id = "evt_hypothermia_escape"


/datum/full_round_event/hypothermia
	name = "Hypothermia"
	short_desc = "You and your crew have crashed on this frozen planet. \
				You're cut off from communication and left to your own devices. \
				But that's not your biggest problem. Beware the freezing cold and the locals."
	extended_desc = ""
	round_start_massage = "Survive to the end."
	disable_dynamic = TRUE
	lock_respawn = TRUE
	only_related_observe = FALSE
	delay_round_start = TRUE
	supressed_subsystems = list(
	)
	disable_ai = TRUE
	disable_synthetics = TRUE
	custom_spawn_text = TRUE

	var/planet_tempeture

	var/datum/weather/planet_weather

	var/endgame = FALSE

ADMIN_VERB(setup_hypothermia_event, R_DEBUG|R_FUN, "setup hypothermia event", "Sets up the hypothermia event datum for the current round, changing the lobby menu and hooks into roundstart to spawn players into the hypothermia spawn points with the intro", ADMIN_CATEGORY_EVENTS)
	SSround_events.set_active_event(/datum/full_round_event/hypothermia)
	message_admins("[key_name_admin(user)] has setup the Hypothermia event for this round.")

/datum/full_round_event/hypothermia/lobby_loaded(mob/user)
	update_lobby_screen()
	RegisterSignal(SSdcs, COMSIG_GLOBAL_PLAYER_SETUP_FINISHED, PROC_REF(on_player_spawn))
	SSgamemode.halt_storyteller(user)
	CONFIG_SET(flag/allow_random_events, 0)

/datum/full_round_event/hypothermia/proc/update_lobby_screen()
	SStitle.change_title_screen(HYPOTHERMIA_TITLE_SCREEN)

/datum/full_round_event/hypothermia/roundstart(init_time)
	setup_weather()
	SSweather.eligible_zlevels = list()

/datum/full_round_event/hypothermia/proc/on_player_spawn(dcs, mob/living/new_player_living)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(hypothermia_setup), new_player_living)

/datum/full_round_event/hypothermia/proc/hypothermia_setup(mob/living/victim)
	intro_sequence(victim)

/datum/full_round_event/hypothermia/proc/intro_sequence(mob/living/victim)
	// Wait out the intro tucked away over their own landing spot, 80 mobs on one tile lags every client
	var/turf/landing = pick_landing(victim)
	var/obj/effect/abstract/holder
	if(landing)
		holder = new(landing)
		victim.forceMove(holder)
	else
		victim.move_to_error_room()
	victim.overlay_fullscreen("crash_blackout", /atom/movable/screen/fullscreen/flash/black)
	victim.AddComponent(/datum/component/hypothermia)
	victim.Stun(38 SECONDS)
	// Until they hit the ground: no talking, emoting, moving or using anything
	victim.add_traits(HYPOTHERMIA_INTRO_LOCK, HYPOTHERMIA_INTRO_TRAIT)
	RegisterSignal(victim, COMSIG_MOB_PRE_EMOTED, PROC_REF(block_intro_emote))

	victim.dispatch_personal_announcement("WARNING! CRITICAL HULL DEPRESSURIZATION DETECTED! EMERGENCY LANDING IN 45 SECONDS! BRACE FOR IMPACT!", 'sound/announcer/intern/meteors.ogg')
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, "30 SECONDS TO IMPACT! EVERYONE TAKE YOUR CRASH SEATS!", 'sound/effects/explosion/explosion_distant.ogg', 60), 10 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, null, 'sound/effects/explosion/explosionfar.ogg'), 16 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, "20 SECONDS LEFT! BRACE FOR IMPACT!"), 20 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, null, 'sound/effects/explosion/explosionfar.ogg'), 23 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, "10 SECONDS... BRACE! BRACE! BRACE!", 'sound/effects/alert.ogg', 70, 1), 28 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, null, 'sound/effects/explosion/explosion_distant.ogg'), 31 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, "5 SECONDS...", 'sound/effects/explosion/explosion_distant.ogg', 80), 34 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(teleport_to_crashsite), victim, holder), 34 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(intro_beat), victim, "Impact confirmed. All primary systems offline. External temperature: -15°C and dropping fast.", 'sound/effects/explosion/explosion_distant.ogg', 85), 43 SECONDS)

/// TRAIT_EMOTEMUTE doesn't stop emotes on this codebase, the pre-emote signal does
/datum/full_round_event/hypothermia/proc/block_intro_emote(datum/source)
	SIGNAL_HANDLER
	return COMPONENT_CANT_EMOTE

/datum/full_round_event/hypothermia/proc/intro_beat(mob/living/victim, message, sound, volume = 50, rumble = 0)
	if(QDELETED(victim))
		return
	if(message)
		victim.dispatch_personal_announcement(message, sound || 'sound/effects/alert.ogg', volume)
	else if(sound)
		SEND_SOUND(victim, sound)
	if(rumble)
		shake_camera(victim, 10, rumble)

/// Landing turf around the least used start landmark, so a full server gets spread over the crash sites
/datum/full_round_event/hypothermia/proc/pick_landing(mob/living/victim)
	// Start landmarks are deleted after roundstart, so remember where they were for late arrivals
	var/list/counts = blackboard["landings"]
	var/list/jobs = blackboard["landing_jobs"]
	if(!counts)
		counts = blackboard["landings"] = list()
		jobs = blackboard["landing_jobs"] = list()
		for(var/obj/effect/landmark/start/site as anything in GLOB.start_landmarks_list)
			var/turf/site_turf = get_turf(site)
			if(!site_turf)
				continue
			counts[site_turf] = 0
			jobs[site_turf] = site.name
		// Nobody readied up and the landmarks are already gone, use the arrival points
		if(!length(counts))
			for(var/atom/tracker as anything in SSjob.latejoin_trackers)
				counts[get_turf(tracker)] = 0
	var/job = victim.mind?.assigned_role?.title
	var/turf/best
	for(var/turf/option as anything in shuffle(counts))
		// Emptiest site first, their own job's site when there's a tie
		if(!best || counts[option] < counts[best] || (counts[option] == counts[best] && jobs[option] == job && jobs[best] != job))
			best = option
	if(!best)
		blackboard -= "landings"
		return null
	counts[best]++
	var/list/spots = list()
	for(var/turf/open/spot in RANGE_TURFS(HYPOTHERMIA_LANDING_SPREAD, best))
		if(spot.loc == best.loc && !ischasm(spot) && !spot.is_blocked_turf(exclude_mobs = TRUE))
			spots += spot
	return length(spots) ? pick(spots) : best

/datum/full_round_event/hypothermia/proc/teleport_to_crashsite(mob/living/victim, obj/effect/abstract/holder)
	if(QDELETED(victim))
		qdel(holder)
		return
	// Anyone who isn't in their holder any more gets the failure path, the holder is empty then
	var/turf/spawnpoint = (holder && victim.loc == holder) ? get_turf(holder) : null
	if(!spawnpoint)
		qdel(holder)
		message_admins("[victim] could not find a job based spawn point, please help [ADMIN_FLW(victim)]")
		to_chat(victim, span_userdanger("ERROR: No valid spawn point found for you, something really fucked up. Contact an admin."))
		victim.clear_fullscreen("crash_blackout", animated = 1 SECONDS)
		victim.remove_traits(HYPOTHERMIA_INTRO_LOCK, HYPOTHERMIA_INTRO_TRAIT)
		UnregisterSignal(victim, COMSIG_MOB_PRE_EMOTED)
		// apology cookie, have fun i guess
		podspawn(
			list(
				"target" = get_turf(victim),
				"style" = /datum/pod_style/advanced,
				"spawn" = pick(subtypesof(/obj/item/food/cookie)),
			)
		)
		return
	var/landing_offset_y = victim.pixel_y
	victim.forceMove(spawnpoint)
	qdel(holder)
	victim.Knockdown(4 SECONDS)
	// Hang above the crash site while the blackout lifts, then drop, so the whole fall is on screen
	victim.pixel_y = landing_offset_y + 200
	victim.clear_fullscreen("crash_blackout", animated = 0.5 SECONDS)
	animate(victim, pixel_y = landing_offset_y + 200, time = 0.5 SECONDS)
	animate(pixel_y = landing_offset_y, time = 3 SECONDS, easing = QUAD_EASING | EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(crash_landing), victim), 3.5 SECONDS)

/datum/full_round_event/hypothermia/proc/crash_landing(mob/living/victim)
	if(QDELETED(victim))
		return
	victim.remove_traits(HYPOTHERMIA_INTRO_LOCK, HYPOTHERMIA_INTRO_TRAIT)
	UnregisterSignal(victim, COMSIG_MOB_PRE_EMOTED)
	victim.playsound_local(victim, 'sound/effects/explosion/explosioncreak1.ogg', 100)
	shake_camera(victim, 15, 2)
	victim.throw_at(get_step(victim, pick(GLOB.alldirs)), rand(1, 3), 2)
	cause_crash_injury(victim)
	setup_hypothermia_fluff(victim)
	victim.client?.show_spawn_text_overlay(custom_text = {"
		[victim.name] - [victim.mind?.assigned_role?.title || "Unknown"]
		Uncharted ice world
		[get_area_name(victim, format_text = TRUE) || "Unknown Location"]
		[server_timestamp(format = "YYYY-MM-DD hh:mm:ss", ic_time = TRUE)] - No signal
	"})

/datum/full_round_event/hypothermia/proc/cause_crash_injury(mob/living/victim)
	set waitfor = FALSE
	victim.Knockdown(10 SECONDS)
	victim.Stun(5 SECONDS)
	to_chat(victim, span_userdanger("IMPACT! THE SHIP SLAMS INTO THE ICE! YOU ARE VIOLENTLY THROWN THROUGH THE WRECKAGE!"))
	var/injured = FALSE

	if(prob(40))
		injured = TRUE
		var/obj/item/bodypart/limb = victim.get_bodypart(pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		if(limb)
			limb.receive_damage(brute = rand(15, 25), wound_bonus = 20)
			to_chat(victim, span_userdanger("Your [limb.name] SMASHES against the twisted steel!"))

	if(prob(40))
		injured = TRUE
		var/obj/item/bodypart/chest = victim.get_bodypart(BODY_ZONE_CHEST)
		if(chest)
			chest.receive_damage(brute = rand(15, 25), burn = rand(15, 25))
			to_chat(victim, span_userdanger("Your ribs are CRUSHED inward — every breath becomes agony!"))

	if(prob(40))
		injured = TRUE
		var/obj/item/bodypart/head = victim.get_bodypart(BODY_ZONE_HEAD)
		if(head)
			head.receive_damage(brute = rand(15, 25))
			victim.adjust_organ_loss(ORGAN_SLOT_BRAIN, rand(5, 25), 100)
			to_chat(victim, span_userdanger("Your skull SLAMS against the metal — blood floods your eyes!"))

	if(!injured)
		to_chat(victim, span_notice("Against all odds... you climb out of the wreckage completely unharmed. A miracle."))
		victim.client.give_award(/datum/award/achievement/very_safe_landing, victim)

/datum/full_round_event/hypothermia/proc/setup_hypothermia_fluff(mob/living/victim)
	var/area/hypothermia/hypo_area = get_area(victim)
	if(istype(hypo_area))
		hypo_area.update_mob_visual(victim)

	if(isnull(victim.mind) || isnull(victim.client))
		message_admins("Hypothermia event could not setup fluff for [victim], no mind found. Please help [ADMIN_FLW(victim)]")
		return
	to_chat(victim, span_boldwarning("The icy darkness closes in... the cold is absolute..."))
	victim.client.give_award(/datum/award/achievement/safe_landing, victim)
	var/datum/antagonist/custom/crashland_antag = new()
	var/datum/objective/custom/survive_objective = new()
	crashland_antag.name = "Survivor"
	crashland_antag.roundend_category = "Shipwreck Survivors"
	survive_objective.explanation_text = "Find a way to survive and escape the planet."
	crashland_antag.show_in_antagpanel = FALSE
	crashland_antag.objectives += survive_objective
	victim.mind.add_antag_datum(crashland_antag)

/datum/full_round_event/hypothermia/proc/setup_weather()
	for(var/datum/weather/eventual_death in SSweather.processing)
		eventual_death.wind_down()

/datum/full_round_event/hypothermia/proc/on_buran_startup()
	priority_announce("Warning! Meteorological sensors have detected a shift in the storm front. \
						Temperature drop to -150 recorded... Sensors damaged, shutting down!", "Weather Forecast", 'sound/effects/alert.ogg')
	for(var/mob/living/carbon/human/crew in GLOB.alive_player_list)
		crew.client.give_award(/datum/award/achievement/laststand, crew)
		if(length(crew.mind.antag_datums))
			var/datum/antagonist/custom/survivor = locate() in crew.mind.antag_datums
			if(!survivor)
				survivor = new()
				survivor.name = "Survivor"
				survivor.roundend_category = "Shipwreck Survivors"
				crew.mind.add_antag_datum(survivor)
			survivor.objectives = null
			var/datum/objective/custom/survive_objective = new()
			survive_objective.explanation_text = "Survive the storm!"
			survivor.objectives += survive_objective
			to_chat(crew, span_boldwarning(survive_objective.explanation_text))

	if(planet_weather)
		planet_weather.end()
	SSweather.run_weather(/datum/weather/snow_storm/snow_blizzard/endgame)
	planet_weather = SSweather.get_weather_by_type(/datum/weather/snow_storm/snow_blizzard/endgame)
	endgame = TRUE


/datum/full_round_event/hypothermia/proc/on_buran_launch()
	for(var/mob/living/carbon/human/crew in GLOB.alive_player_list)
		var/area/escape_area = get_area(crew)
		if(!istype(escape_area, /area/shuttle/escape))
			continue
		crew.client.give_award(/datum/award/achievement/safe_launch, crew)
		if(length(crew.mind.antag_datums))
			var/datum/antagonist/custom/survivor = locate() in crew.mind.antag_datums
			if(!survivor)
				continue
			for(var/datum/objective/custom/obj in survivor.objectives)
				obj.completed = TRUE
		var/datum/component/hypothermia/hypo_comp = crew.GetComponent(/datum/component/hypothermia)
		if(hypo_comp)
			qdel(hypo_comp)


/datum/full_round_event/hypothermia/event_process(ticks_per_second)
	var/time_elapsed = world.time - SSticker.round_start_time
	if(endgame)
		return

	if(time_elapsed > 3 HOURS)
		if(!planet_weather || planet_weather.type != /datum/weather/snow_storm/snow_blizzard/endgame)
			if(planet_weather)
				planet_weather.end()
			SSweather.run_weather(/datum/weather/snow_storm/snow_blizzard/endgame)
			planet_weather = SSweather.get_weather_by_type(/datum/weather/snow_storm/snow_blizzard/endgame)
		return

	if(time_elapsed > 2 HOURS)
		if(!planet_weather || planet_weather.type != /datum/weather/snow_storm/snow_blizzard/extreme)
			planet_weather?.end()
			SSweather.run_weather(/datum/weather/snow_storm/snow_blizzard/extreme)
			planet_weather = SSweather.get_weather_by_type(/datum/weather/snow_storm/snow_blizzard/extreme)
		return


	if(time_elapsed > 1 HOURS)
		if(!planet_weather || planet_weather.type != /datum/weather/snow_storm/snow_blizzard/insane)
			planet_weather?.end()
			SSweather.run_weather(/datum/weather/snow_storm/snow_blizzard/insane)
			planet_weather = SSweather.get_weather_by_type(/datum/weather/snow_storm/snow_blizzard/insane)
		return



	if(time_elapsed > 30 MINUTES)
		if(!planet_weather || planet_weather.type != /datum/weather/snow_storm/snow_blizzard/heavy)
			planet_weather?.end()
			SSweather.run_weather(/datum/weather/snow_storm/snow_blizzard/heavy)
			planet_weather = SSweather.get_weather_by_type(/datum/weather/snow_storm/snow_blizzard/heavy)
		return


	if(time_elapsed > 5 MINUTES)
		if(!planet_weather || planet_weather.type != /datum/weather/snow_storm/snow_blizzard)
			planet_weather?.end()
			SSweather.run_weather(/datum/weather/snow_storm/snow_blizzard)
			planet_weather = SSweather.get_weather_by_type(/datum/weather/snow_storm/snow_blizzard)
		return


#undef HYPOTHERMIA_TITLE_SCREEN
