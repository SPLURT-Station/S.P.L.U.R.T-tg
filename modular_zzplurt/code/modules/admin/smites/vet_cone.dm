/datum/smite/vet_cone
	name = "Vet Cone"

/datum/smite/vet_cone/effect(client/user, mob/living/target)
	. = ..()
	if(!ishuman(target))
		to_chat(user, span_warning("This must be used on a human mob."), confidential = TRUE)
		return

	var/mob/living/carbon/human/victim = target
	var/obj/item/clothing/head/current_headgear = victim.head
	if(istype(current_headgear, /obj/item/clothing/head/vet_cone))
		to_chat(user, span_notice("[victim] already has a vet cone."), confidential = TRUE)
		return
	if(current_headgear && !victim.dropItemToGround(current_headgear, force = TRUE, silent = TRUE))
		to_chat(user, span_warning("[victim]'s headgear could not be removed."), confidential = TRUE)
		return

	var/obj/item/clothing/head/vet_cone/cone = new
	if(!victim.equip_to_slot_if_possible(cone, ITEM_SLOT_HEAD, disable_warning = TRUE))
		qdel(cone)
		to_chat(user, span_warning("[victim] could not be given a vet cone."), confidential = TRUE)
		return

	victim.visible_message(
		span_warning("[victim] is suddenly fitted with a vet cone!"),
		span_userdanger("Someone has fitted you with a vet cone!")
	)

/obj/item/clothing/head/vet_cone
	name = "vet cone"
	desc = "A plastic cone meant to keep you from bothering a bad wound."
	icon = 'icons/obj/service/janitor.dmi'
	worn_icon = 'icons/mob/clothing/head/utility.dmi'
	icon_state = "cone"
	inhand_icon_state = null
	worn_y_offset = 1
