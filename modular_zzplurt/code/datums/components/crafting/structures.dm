/datum/crafting_recipe/medievalbed
	name = "Medieval Bed"
	result = /obj/structure/medieval/bed_1x2
	time = 10 SECONDS
	reqs = list(
		/obj/item/stack/sheet/mineral/wood = 5,
	)
	category = CAT_STRUCTURE
	crafting_flags = CRAFT_CHECK_DENSITY

/datum/crafting_recipe/medievalbed/big
	name = "Large Medieval Bed"
	result = /obj/structure/medieval/bed_2x2
	reqs = list(
		/obj/item/stack/sheet/mineral/wood = 10,
	)
