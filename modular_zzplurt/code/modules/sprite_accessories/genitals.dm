// Breasts
/datum/sprite_accessory/genital/breasts/pair
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/breasts_onmob.dmi'
	color_src = USE_MATRIXED_COLORS
	max_size = BREASTS_MAX_SIZE

/datum/sprite_accessory/genital/breasts/quad
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/breasts_onmob.dmi'
	color_src = USE_MATRIXED_COLORS
	max_size = BREASTS_MAX_SIZE

/datum/sprite_accessory/genital/breasts/sextuple
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/breasts_onmob.dmi'
	color_src = USE_MATRIXED_COLORS
	max_size = BREASTS_MAX_SIZE

/datum/sprite_accessory/genital/breasts/pair_old
	icon_state = /datum/sprite_accessory/genital/breasts/pair::icon_state
	name = /datum/sprite_accessory/genital/breasts/pair::name + " (Old)"

/datum/sprite_accessory/genital/breasts/quad_old
	icon_state = /datum/sprite_accessory/genital/breasts/quad::icon_state
	name = /datum/sprite_accessory/genital/breasts/quad::name + " (Old)"

/datum/sprite_accessory/genital/breasts/sextuple_old
	icon_state = /datum/sprite_accessory/genital/breasts/sextuple::icon_state
	name = /datum/sprite_accessory/genital/breasts/sextuple::name + " (Old)"

// Penis
/datum/sprite_accessory/genital/penis/get_special_icon(mob/living/carbon/human/target_mob)
	var/taur_mode = target_mob?.get_taur_mode()

	if(!taur_mode || !target_mob.dna.features["penis_taur_mode"] || taur_mode & STYLE_TAUR_SNAKE)
		return icon

	return 'modular_zzplurt/icons/mob/sprite_accessories/genitals/taur_penis_onmob.dmi'

/datum/sprite_accessory/genital/penis/human
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE

/datum/sprite_accessory/genital/penis/nondescript
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE

/datum/sprite_accessory/genital/penis/knotted
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE
	knotted = TRUE

/datum/sprite_accessory/genital/penis/flared
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE
	knotted = TRUE
	override_string_knot = "flare"
	override_string_tie = "lock"

/datum/sprite_accessory/genital/penis/barbknot
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE
	knotted = TRUE

/datum/sprite_accessory/genital/penis/tapered
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE

/datum/sprite_accessory/genital/penis/tentacle
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE

/datum/sprite_accessory/genital/penis/hemi
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE

/datum/sprite_accessory/genital/penis/hemiknot
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/penis_onmob.dmi'
	has_skintone_shading = TRUE
	knotted = TRUE

/datum/sprite_accessory/genital/penis/human_old
	icon_state = /datum/sprite_accessory/genital/penis/human::icon_state
	name = /datum/sprite_accessory/genital/penis/human::name + " (Old)"
	color_src = /datum/sprite_accessory/genital/penis/human::color_src
	default_color = /datum/sprite_accessory/genital/penis/human::default_color
	has_skintone_shading = TRUE
	can_have_sheath = /datum/sprite_accessory/genital/penis/human::can_have_sheath

/datum/sprite_accessory/genital/penis/nondescript_old
	icon_state = /datum/sprite_accessory/genital/penis/nondescript::icon_state
	name = /datum/sprite_accessory/genital/penis/nondescript::name + " (Old)"

/datum/sprite_accessory/genital/penis/knotted_old
	icon_state = /datum/sprite_accessory/genital/penis/knotted::icon_state
	name = /datum/sprite_accessory/genital/penis/knotted::name + " (Old)"
	knotted = TRUE

/datum/sprite_accessory/genital/penis/flared_old
	icon_state = /datum/sprite_accessory/genital/penis/flared::icon_state
	name = /datum/sprite_accessory/genital/penis/flared::name + " (Old)"
	knotted = TRUE
	override_string_knot = "flare"
	override_string_tie = "lock"

/datum/sprite_accessory/genital/penis/barbknot_old
	icon_state = /datum/sprite_accessory/genital/penis/barbknot::icon_state
	name = /datum/sprite_accessory/genital/penis/barbknot::name + " (Old)"
	knotted = TRUE

/datum/sprite_accessory/genital/penis/tapered_old
	icon_state = /datum/sprite_accessory/genital/penis/tapered::icon_state
	name = /datum/sprite_accessory/genital/penis/tapered::name + " (Old)"

/datum/sprite_accessory/genital/penis/tentacle_old
	icon_state = /datum/sprite_accessory/genital/penis/tentacle::icon_state
	name = /datum/sprite_accessory/genital/penis/tentacle::name + " (Old)"

/datum/sprite_accessory/genital/penis/hemi_old
	icon_state = /datum/sprite_accessory/genital/penis/hemi::icon_state
	name = /datum/sprite_accessory/genital/penis/hemi::name + " (Old)"

/datum/sprite_accessory/genital/penis/hemiknot_old
	icon_state = /datum/sprite_accessory/genital/penis/hemiknot::icon_state
	name = /datum/sprite_accessory/genital/penis/hemiknot::name + " (Old)"
	knotted = TRUE

// Testicles
/datum/sprite_accessory/genital/testicles
	relevent_layers = list(EXTERNAL_BEHIND, EXTERNAL_ADJACENT, EXTERNAL_FRONT)
	center = TRUE

/datum/sprite_accessory/genital/testicles/get_special_icon(mob/living/carbon/human/target_mob)
	var/taur_mode = target_mob?.get_taur_mode()

	if(!taur_mode || !target_mob.dna.features["penis_taur_mode"] || taur_mode & STYLE_TAUR_SNAKE)
		return icon

	return 'modular_zzplurt/icons/mob/sprite_accessories/genitals/taur_testicles_onmob.dmi'

/datum/sprite_accessory/genital/testicles/pair
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/testicles_onmob.dmi'

/datum/sprite_accessory/genital/testicles/sheath
	icon = 'modular_zzplurt/icons/mob/sprite_accessories/genitals/testicles_onmob.dmi'
	name = "Sheathed pair"
	icon_state = "sheath"
	has_skintone_shading = TRUE

/datum/sprite_accessory/genital/testicles/pair_old
	name = /datum/sprite_accessory/genital/testicles/pair::name + " (Old)"
	icon_state = /datum/sprite_accessory/genital/testicles/pair::icon_state

/datum/sprite_accessory/genital/testicles/sheath_old
	name = /datum/sprite_accessory/genital/testicles/sheath::name + " (Old)"
	icon_state = /datum/sprite_accessory/genital/testicles/sheath::icon_state

// Anus - SPLURT extras on top of Skyrat base (butt/belly accessories live upstream in Bubber)
/datum/sprite_accessory/genital/anus
	icon = 'modular_zzplurt/icons/mob/human/genitals/anus.dmi'
	color_src = USE_MATRIXED_COLORS
	has_skintone_shading = TRUE
	always_color_customizable = TRUE
	relevent_layers = list(EXTERNAL_FRONT)

/datum/sprite_accessory/genital/anus/is_hidden(mob/living/carbon/human/target_mob)
	//TODO: make this check use the butt sprite accessory just for good measure
	if(!target_mob.has_butt(REQUIRE_GENITAL_EXPOSED))
		return TRUE
	. = ..()

/datum/sprite_accessory/genital/anus/donut
	icon_state = "donut"
	name = "Donut"

/datum/sprite_accessory/genital/anus/squished
	icon_state = "squished"
	name = "Squished"

/datum/sprite_accessory/genital/anus/puffy
	icon_state = "puffy"
	name = "Puffy"

/datum/sprite_accessory/genital/anus/gaping
	icon_state = "gaping"
	name = "Gaping"
