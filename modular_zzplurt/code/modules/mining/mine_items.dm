/obj/structure/closet/crate/miningcar
	packable = FALSE

/// Leave the miner's ore and a traceable brain interface when a blast destroys the chassis.
/obj/item/robot_model/miner/proc/eject_mining_salvage()
	var/atom/drop_point = robot.drop_location()
	if(!drop_point)
		return
	for(var/obj/item/storage/bag/ore/satchel in modules)
		satchel.dropping_ores = TRUE
		satchel.atom_storage.remove_all(drop_point)
		satchel.dropping_ores = FALSE

	var/obj/item/brain_processor/processor = robot.mmi
	if(!processor)
		return
	robot.dump_into_mmi(drop_point)
	var/obj/item/gps/cyborg/locator = locate() in modules
	var/datum/component/gps/transmitter = locator?.GetComponent(/datum/component/gps/item)
	if(transmitter?.tracking && !transmitter.emped)
		processor.AddComponent(/datum/component/gps/mining_recovery, transmitter.gpstag)

/datum/component/gps/mining_recovery/Initialize(_gpstag)
	. = ..()
	if(. == COMPONENT_INCOMPATIBLE)
		return
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_processor_moved))

/// Being thrown along the ground should not switch the beacon off. Collecting it should.
/datum/component/gps/mining_recovery/proc/on_processor_moved(obj/item/brain_processor/processor)
	SIGNAL_HANDLER
	if(!isturf(processor.loc))
		qdel(src)
