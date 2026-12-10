/datum/component/vore/belly
	// ... existing code ...

	/// Called when the belly is destroyed (mob inside dies or belly is deleted)
	/// If the mob died specifically in a vore belly, apply formaldehyde to prevent organ rot
	proc/on_belly_destroy()
		var/mob/living/M = locate(/mob/living) in contents
		if(M && M.stat == DEAD)
			M.reagents.add_reagent(/datum/reagent/consumable/fresh_keeper, 5) // Add formaldehyde to preserve organs

	// ... existing code ...

/datum/component/vore/belly/Destroy()
	on_belly_destroy()
	. = ..()
