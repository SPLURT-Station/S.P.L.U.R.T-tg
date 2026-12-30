/datum/vore_pref/toggle/cyborg_sleepers
	savefile_key = "cyborg_sleepers"

/datum/vore_pref/toggle/drain
	savefile_key = "drain_allowed"

// Rogue Star preference toggles
/datum/vore_pref/toggle/allow_spont_slipvore
	savefile_key = "allow_spont_slipvore"

/datum/vore_pref/toggle/allow_spont_slipvore/create_default_value()
	return FALSE

/datum/vore_pref/toggle/allow_spont_stumblevore
	savefile_key = "allow_spont_stumblevore"

/datum/vore_pref/toggle/allow_spont_stumblevore/create_default_value()
	return FALSE

/datum/vore_pref/toggle/allow_spont_vertical_nom
	savefile_key = "allow_spont_vertical_nom"

/datum/vore_pref/toggle/allow_spont_vertical_nom/create_default_value()
	return FALSE

/datum/vore_pref/toggle/allow_resize_vore
	savefile_key = "allow_resize_vore"

/datum/vore_pref/toggle/allow_resize_vore/create_default_value()
	return TRUE

/datum/vore_pref/toggle/allow_egg_vore
	savefile_key = "allow_egg_vore"

/datum/vore_pref/toggle/allow_egg_vore/create_default_value()
	return TRUE

/datum/vore_pref/toggle/liquidbelly_visuals
	savefile_key = "liquidbelly_visuals"

/datum/vore_pref/toggle/liquidbelly_visuals/on_change(datum/vore_preferences/vore_prefs, new_value)
	var/mob/living/owner_mob = vore_prefs?.owner?.mob
	if(!istype(owner_mob) || !istype(owner_mob.loc, /obj/vore_belly))
		return
	var/obj/vore_belly/belly = owner_mob.loc
	belly.clear_vore_fullscreen(owner_mob, FALSE)
	belly.show_fullscreen(owner_mob)

/datum/vore_pref/toggle/vore_health_bars
	savefile_key = "vore_health_bars"

/datum/vore_pref/toggle/show_belly_sprite
	savefile_key = "show_belly_sprite"

/datum/vore_pref/toggle/show_belly_sprite/on_change(datum/vore_preferences/vore_prefs, new_value)
	var/mob/living/owner_mob = vore_prefs?.owner?.mob
	if(istype(owner_mob))
		owner_mob.update_appearance(UPDATE_OVERLAYS)

// Selective digestion prey preference (0 = Default, 1 = Digest, 2 = Absorb, 3 = Drain)
/datum/vore_pref/selective_mode
	savefile_key = "selective_preference"

/datum/vore_pref/selective_mode/is_valid(value)
	return istext(value) && (value in GLOB.rs_selective_choices)

/datum/vore_pref/selective_mode/deserialize(input, datum/vore_preferences/preferences)
	if(istext(input) && (input in GLOB.rs_selective_choices))
		return input
	return "Default"

/datum/vore_pref/selective_mode/serialize(input)
	if(istext(input) && (input in GLOB.rs_selective_choices))
		return input
	return "Default"

/datum/vore_pref/selective_mode/create_default_value()
	return "Default"
