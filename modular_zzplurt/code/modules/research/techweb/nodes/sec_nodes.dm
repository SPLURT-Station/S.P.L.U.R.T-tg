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
		/datum/design/m9x17mm_speedloader_holo_targetting,
	)

// LONG TERM MAINTENANCE READ ME!!  this exists for the sake of dumping things we don't use anymore but need to exists so the code doesnt scream at us
/datum/techweb_node/splurt_modular_removed_things
	display_name = "Cancelled Modular Research"
	description = "Things that should not exists but has been brought back into service. Somehow!"
	unlocked_designs = list(
		/datum/design/m9mm_sec,
		/datum/design/m9mm_sec_speedloader,
	)
	research_costs = list(TECHWEB_POINT_TYPE_GENERIC = TECHWEB_TIER_1_POINTS)
	announce_channels = list(RADIO_CHANNEL_COMMON)
	abstract_type = /datum/techweb_node/bepis
	node_flags = parent_type::node_flags | TECHWEB_NODE_HIDDEN
