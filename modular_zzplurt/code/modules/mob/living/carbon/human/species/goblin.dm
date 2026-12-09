//Goblin species

/datum/species/goblin
	name = "Goblin"
	id = "gobbos"

	inherent_traits = list(
		TRAIT_ADVANCEDTOOLUSER,
		TRAIT_CAN_STRIP,
		TRAIT_LITERATE,
		TRAIT_MUTANT_COLORS,
		TRAIT_NIGHT_VISION,
		TRAIT_GRABWEAKNESS,
		TRAIT_RAD_FIEND,
		TRAIT_FREERUNNING,
	)

	damage_modifier = -15

	inherent_biotypes = MOB_ORGANIC | MOB_HUMANOID

	bodypart_overrides = list(
		BODY_ZONE_HEAD = /obj/item/bodypart/head/mutant,
		BODY_ZONE_CHEST = /obj/item/bodypart/chest/mutant,
		BODY_ZONE_L_ARM = /obj/item/bodypart/arm/left/mutant,
		BODY_ZONE_R_ARM = /obj/item/bodypart/arm/right/mutant,
		BODY_ZONE_L_LEG = /obj/item/bodypart/leg/left/mutant,
		BODY_ZONE_R_LEG = /obj/item/bodypart/leg/right/mutant,
	)


/datum/species/goblin/create_pref_unique_perks()
	var/list/to_add = list()

	to_add += list(

		list(
			SPECIES_PERK_TYPE = SPECIES_POSITIVE_PERK,
			SPECIES_PERK_ICON = FA_ICON_PERSON_RUNNING,
			SPECIES_PERK_NAME = "Goblin Agility",
			SPECIES_PERK_DESC = "Goblins are quick, can climb tables more swiftly and take less damage from falls.",
		),
		list(
			SPECIES_PERK_TYPE = SPECIES_POSITIVE_PERK,
			SPECIES_PERK_ICON = "eye",
			SPECIES_PERK_NAME = "Nightvision",
			SPECIES_PERK_DESC = "Goblins are adapted to dark, allowing them to see more clearly in dark places.",
		),
		list(
			SPECIES_PERK_TYPE = SPECIES_POSITIVE_PERK,
			SPECIES_PERK_ICON = "radiation",
			SPECIES_PERK_NAME = "Radiation Fiend",
			SPECIES_PERK_DESC = "Goblins are hardened against radiation and can safely exist around radioactive hazards without protection.",
		),
		list(
			SPECIES_PERK_TYPE = SPECIES_NEGATIVE_PERK,
			SPECIES_PERK_ICON = "hand-rock",
			SPECIES_PERK_NAME = "Pushover",
			SPECIES_PERK_DESC = "Goblins are short and light, resisting out of grabs is much harder for them.",
		),
		list(
			SPECIES_PERK_TYPE = SPECIES_NEGATIVE_PERK,
			SPECIES_PERK_ICON = "bone",
			SPECIES_PERK_NAME = "Brute Weakness",
			SPECIES_PERK_DESC = "The small frame of goblins makes them more vulnerable to brute damage.",
		),

	)

	return to_add

/datum/species/goblin/get_species_description()
	return list("Goblins are short, wiry humanoids with elongated ears, eyes adapted for dim lighting, and sharp teeth. Their skin colors vary widely depending on habitat and genetics, with green, grey, and rust-brown being the most common.\
	Though generally smaller than most humanoid species, goblins are known for their resourcefulness, adaptability, and ability to make a living in places others would consider inhospitable.\
	 \
	 //For now, you can change your heigh to short as intended in character visuals tab till solution is found.")

/datum/species/goblin/get_species_lore()
	return list(
		"Goblins, or by Federation Space Goblins, are a race of short humanoids who, despite their relatively small numbers, seem to be found in nearly every corner of the galaxy. Their original homeworld remains unknown. Some believe it was lost to a natural catastrophe, others claim it was destroyed during an ancient conflict, while a few goblins insist it never existed in the first place. Whatever the truth may be, goblins have long since abandoned any notion of a unified homeworld or central government.\
		 Today, goblins are scattered across countless planets, colonies, stations, and trading vessels. Most live among other species, often working as traders, mechanics, scavengers, miners, or whatever else allows them to get by. Goblin communities tend to be small and loosely organized, rarely concerning themselves with the affairs of distant governments unless those affairs threaten their livelihood.\
		 Their closest thing to a homeland is Kraggle's Reach, a remote asteroid belt located in the Vorrak System. Deep within the belt lies The Hollow, a massive station constructed inside a cluster of fused asteroids. Its exterior is an intimidating mess of armored plating, docking tunnels, antennae, and improvised defenses. From a distance, it resembles a fortress more than a settlement.\
		 Despite its appearance, The Hollow is a well-known neutral trading hub frequented by smugglers, merchants, independent spacers, and travelers from all walks of life. Its inhabitants welcome nearly anyone willing to respect the station's rules and pay their dues. No government claims authority over The Hollow, and its goblin residents have little interest in pledging allegiance to any outside power.\
		 The station's one universally enforced rule is a strict ceasefire within its territory. Violence between visiting factions is forbidden, and those who violate the rule can expect to find themselves swiftly dealt with by the station's security, its inhabitants, or both. The Hollow is not known for having a particularly sophisticated legal system, but its rules are simple, practical, and understood by everyone who visits.\
		 For goblins, the station represents something their species has rarely had: a place of their own, without the need for a planet, a nation, or a common cause. It is not a capital, nor is it considered sacred ground. It is simply a place where a goblin can arrive with nothing and, with enough luck and ingenuity, leave with something.\
		 Beyond The Hollow, goblins remain a familiar but uncommon sight throughout known space. They have no unified culture, language, or political identity, and their customs often vary as much as their appearances. If there is one thing most goblins share, it is the belief that there is always a way to make something work, even if it involves taking it apart first.",
	)

/datum/species/goblin/prepare_human_for_preview(mob/living/carbon/human/goblin, goblin_color = "#3C5E2A")
	goblin.dna.features["mcolor"] = goblin_color
	goblin.dna.mutant_bodyparts["ears"] = list(MUTANT_INDEX_NAME = "Wide Elf", MUTANT_INDEX_COLOR_LIST = list(goblin_color, goblin_color, goblin_color))
	regenerate_organs(goblin, src, visual_only = TRUE)
	goblin.update_body(TRUE)
