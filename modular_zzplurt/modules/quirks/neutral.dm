/datum/quirk/felinid_aspect/add_unique(client/client_source)
	. = ..()
	var/mob/living/carbon/human/human_holder = quirk_holder
	var/obj/item/organ/fangs/cat/new_fangs = new(get_turf(human_holder))

	new_fangs.copy_traits_from(human_holder.get_organ_slot(ORGAN_SLOT_FANGS))
	new_fangs.Insert(human_holder, special = TRUE, movement_flags = DELETE_IF_REPLACED)
