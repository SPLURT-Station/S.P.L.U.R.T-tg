/datum/weather/snow_storm/snow_blizzard
	name = "snow blizzard"
	desc = "Harsh snowstorms roam the topside of this arctic planet, burying any area unfortunate enough to be in its path."

	telegraph_message = span_warning("Drifting particles of snow begin to dust the surrounding area..")
	telegraph_duration = 30 SECONDS
	telegraph_overlay = "light_snow"
	telegraph_sound = 'sound/ambience/weather/snowstorm/snow_start.ogg'
	telegraph_sound_vol = /datum/looping_sound/snowstorm::volume + 10

	weather_message = span_userdanger("<i>Harsh winds pick up as dense snow begins to fall from the sky! Out in the open you lose body heat much faster. Seek shelter!</i>")
	weather_overlay = "light_snow"
	weather_duration_lower = 15 MINUTES
	weather_duration_upper = 20 MINUTES
	use_glow = FALSE

	end_duration = 10 SECONDS
	end_message = span_bolddanger("The snowfall dies down, it should be safe to go outside again.")
	end_sound = 'sound/ambience/weather/snowstorm/snow_end.ogg'
	end_sound_vol = /datum/looping_sound/snowstorm::volume + 10

	area_type = /area/hypothermia
	target_trait = ZTRAIT_STATION

	weather_temperature = TM15C
	weather_flags = WEATHER_MOBS | WEATHER_BAROMETER | WEATHER_TEMPERATURE_BYPASS_CLOTHING | WEATHER_ENDLESS

	var/weather_temperature_indoor = T0C
	var/area_cooling_multiplier = 0.7

	/// FOV restriction applied to mobs in outdoor impacted areas (larger value = narrower visible cone).
	var/fov_restriction = FOV_180_DEGREES
	/// Mobs that currently have our FOV trait (tracked so we can remove when they leave the zone or weather ends).
	var/list/fov_affected_mobs = list()

	outdoor_sound_type = /datum/looping_sound/snowstorm

	indoor_sound_type = /datum/looping_sound/snowstorm/indoor


/datum/weather/snow_storm/snow_blizzard/start()
	area_sound_types = list()
	for(var/area/impacted_area in impacted_areas)
		var/sound_type = impacted_area.outdoors ? outdoor_sound_type : indoor_sound_type
		area_sound_types[impacted_area] = sound_type
	START_PROCESSING(SSprocessing, src)
	if(fov_restriction)
		update_fov_for_mobs()
	return ..()

/datum/weather/snow_storm/snow_blizzard/end()
	area_sound_types = null
	STOP_PROCESSING(SSprocessing, src)
	if(fov_restriction)
		remove_all_fov()
	return ..()

/datum/weather/snow_storm/snow_blizzard/process(seconds_per_tick)
	for(var/area/hypothermia/HA in impacted_areas)
		if(HA.outdoors)
			HA.set_temperature(weather_temperature)
		else
			if(HA.area_min_temperature > weather_temperature_indoor)
				HA.area_min_temperature = weather_temperature_indoor
			HA.decrease_temperature_scaled(weather_temperature_indoor * seconds_per_tick * area_cooling_multiplier, HA.area_min_temperature)

	if(fov_restriction)
		update_fov_for_mobs()

/datum/weather/snow_storm/snow_blizzard/update_areas()
	var/list/new_overlay_cache = generate_overlay_cache()
	for(var/area/impacted as anything in impacted_areas)
		if(!impacted.daylight)
			continue
		if(length(overlay_cache))
			impacted.overlays -= overlay_cache
			if(impacted_areas_blend_modes[impacted])
				impacted.blend_mode = impacted_areas_blend_modes[impacted]
				impacted_areas_blend_modes[impacted] = null
		if(length(new_overlay_cache))
			impacted.overlays += new_overlay_cache
			if(impacted.blend_mode > BLEND_OVERLAY)
				impacted_areas_blend_modes[impacted] = impacted.blend_mode
				impacted.blend_mode = BLEND_OVERLAY
	overlay_cache = new_overlay_cache

/datum/weather/snow_storm/snow_blizzard/can_get_alert(mob/player)
	return TRUE

/// Applies/removes FOV trait dynamically for any player who enters or leaves an outdoor impacted area.
/datum/weather/snow_storm/snow_blizzard/proc/update_fov_for_mobs()
	if(!fov_restriction)
		return

	var/list/mobs_to_remove = fov_affected_mobs.Copy()
	for(var/mob/living/carbon/human/crew in GLOB.alive_player_list)
		if(!is_station_level(crew.z))
			continue
		if(HAS_TRAIT_FROM(crew, TRAIT_IMMOBILIZED, HYPOTHERMIA_INTRO_TRAIT))
			continue
		var/area/A = get_area(crew)
		if(A && (A in impacted_areas) && A.outdoors)
			if(!(crew in fov_affected_mobs))
				crew.add_fov_trait(REF(src), fov_restriction)
				fov_affected_mobs += crew
			mobs_to_remove -= crew

	for(var/mob/living/carbon/human/crew in mobs_to_remove)
		crew.remove_fov_trait(REF(src), fov_restriction)
		fov_affected_mobs -= crew

/// Cleans up all FOV traits when the weather ends (or for safety).
/datum/weather/snow_storm/snow_blizzard/proc/remove_all_fov()
	for(var/mob/living/carbon/human/crew in fov_affected_mobs)
		crew.remove_fov_trait(REF(src), fov_restriction)
	fov_affected_mobs.Cut()

/datum/weather/snow_storm/snow_blizzard/heavy
	weather_message = span_userdanger("<i>The blizzard thickens and the temperature outside plunges to -40°C! You will freeze far faster in the open now. Get under cover!</i>")
	weather_temperature_indoor = TM15C
	weather_temperature = TM40C
	area_cooling_multiplier = 5
	fov_restriction = FOV_270_DEGREES

/datum/weather/snow_storm/snow_blizzard/insane
	weather_message = span_userdanger("<i>The storm turns savage, -70°C outside! Even indoors the cold is creeping in, and the open will kill you quickly. Stay near heat!</i>")
	weather_temperature_indoor = TM15C
	weather_temperature = TM70C
	weather_overlay = "snow_storm"
	area_cooling_multiplier = 7
	fov_restriction = FOV_270_DEGREES

/datum/weather/snow_storm/snow_blizzard/extreme
	weather_message = span_userdanger("<i>The air itself burns, -90°C outside! Unheated rooms won't save you for long, and stepping out is close to suicide.</i>")
	weather_temperature_indoor = TM70C
	weather_temperature = TM90C
	weather_overlay = "snow_storm"
	area_cooling_multiplier = 13
	fov_restriction = FOV_270_DEGREES

/datum/weather/snow_storm/snow_blizzard/endgame
	weather_temperature_indoor = TM90C
	weather_temperature = TM150C
	weather_overlay = "snow_storm"
	area_cooling_multiplier = 20
	fov_restriction = FOV_270_DEGREES
	// Amout of time the storm has been active
	var/storm_time = 0
	var/cooldown_accumulator = 10 SECONDS
	// The amout of time after everyone on the map dies
	var/dead_time = 16 MINUTES
	COOLDOWN_DECLARE(cooling_cooldown)

/datum/weather/snow_storm/snow_blizzard/endgame/start()
	. = ..()
	to_chat(world, span_bolddanger("The blizzard intensifies to a deadly degree! nothing will save you from the cold!"))

/datum/weather/snow_storm/snow_blizzard/endgame/process(seconds_per_tick)
	. = ..()
	if(COOLDOWN_FINISHED(src, cooling_cooldown))
		for(var/mob/living/carbon/human/crew in GLOB.alive_player_list)
			if(!is_station_level(crew.z))
				return
			var/datum/component/hypothermia/comp = crew.GetComponent(__IMPLIED_TYPE__)
			var/to_adjust = lerp(0.01, 1, clamp(storm_time / 15 MINUTES, 0.01, 1))
			if(storm_time >= dead_time)
				to_adjust = 150 // instant death cold
			if(comp)
				comp.adjust_scaled_temp(-to_adjust * seconds_per_tick, ignore_protection = TRUE)
		cooldown_accumulator = lerp(cooldown_accumulator, 1 SECONDS, clamp(storm_time / 15 MINUTES, 0.1 SECONDS, 1 SECONDS))
		COOLDOWN_START(src, cooling_cooldown, cooldown_accumulator)
	storm_time += seconds_per_tick

/datum/looping_sound/snowstorm/indoor
	mid_length = 30
	volume = 40
