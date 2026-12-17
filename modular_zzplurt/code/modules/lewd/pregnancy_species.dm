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
