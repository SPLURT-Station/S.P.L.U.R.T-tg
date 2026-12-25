/datum/techweb_node/riot_supression/New()
	. = ..()
	unlocked_designs += list(
		/datum/design/m9x17mm_pmag_hp,
		/datum/design/m9x17mm_pmag_ap,
		/datum/design/m9x17mm_mag_ap,
		/datum/design/m9x17mm_mag_hp,
		/datum/design/m9x17mm_mag,
	)

/datum/techweb_node/ballistic/New()
	. = ..()
	unlocked_designs += /datum/design/wt458_kit

/datum/techweb_node/basic_arms/New()
	. = ..()
	unlocked_designs += list(
		/datum/design/m9x17mm_pmag,
		/datum/design/m9x17mm_pmag_rubber,
		/datum/design/m9x17mm_pmag_ihdf,
		/datum/design/m9x17mm_mag_ihdf,
		/datum/design/m9x17mm_mag_rubber,
		/datum/design/m9x17mm_speedloader_rubber,
		/datum/design/m9x17mm_speedloader_ihdf,
		/datum/design/m9x17mm_speedloader_hp,
		/datum/design/m9x17mm_speedloader_ap,
		/datum/design/m9x17mm_speedloader,
		/datum/design/rt45c,
		/datum/design/rt45c_hv,
	)
	unlocked_designs -= /datum/design/m9mm_sec_speedloader
	unlocked_designs -= /datum/design/m9mm_sec

/datum/techweb_node/syndicate_basic/New()
	. = ..()
	unlocked_designs += list(
		/datum/design/rt45c_sl,
		/datum/design/rt45c_slhv,
		/datum/design/m9x17mm_speedloader_plus_p,
	)

/datum/techweb_node/beam_weapons/New()
	. = ..()
	unlocked_designs += list(
		/datum/design/laser_pistol_upgrade,
	)
