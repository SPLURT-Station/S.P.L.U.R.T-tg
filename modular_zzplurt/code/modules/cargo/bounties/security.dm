/datum/bounty/patrol/service
	name = "Patrol Service"
	allow_duplicate = FALSE

/datum/bounty/patrol/service/get_patrol_area_types()
	return typecacheof(list(
		/area/station/service/library,
		/area/station/service/chapel,
		/area/station/service/chapel/office,
		/area/station/service/kitchen,
		/area/station/service/hydroponics,
		/area/station/service/cafeteria,
		/area/station/service/bar, // dude this job rocks!!
	)) + list(
		/area/station/service,
	)

/// same as normal but takes service out

/datum/bounty/patrol/get_patrol_area_types()
	return typecacheof(list(
		/area/station/commons,
		/area/station/hallway,
		/area/station/maintenance,
		/area/station/security/checkpoint,
		/area/station/security/prison,
	))
