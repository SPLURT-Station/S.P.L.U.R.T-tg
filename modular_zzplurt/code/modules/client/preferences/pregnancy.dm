// Abstract types to cut down on copypasta

/datum/preference/numeric/pregnancy
	abstract_type = /datum/preference/numeric/pregnancy

/datum/preference/numeric/pregnancy/is_accessible(datum/preferences/preferences)
	if (!..(preferences))
		return FALSE

	if(CONFIG_GET(flag/disable_erp_preferences))
		return FALSE

	return preferences.read_preference(/datum/preference/toggle/master_erp_preferences)

/datum/preference/numeric/pregnancy/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/toggle/pregnancy
	abstract_type = /datum/preference/toggle/pregnancy

/datum/preference/toggle/pregnancy/is_accessible(datum/preferences/preferences)
	if (!..(preferences))
		return FALSE

	if(CONFIG_GET(flag/disable_erp_preferences))
		return FALSE

	return preferences.read_preference(/datum/preference/toggle/master_erp_preferences)

/datum/preference/toggle/pregnancy/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/choiced/pregnancy
	abstract_type = /datum/preference/choiced/pregnancy

/datum/preference/choiced/pregnancy/is_accessible(datum/preferences/preferences)
	if (!..(preferences))
		return FALSE

	if(CONFIG_GET(flag/disable_erp_preferences))
		return FALSE

	return preferences.read_preference(/datum/preference/toggle/master_erp_preferences)

/datum/preference/choiced/pregnancy/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/datum/preference/text/pregnancy
	abstract_type = /datum/preference/text/pregnancy

/datum/preference/text/pregnancy/is_accessible(datum/preferences/preferences)
	if(!..(preferences))
		return FALSE

	if(CONFIG_GET(flag/disable_erp_preferences))
		return FALSE

	return preferences.read_preference(/datum/preference/toggle/master_erp_preferences)

/datum/preference/text/pregnancy/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	return FALSE

/// Chance to get pregnant when someone climaxes inside you, simple stuff
/datum/preference/numeric/pregnancy/chance
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_chance"
	minimum = PREGNANCY_CHANCE_MINIMUM
	maximum = PREGNANCY_CHANCE_MAXIMUM

/datum/preference/numeric/pregnancy/chance/create_default_value()
	return PREGNANCY_CHANCE_DEFAULT

/// Species this character is genetically compatible with.
/// Use "*" for every species or enter comma-separated species names or IDs.
/datum/preference/text/pregnancy/fertility_species
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_fertility_species"

/datum/preference/text/pregnancy/fertility_species/create_default_value()
	return "*"

/datum/preference/text/pregnancy/fertility_species/is_valid(value)
	return length_char(value) <= 512

/// Pregnancy duration in minutes
/datum/preference/numeric/pregnancy/duration
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_duration"
	minimum = PREGNANCY_DURATION_MINIMUM
	maximum = PREGNANCY_DURATION_MAXIMUM

/datum/preference/numeric/pregnancy/duration/create_default_value()
	return PREGNANCY_DURATION_DEFAULT

/// If enabled, health analyzers will not show that you are a pregnancy - No relation to cryptocurrencies
/datum/preference/toggle/pregnancy/cryptic
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_cryptic"
	default_value = FALSE

/// If enabled, pregnancy makes your belly become bigger
/datum/preference/toggle/pregnancy/belly_inflation
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_belly_inflation"
	default_value = TRUE

/// If enabled, pregnancy makes you nauseous
/datum/preference/toggle/pregnancy/nausea
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_nausea"
	default_value = FALSE

/// If enabled, the vagina is a valid organ for insemination
/datum/preference/toggle/pregnancy/vaginal_insemination
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_insemination_vagina"
	default_value = TRUE

/// If enabled, the anus is a valid organ for insemination
/datum/preference/toggle/pregnancy/anal_insemination
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_insemination_anus"
	default_value = FALSE

/// If enabled, the mouth is a valid organ for insemination
/datum/preference/toggle/pregnancy/oral_insemination
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_insemination_mouth"
	default_value = FALSE

/// Type of egg used for oviposition
/datum/preference/choiced/pregnancy/egg_skin
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "pregnancy_egg_skin"

/datum/preference/choiced/pregnancy/egg_skin/create_default_value()
	return GLOB.pregnancy_egg_skins[GLOB.pregnancy_egg_skins.Find("Chicken") || 1]

/datum/preference/choiced/pregnancy/egg_skin/init_possible_values()
	return assoc_to_keys(GLOB.pregnancy_egg_skins)

/proc/pregnancy_species_compatible(mob/living/carbon/human/gestator, mob/living/carbon/human/father)
	if(!ishuman(gestator) || !ishuman(father))
		return FALSE

	var/client/gestator_client = GET_CLIENT(gestator)
	var/client/father_client = GET_CLIENT(father)
	if(!gestator_client?.prefs || !father_client?.prefs)
		return FALSE

	var/datum/species/gestator_species = gestator.dna.species
	var/datum/species/father_species = father.dna.species
	if(!istype(gestator_species) || !istype(father_species))
		return FALSE

	var/gestator_list = gestator_client.prefs.read_preference(/datum/preference/text/pregnancy/fertility_species)
	var/father_list = father_client.prefs.read_preference(/datum/preference/text/pregnancy/fertility_species)

	return pregnancy_species_list_allows(gestator_list, father_species) && pregnancy_species_list_allows(father_list, gestator_species)

/proc/pregnancy_species_list_allows(value, datum/species/other_species)
	if(!length(value))
		return TRUE

	value = LOWER_TEXT(value)
	if(findtext(value, "*"))
		return TRUE

	var/list/allowed_species = splittext(value, ",")
	for(var/species_entry in allowed_species)
		species_entry = trimtext(LOWER_TEXT(species_entry))
		if(!length(species_entry))
			continue
		if(species_entry == LOWER_TEXT(other_species.id) || species_entry == LOWER_TEXT(other_species.name))
			return TRUE
	return FALSE
