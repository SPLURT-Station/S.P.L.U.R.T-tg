/datum/unit_test/mining_borg_blast_recovery/Run()
	var/mob/living/silicon/robot/miner = EASY_ALLOCATE()
	miner.model.transform_to(/obj/item/robot_model/miner, TRUE, FALSE)
	var/obj/item/brain_processor/processor = miner.mmi
	var/obj/item/storage/bag/ore/satchel = locate() in miner.model.modules
	var/obj/item/gps/cyborg/locator = locate() in miner.model.modules
	TEST_ASSERT_NOTNULL(processor, "The mining cyborg needs a brain interface.")
	TEST_ASSERT_NOTNULL(satchel, "The mining cyborg needs an ore satchel.")
	TEST_ASSERT_NOTNULL(locator, "The mining cyborg needs a GPS.")
	var/datum/component/gps/item/transmitter = locator.GetComponent(/datum/component/gps/item)
	transmitter.gpstag = "TEST MINER"
	miner.activate_module(satchel)
	var/obj/item/stack/ore/iron/ore = allocate(/obj/item/stack/ore/iron, satchel, 7)

	EX_ACT(miner, EXPLODE_LIGHT)
	TEST_ASSERT_EQUAL(ore.loc, satchel, "A minor blast emptied the satchel.")
	TEST_ASSERT_EQUAL(processor.loc, miner, "A minor blast ejected the brain interface.")

	var/turf/site = get_turf(miner)
	EX_ACT(miner, EXPLODE_DEVASTATE)
	TEST_ASSERT(QDELETED(miner), "The blast should still destroy the chassis.")
	TEST_ASSERT_EQUAL(ore.loc, site, "The ore should be recoverable at the blast site.")
	TEST_ASSERT_EQUAL(ore.amount, 7, "The blast changed the recovered stack size.")
	TEST_ASSERT_EQUAL(processor.loc, site, "The brain interface should be recoverable at the blast site.")
	var/datum/component/gps/mining_recovery/beacon = processor.GetComponent(/datum/component/gps/mining_recovery)
	TEST_ASSERT_NOTNULL(beacon, "The brain interface should transmit after ejection.")
	TEST_ASSERT_EQUAL(beacon.gpstag, "TEST MINER", "Rescuers should see the cyborg's existing GPS tag.")
	TEST_ASSERT(beacon in GLOB.GPS_list, "Other GPS units must be able to find the interface.")
	processor.forceMove(get_step(site, NORTH))
	TEST_ASSERT(!QDELETED(beacon), "Moving the interface across the floor should keep it visible.")
	var/obj/item/storage/backpack/rescue_pack = EASY_ALLOCATE()
	processor.forceMove(rescue_pack)
	TEST_ASSERT(!(beacon in GLOB.GPS_list), "Collecting the interface should remove the recovery signal.")

/datum/unit_test/mining_borg_disabled_gps/Run()
	var/mob/living/silicon/robot/miner = EASY_ALLOCATE()
	miner.model.transform_to(/obj/item/robot_model/miner, TRUE, FALSE)
	var/obj/item/brain_processor/processor = miner.mmi
	var/obj/item/gps/cyborg/locator = locate() in miner.model.modules
	var/datum/component/gps/item/transmitter = locator.GetComponent(/datum/component/gps/item)
	transmitter.tracking = FALSE
	miner.death()
	var/turf/site = get_turf(miner)
	EX_ACT(miner, EXPLODE_DEVASTATE)
	TEST_ASSERT_EQUAL(processor.loc, site, "A disabled miner should still eject its brain interface.")
	TEST_ASSERT_NULL(processor.GetComponent(/datum/component/gps/mining_recovery), "The blast should respect a disabled GPS.")
