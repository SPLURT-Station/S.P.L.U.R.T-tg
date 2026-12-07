#if defined(UNIT_TESTS) || defined(SPACEMAN_DMM)

#define MAHOROACHA_TEST_ASSERT(condition, reason) if(!(condition)) { return Fail(reason, __FILE__, __LINE__); }
#define MAHOROACHA_TEST_EQUAL(a, b) if((a) != (b)) { return Fail("Expected [a] to equal [b].", __FILE__, __LINE__); }

/// Integration tests for damage conversion, independent adaptation and stomp survival.
/datum/unit_test/general_mahoroacha

/datum/unit_test/general_mahoroacha/Run()
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	QDEL_NULL(roach.ai_controller)
	MAHOROACHA_TEST_EQUAL(roach.health, 1000)
	MAHOROACHA_TEST_EQUAL(roach.name, "Divine General Mahoroacha")
	MAHOROACHA_TEST_EQUAL(roach.GetComponent(/datum/component/amputating_limbs), null)
	MAHOROACHA_TEST_EQUAL(roach.getarmor(null, MELEE), 0)
	MAHOROACHA_TEST_ASSERT(HAS_TRAIT(roach, TRAIT_SPACEWALK), "Mahoroacha must be able to move in space.")
	MAHOROACHA_TEST_EQUAL(roach.unsuitable_atmos_damage, 0)
	MAHOROACHA_TEST_ASSERT(!roach.wheel_action.IsAvailable(), "A fresh roach must not turn an empty wheel.")
	MAHOROACHA_TEST_ASSERT(istype(roach.GetComponent(/datum/component/squashable), /datum/component/squashable/mahoroacha), "The instant-gib squashable must be replaced.")

	roach.apply_damage(100, BRUTE)
	MAHOROACHA_TEST_EQUAL(roach.health, 900)
	MAHOROACHA_TEST_ASSERT(roach.wheel_action.Trigger(), "First wheel turn should succeed.")
	MAHOROACHA_TEST_EQUAL(roach.health, 933)
	MAHOROACHA_TEST_EQUAL(round(roach.adaptation[BRUTE], 0.001), 0.1)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, world.time + 30 SECONDS)
	MAHOROACHA_TEST_ASSERT(!roach.wheel_action.IsAvailable(), "Wheel must be unavailable during cooldown.")

	// Direct adjustments, as used by fire and shocks, must retain their category too.
	roach.adjust_fire_loss(200)
	MAHOROACHA_TEST_EQUAL(roach.health, 733)
	MAHOROACHA_TEST_EQUAL(roach.damage_since_turn[BURN], 200)
	MAHOROACHA_TEST_EQUAL(roach.damage_since_turn[BRUTE], null)
	roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(roach.health, 799)
	MAHOROACHA_TEST_EQUAL(round(roach.adaptation[BURN], 0.001), 0.2)
	MAHOROACHA_TEST_EQUAL(round(roach.adaptation[BRUTE], 0.001), 0.1)
	roach.apply_damage(100, BURN)
	MAHOROACHA_TEST_EQUAL(round(roach.health, 0.001), 719)
	roach.turn_wheel()
	roach.adjust_brute_loss(-1000)
	MAHOROACHA_TEST_EQUAL(length(roach.damage_since_turn), 0)
	MAHOROACHA_TEST_EQUAL(roach.hp_damage_since_turn, 0)

	// Stamina can be resisted, but cannot be converted into free HP healing.
	roach.adjust_brute_loss(100, forced = TRUE)
	roach.adjust_stamina_loss(100)
	var/health_before_turn = roach.health
	roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(roach.health, health_before_turn)
	MAHOROACHA_TEST_EQUAL(round(roach.adaptation[STAMINA], 0.001), 0.1)

	// Large repeated exposures must hit the cap without ever crossing it.
	for(var/i in 1 to 12)
		roach.adjust_brute_loss(-1000)
		roach.apply_damage(400, BRUTE)
		roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(round(roach.adaptation[BRUTE], 0.001), 0.9)
	roach.adjust_brute_loss(-1000)
	roach.apply_damage(100, BRUTE)
	MAHOROACHA_TEST_EQUAL(round(roach.health, 0.001), 990)

	// Stomp must ignore ordinary brute resistance, and must never inherit instant gibbing.
	var/mob/living/basic/cockroach/general_mahoroacha/stomp_roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	QDEL_NULL(stomp_roach.ai_controller)
	stomp_roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(stomp_roach.health, 900)
	MAHOROACHA_TEST_ASSERT(!QDELETED(stomp_roach), "A healthy roach must survive a stomp.")
	MAHOROACHA_TEST_EQUAL(stomp_roach.damage_since_turn[BRUTE], null)
	stomp_roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(stomp_roach.health, 933)
	MAHOROACHA_TEST_EQUAL(stomp_roach.stomp_adaptation_stage, 1)
	stomp_roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(stomp_roach.health, 863)
	stomp_roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(round(stomp_roach.health, 0.001), 886.1)
	MAHOROACHA_TEST_EQUAL(stomp_roach.stomp_adaptation_stage, 2)
	stomp_roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(round(stomp_roach.health, 0.001), 856.1)
	stomp_roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(round(stomp_roach.health, 0.001), 866)
	stomp_roach.apply_damage(100, BRUTE)
	stomp_roach.turn_wheel()
	var/before_stomp = stomp_roach.health
	stomp_roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(round(before_stomp - stomp_roach.health, 0.001), 30)

/// Check tactical decisions with chance rolls forced where needed, without waiting on real timers.
/datum/unit_test/general_mahoroacha_ai

/datum/unit_test/general_mahoroacha_ai/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTHEAST), NORTHEAST)
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha, center)
	var/datum/ai_controller/basic_controller/mahoroacha/controller = roach.ai_controller
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human/consistent, get_step(center, NORTH))
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	var/mob/living/basic/cockroach/friend = allocate(/mob/living/basic/cockroach, get_step(center, WEST))
	QDEL_NULL(friend.ai_controller)
	MAHOROACHA_TEST_ASSERT(istype(controller), "Mahoroacha must have its own controller.")
	MAHOROACHA_TEST_EQUAL(controller.behavior_tree_json, null)
	MAHOROACHA_TEST_EQUAL(length(controller.behavior_nodes), 1)
	MAHOROACHA_TEST_ASSERT(controller.can_target(first), "A standing hostile human should be a valid target.")
	MAHOROACHA_TEST_ASSERT(!controller.can_target(friend), "Other roaches must remain friendly.")
	MAHOROACHA_TEST_EQUAL(roach.repulse_action.sound, 'sound/effects/magic/clockwork/narsie_attack.ogg')
	controller.able_to_run = TRUE
	controller.next_ability_review = world.time + 1 MINUTES
	controller.adopt_target(first)

	controller.retaliation_chance = 0
	SEND_SIGNAL(roach, COMSIG_ATOM_WAS_ATTACKED, second, ATTACKER_DAMAGING_ATTACK, EAST)
	MAHOROACHA_TEST_EQUAL(controller.pending_attacker, null)
	controller.retaliation_chance = 100
	controller.next_retaliation_roll = 0
	SEND_SIGNAL(roach, COMSIG_ATOM_WAS_ATTACKED, second, ATTACKER_DAMAGING_ATTACK, EAST)
	MAHOROACHA_TEST_ASSERT(controller.pending_attacker, "A successful retaliation roll must queue a reaction.")
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], first)
	controller.retaliate_at = world.time + 5 SECONDS
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], first)
	controller.retaliate_at = world.time - 1
	controller.aggro_locked_until = 0
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], second)

	// A blocked route or a pursuit timeout can each select the other nearby reachable enemy.
	controller.switch_chance = 100
	controller.adopt_target(first)
	controller.aggro_locked_until = 0
	controller.next_target_review = 0
	controller.path_blocked = TRUE
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], second)
	controller.adopt_target(first)
	controller.aggro_locked_until = 0
	controller.next_target_review = 0
	controller.chase_expires = 0
	controller.stuck_expires = world.time + 1 MINUTES
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], second)

	controller.after_landed_hit()
	MAHOROACHA_TEST_ASSERT(roach.next_move >= world.time + controller.attack_pause_min, "A hit must start the attack recovery interval.")
	MAHOROACHA_TEST_ASSERT(roach.next_move <= world.time + controller.attack_pause_max, "Attack recovery must remain within its configured range.")
	controller.adopt_target(first)
	var/datum/bt_node/ai_behavior/basic_melee_attack/mahoroacha/melee = new
	first.Paralyze(2 SECONDS)
	var/health_before = first.health
	MAHOROACHA_TEST_EQUAL(melee.perform(1, controller), AI_BEHAVIOR_FAILED)
	MAHOROACHA_TEST_EQUAL(first.health, health_before)
	qdel(melee)
	first.SetParalyzed(0)

	// Deleted attackers must not be dereferenced, and readiness alone must not trigger either ability.
	controller.pending_attacker = WEAKREF(second)
	qdel(second)
	controller.retaliate_at = 0
	controller.aggro_locked_until = 0
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.pending_attacker, null)
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], first)
	controller.next_ability_review = world.time - 1
	controller.consider_abilities(roach, first)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, 0)
	MAHOROACHA_TEST_EQUAL(roach.repulse_action.next_use_time, 0)
	controller.forced_off = TRUE
	controller.pending_attacker = WEAKREF(first)
	controller.consider_tactics()
	MAHOROACHA_TEST_ASSERT(controller.pending_attacker, "A forcibly paused AI must not process tactical actions.")

/// Attraction has exact control effects and cannot turn its own throws into stomps.
/datum/unit_test/general_mahoroacha_attraction

/datum/unit_test/general_mahoroacha_attraction/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha, center)
	var/datum/ai_controller/basic_controller/mahoroacha/controller = roach.ai_controller
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	var/mob/living/basic/cockroach/friend = allocate(/mob/living/basic/cockroach, get_step(center, NORTH))
	QDEL_NULL(friend.ai_controller)
	var/datum/action/cooldown/spell/aoe/mahoroacha_attraction/attraction = roach.attraction_action
	MAHOROACHA_TEST_EQUAL(attraction.cooldown_time, 15 SECONDS)
	MAHOROACHA_TEST_EQUAL(attraction.aoe_radius, 6)
	MAHOROACHA_TEST_EQUAL(attraction.pull_range, 6)
	MAHOROACHA_TEST_EQUAL(attraction.sound, 'sound/items/weapons/wave.ogg')
	var/previous_health = victim.health
	attraction.cast_on_thing_in_aoe(victim, roach)
	MAHOROACHA_TEST_EQUAL(round(previous_health - victim.health, 0.001), 10)
	MAHOROACHA_TEST_EQUAL(victim.AmountKnockdown(), 1.5 SECONDS)
	MAHOROACHA_TEST_ASSERT(!victim.IsParalyzed(), "Attraction must not apply paralysis.")
	MAHOROACHA_TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_INCAPACITATED), "Knockdown alone must not trigger our AI's incapacitated-target exclusion.")
	MAHOROACHA_TEST_ASSERT(!controller.is_disabled_target(victim), "The shared combat guard must allow ordinary knockdown.")
	MAHOROACHA_TEST_ASSERT(controller.can_target(victim), "The NPC must remain able to target a knocked-down victim.")
	attraction.cast_on_thing_in_aoe(friend, roach)
	MAHOROACHA_TEST_EQUAL(friend.health, 1)
	var/list/targets = attraction.get_things_to_cast_on(roach)
	MAHOROACHA_TEST_ASSERT(!(friend in targets) && !(roach in targets), "Other roaches and the caster must be excluded.")
	// Eligibility is rechecked if a target becomes anchored after the list was collected.
	victim.anchored = TRUE
	previous_health = victim.health
	attraction.cast_on_thing_in_aoe(victim, roach)
	MAHOROACHA_TEST_EQUAL(victim.health, previous_health)
	MAHOROACHA_TEST_ASSERT(!(victim in attraction.get_things_to_cast_on(roach)), "Collection and application must agree about anchored targets.")
	victim.anchored = FALSE
	QDEL_NULL(roach.ai_controller)
	MAHOROACHA_TEST_ASSERT(attraction.Trigger(), "The attraction action must be usable by Mahoroacha.")
	MAHOROACHA_TEST_EQUAL(attraction.next_use_time, world.time + 15 SECONDS)
	MAHOROACHA_TEST_ASSERT(locate(/obj/effect/temp_visual/voidin) in center, "Attraction must reuse Void Pull's visual.")
	MAHOROACHA_TEST_EQUAL(roach.density, FALSE)

	var/mob/living/basic/cockroach/general_mahoroacha/ascended/ascended = allocate(/mob/living/basic/cockroach/general_mahoroacha/ascended, get_step(center, SOUTH))
	QDEL_NULL(ascended.ai_controller)
	MAHOROACHA_TEST_EQUAL(ascended.attraction_action.cooldown_time, 5 SECONDS)
	previous_health = victim.health
	ascended.attraction_action.cast_on_thing_in_aoe(victim, ascended)
	MAHOROACHA_TEST_EQUAL(round(previous_health - victim.health, 0.001), 20)
	MAHOROACHA_TEST_EQUAL(victim.AmountKnockdown(), 1.5 SECONDS)
	MAHOROACHA_TEST_ASSERT(!victim.IsParalyzed(), "Ascended attraction must not apply paralysis either.")

	// Control the throw explicitly rather than depending on subsystem timing.
	victim.SetKnockdown(0)
	victim.forceMove(get_step(get_step(get_step(center, EAST), EAST), EAST))
	var/turf/landing = get_step(center, EAST)
	MAHOROACHA_TEST_ASSERT(victim.throw_at(landing, 6, 1, roach, spin = FALSE, gentle = TRUE, quickstart = FALSE, throw_type_path = /datum/thrownthing/mahoroacha_attraction), "The custom pull throw must start.")
	var/datum/thrownthing/mahoroacha_attraction/pull = victim.throwing
	MAHOROACHA_TEST_ASSERT(istype(pull) && pull.gentle, "The pull must use its guarded, harmless throw type.")
	MAHOROACHA_TEST_ASSERT(!victim.Move(center), "A pulled victim must not enter the caster's tile.")
	MAHOROACHA_TEST_ASSERT(!roach.Move(get_turf(victim)), "The caster must not move into a victim while its pull is in flight.")
	MAHOROACHA_TEST_EQUAL(roach.successful_stomps, 0)
	var/datum/component/squashable/mahoroacha/squashable = roach.GetComponent(/datum/component/squashable)
	squashable.on_entered(center, victim)
	MAHOROACHA_TEST_EQUAL(roach.successful_stomps, 0)
	victim.forceMove(landing)
	MAHOROACHA_TEST_ASSERT(!victim.Move(get_step(landing, NORTH)), "A pull cannot overshoot its landing tile, even without the normal gravity-based stop.")
	pull.target_turf = get_turf(friend)
	pull.dist_travelled = 6
	MAHOROACHA_TEST_ASSERT(!victim.Move(get_step(landing, EAST)), "The six-tile limit must be enforced independently of gravity.")
	pull.finalize()
	MAHOROACHA_TEST_EQUAL(victim.throwing, null)
	MAHOROACHA_TEST_ASSERT(victim.Move(get_step(landing, EAST)), "The temporary movement guards must be removed after landing.")
	MAHOROACHA_TEST_EQUAL(roach.successful_stomps, 0)

	// Changing the action's range must update the actual throw cap in either direction.
	for(var/configured_range in list(3, 8))
		attraction.pull_range = configured_range
		MAHOROACHA_TEST_ASSERT(victim.throw_at(landing, 9, 1, roach, spin = FALSE, gentle = TRUE, quickstart = FALSE, throw_type_path = /datum/thrownthing/mahoroacha_attraction), "A throw must start with the configured range limit.")
		pull = victim.throwing
		MAHOROACHA_TEST_EQUAL(pull.maxrange, configured_range)
		pull.finalize()
	attraction.pull_range = initial(attraction.pull_range)

/// A distant shooter must interrupt fixation on a pet behind glass without requiring walking reach.
/datum/unit_test/general_mahoroacha_ranged_retaliation

/datum/unit_test/general_mahoroacha_ranged_retaliation/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha, center)
	var/datum/ai_controller/basic_controller/mahoroacha/controller = roach.ai_controller
	MAHOROACHA_TEST_EQUAL(controller.vision_range, 7)
	MAHOROACHA_TEST_EQUAL(controller.retaliation_range, 20)
	// Use shorter ranges so the regression fits in the ordinary test arena.
	controller.vision_range = 2
	controller.retaliation_range = 6
	controller.alternative_range = 1
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	controller.next_ability_review = world.time + 1 MINUTES
	var/mob/living/basic/pet/dog/corgi/dog = allocate(/mob/living/basic/pet/dog/corgi, get_step(get_step(center, NORTH), NORTH))
	QDEL_NULL(dog.ai_controller)
	var/obj/structure/window/reinforced/fulltile/window = allocate(/obj/structure/window/reinforced/fulltile, get_step(center, NORTH))
	var/mob/living/carbon/human/shooter = allocate(/mob/living/carbon/human/consistent, get_step(get_step(get_step(get_step(center, EAST), EAST), EAST), EAST))
	MAHOROACHA_TEST_ASSERT(!dog.IsReachableBy(roach, controller.retaliation_range), "The dog must really be behind a walking obstruction.")
	MAHOROACHA_TEST_ASSERT(!controller.can_target(shooter), "Distant bystanders must not be acquired before attacking.")
	controller.adopt_target(dog)
	controller.retaliation_chance = 100
	var/obj/projectile/bullet/shot = allocate(/obj/projectile/bullet, get_turf(shooter))
	shot.firer = shooter
	shot.damage = 1
	SEND_SIGNAL(roach, COMSIG_PROJECTILE_PREHIT, shot)
	MAHOROACHA_TEST_ASSERT(controller.pending_attacker?.resolve() == shooter, "The native projectile relay must queue a distant shooter.")
	controller.retaliate_at = world.time - 1
	controller.aggro_locked_until = 0
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], shooter)
	MAHOROACHA_TEST_ASSERT(controller.can_target(shooter), "An adopted attacker must stay valid beyond ordinary acquisition range.")
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], shooter)

	// A gun attack is still a valid reason to retaliate when a direct walking route is obstructed.
	allocate(/obj/structure/window/reinforced/fulltile, get_step(get_step(center, EAST), EAST))
	MAHOROACHA_TEST_ASSERT(!shooter.IsReachableBy(roach, controller.retaliation_range), "The shooter must fail the old walking-reach gate.")
	controller.adopt_target(dog)
	controller.next_retaliation_roll = 0
	SEND_SIGNAL(roach, COMSIG_PROJECTILE_PREHIT, shot)
	controller.retaliate_at = world.time - 1
	controller.aggro_locked_until = 0
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], shooter)
	controller.adopt_target(dog)
	controller.vision_range = 6
	MAHOROACHA_TEST_EQUAL(controller.choose_target(dog, 6), shooter)

	// Ordinary randomness cannot reject an endless stream of eligible attacks.
	controller.retaliation_chance = 0
	for(var/attempt in 1 to 3)
		controller.next_retaliation_roll = 0
		SEND_SIGNAL(roach, COMSIG_PROJECTILE_PREHIT, shot)
		if(attempt < 3)
			MAHOROACHA_TEST_EQUAL(controller.pending_attacker, null)
	MAHOROACHA_TEST_ASSERT(controller.pending_attacker?.resolve() == shooter, "The third eligible failed roll must queue retaliation.")
	controller.pending_attacker = null

	// Structure attacks and cooldown pauses do not constitute progress toward the living target.
	controller.chase_expires = world.time - 1
	controller.after_landed_hit(window)
	MAHOROACHA_TEST_EQUAL(controller.chase_expires, world.time - 1)
	controller.stuck_expires = world.time - 1
	controller.next_target_review = world.time + 1 MINUTES
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.stuck_expires, world.time - 1)
	controller.switch_chance = 0
	controller.next_target_review = 0
	controller.aggro_locked_until = 0
	controller.consider_tactics()
	MAHOROACHA_TEST_EQUAL(controller.blackboard[BB_CURRENT_TARGET], shooter)
	controller.after_landed_hit(shooter)
	MAHOROACHA_TEST_ASSERT(controller.chase_expires > world.time, "A real hit on a living target must still renew pursuit.")

/// Defensive scaling follows maxHealth while offensive damage remains independent of maximum HP.
/datum/unit_test/general_mahoroacha_scaling

/datum/unit_test/general_mahoroacha_scaling/Run()
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	QDEL_NULL(roach.ai_controller)
	roach.maxHealth = 2000
	roach.updatehealth()
	roach.refresh_combat_damage()
	MAHOROACHA_TEST_EQUAL(roach.health, 2000)
	MAHOROACHA_TEST_EQUAL(roach.melee_damage_lower, 14)
	MAHOROACHA_TEST_EQUAL(roach.melee_damage_upper, 17)
	MAHOROACHA_TEST_EQUAL(roach.obj_damage, 60)
	MAHOROACHA_TEST_EQUAL(roach.armour_penetration, 20)
	roach.apply_damage(200, BRUTE)
	roach.turn_wheel()
	MAHOROACHA_TEST_EQUAL(roach.health, 1866)
	MAHOROACHA_TEST_EQUAL(round(roach.adaptation[BRUTE], 0.001), 0.1)
	var/previous_health = roach.health
	roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(round(previous_health - roach.health, 0.001), 200)
	roach.turn_wheel()
	previous_health = roach.health
	roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(round(previous_health - roach.health, 0.001), 140)
	roach.turn_wheel()
	previous_health = roach.health
	roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(round(previous_health - roach.health, 0.001), 60)

/// Damage edited after initialization must survive real attacks on structures.
/datum/unit_test/general_mahoroacha_damage_edits

/datum/unit_test/general_mahoroacha_damage_edits/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	for(var/roach_type in list(/mob/living/basic/cockroach/general_mahoroacha, /mob/living/basic/cockroach/general_mahoroacha/ascended))
		var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(roach_type, center)
		QDEL_NULL(roach.ai_controller)
		roach.melee_damage_lower = 3
		roach.melee_damage_upper = 7
		roach.obj_damage = 11
		var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate, get_step(center, EAST))
		crate.set_armor_rating(MELEE, 0)
		var/previous_integrity = crate.get_integrity()
		MAHOROACHA_TEST_ASSERT(roach.melee_attack(crate, ignore_cooldown = TRUE), "The persistence test must land a real structure attack.")
		MAHOROACHA_TEST_EQUAL(roach.melee_damage_lower, 3)
		MAHOROACHA_TEST_EQUAL(roach.melee_damage_upper, 7)
		MAHOROACHA_TEST_EQUAL(roach.obj_damage, 11)
		MAHOROACHA_TEST_EQUAL(round(previous_integrity - crate.get_integrity(), 0.001), 11)

/// Priority defenses run without waiting on the ordinary random opportunity-review timer.
/datum/unit_test/general_mahoroacha_defenses

/datum/unit_test/general_mahoroacha_defenses/Run()
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	var/datum/ai_controller/basic_controller/mahoroacha/controller = roach.ai_controller
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	controller.next_ability_review = world.time + 1 MINUTES
	roach.apply_damage(99, BRUTE)
	MAHOROACHA_TEST_EQUAL(roach.health, 901)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, 0)
	roach.apply_damage(1, BRUTE)
	MAHOROACHA_TEST_EQUAL(roach.health, 933)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, world.time + 30 SECONDS)
	MAHOROACHA_TEST_EQUAL(roach.hp_damage_since_turn, 0)
	roach.apply_damage(200, BURN)
	MAHOROACHA_TEST_EQUAL(roach.health, 733)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, world.time + 30 SECONDS)
	controller.force_ai_off()
	roach.wheel_action.ResetCooldown()
	roach.apply_damage(100, BURN)
	MAHOROACHA_TEST_EQUAL(roach.health, 633)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, world.time)
	controller.forced_off = FALSE
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	roach.apply_damage(10000, BRUTE)
	MAHOROACHA_TEST_EQUAL(roach.stat, DEAD)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, world.time)

	var/mob/living/basic/cockroach/general_mahoroacha/stomp_roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	var/datum/ai_controller/basic_controller/mahoroacha/stomp_controller = stomp_roach.ai_controller
	stomp_controller.able_to_run = TRUE
	stomp_controller.set_ai_status(AI_STATUS_ON)
	stomp_controller.next_ability_review = world.time + 1 MINUTES
	stomp_roach.wheel_action.StartCooldown()
	stomp_roach.take_adapting_stomp()
	MAHOROACHA_TEST_EQUAL(stomp_roach.health, 900)
	MAHOROACHA_TEST_EQUAL(stomp_roach.successful_stomps, 1)
	MAHOROACHA_TEST_EQUAL(stomp_roach.repulse_action.next_use_time, world.time + 20 SECONDS)

/// Automatic wheel turns must wait for batched HP updates, including lethal batches.
/datum/unit_test/general_mahoroacha_deferred_damage

/datum/unit_test/general_mahoroacha_deferred_damage/Run()
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	var/datum/ai_controller/basic_controller/mahoroacha/controller = roach.ai_controller
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	roach.adjust_brute_loss(100, updating_health = FALSE)
	MAHOROACHA_TEST_EQUAL(roach.health, 1000)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, 0)
	roach.updatehealth()
	MAHOROACHA_TEST_EQUAL(roach.health, 933)
	MAHOROACHA_TEST_EQUAL(roach.wheel_action.next_use_time, world.time + 30 SECONDS)
	MAHOROACHA_TEST_EQUAL(roach.hp_damage_since_turn, 0)

	var/mob/living/basic/cockroach/general_mahoroacha/bodypart_roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	controller = bodypart_roach.ai_controller
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	bodypart_roach.take_bodypart_damage(brute = 100)
	MAHOROACHA_TEST_EQUAL(bodypart_roach.health, 933)

	var/mob/living/basic/cockroach/general_mahoroacha/mixed_roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	controller = mixed_roach.ai_controller
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	mixed_roach.take_overall_damage(brute = 60, burn = 60)
	MAHOROACHA_TEST_EQUAL(round(mixed_roach.health, 0.001), 919.6)
	MAHOROACHA_TEST_EQUAL(round(mixed_roach.adaptation[BRUTE], 0.001), 0.1)
	MAHOROACHA_TEST_EQUAL(round(mixed_roach.adaptation[BURN], 0.001), 0.1)
	MAHOROACHA_TEST_EQUAL(mixed_roach.hp_damage_since_turn, 0)

	var/mob/living/basic/cockroach/general_mahoroacha/lethal_roach = allocate(/mob/living/basic/cockroach/general_mahoroacha)
	controller = lethal_roach.ai_controller
	controller.able_to_run = TRUE
	controller.set_ai_status(AI_STATUS_ON)
	lethal_roach.take_overall_damage(brute = 600, burn = 500)
	MAHOROACHA_TEST_EQUAL(lethal_roach.stat, DEAD)
	MAHOROACHA_TEST_EQUAL(lethal_roach.wheel_action.next_use_time, 0)

/// The ranged input must not fall back to melee, and bolts must stop before damaging objects.
/datum/unit_test/general_mahoroacha_bolt

/datum/unit_test/general_mahoroacha_bolt/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha, center)
	QDEL_NULL(roach.ai_controller)
	var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate, get_step(center, EAST))
	var/previous_integrity = crate.get_integrity()
	COOLDOWN_START(roach, death_bolt_timer, 1 MINUTES)
	roach.UnarmedAttack(crate, TRUE, list(RIGHT_CLICK = TRUE))
	MAHOROACHA_TEST_EQUAL(crate.get_integrity(), previous_integrity)
	var/obj/projectile/mahoroacha_death_bolt/bolt = allocate(/obj/projectile/mahoroacha_death_bolt, center)
	MAHOROACHA_TEST_EQUAL(roach.death_bolt_range, 20)
	MAHOROACHA_TEST_EQUAL(bolt.range, 20)
	MAHOROACHA_TEST_EQUAL(bolt.speed, 1)
	MAHOROACHA_TEST_ASSERT(!istype(bolt, /obj/projectile/colossus), "This bolt must not inherit NPC dusting or environmental explosion hooks.")
	MAHOROACHA_TEST_EQUAL(bolt.prehit_pierce(crate), PROJECTILE_DELETE_WITHOUT_HITTING)
	MAHOROACHA_TEST_EQUAL(bolt.prehit_pierce(center), PROJECTILE_DELETE_WITHOUT_HITTING)
	MAHOROACHA_TEST_EQUAL(bolt.prehit_pierce(roach), PROJECTILE_PIERCE_NONE)
	bolt.firer = roach
	bolt.starting = center
	bolt.original = crate
	bolt.aim_projectile(crate, roach)
	bolt.impact(crate)
	MAHOROACHA_TEST_EQUAL(crate.get_integrity(), previous_integrity)
	MAHOROACHA_TEST_ASSERT(!QDELETED(crate), "The death bolt must leave an obstructing object intact.")

/// Contact detection must work for a tiny PASSMOB roach without inheriting rust or repeated collision hits.
/datum/unit_test/general_mahoroacha_charge

/datum/unit_test/general_mahoroacha_charge/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/basic/cockroach/general_mahoroacha/roach = allocate(/mob/living/basic/cockroach/general_mahoroacha, center)
	QDEL_NULL(roach.ai_controller)
	var/datum/action/cooldown/mob_cooldown/charge/mahoroacha/charge = roach.charge_action
	MAHOROACHA_TEST_ASSERT(istype(charge), "The mob must receive its charge action.")
	MAHOROACHA_TEST_ASSERT(!istype(charge, /datum/action/cooldown/mob_cooldown/charge/rust), "The charge must not inherit rust-specific hooks.")
	MAHOROACHA_TEST_EQUAL(charge.charge_distance, 10)
	MAHOROACHA_TEST_EQUAL(charge.cooldown_time, 15 SECONDS)
	MAHOROACHA_TEST_EQUAL(charge.charge_past, 0)
	MAHOROACHA_TEST_EQUAL(charge.destroy_objects, FALSE)
	MAHOROACHA_TEST_ASSERT(charge.IsAvailable(), "Charge should be available on an ordinary non-rusted floor.")
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	var/mob/living/basic/cockroach/friend = allocate(/mob/living/basic/cockroach, center)
	QDEL_NULL(friend.ai_controller)
	MAHOROACHA_TEST_ASSERT(!charge.can_hit_target(roach, friend), "Charge must not hit other roaches.")
	MAHOROACHA_TEST_ASSERT(!charge.can_hit_target(roach, roach), "Charge must not hit its owner.")
	roach.forceMove(get_turf(victim))
	var/previous_health = victim.health
	charge.in_progress = TRUE
	charge.on_moved(roach)
	MAHOROACHA_TEST_EQUAL(round(previous_health - victim.health, 0.001), 25)
	previous_health = victim.health
	charge.on_moved(roach)
	MAHOROACHA_TEST_EQUAL(victim.health, previous_health)
	MAHOROACHA_TEST_ASSERT(!roach.shoot_death_bolt(victim), "RMB bolts must not fire during a charge.")
	roach.maxHealth = 2000
	roach.updatehealth()
	charge.charged_targets.Cut()
	charge.on_moved(roach)
	MAHOROACHA_TEST_EQUAL(round(previous_health - victim.health, 0.001), 25)
	charge.in_progress = FALSE
	charge.charged_targets.Cut()

/// Ascended offense must be exactly doubled, independent of its five-times-larger HP pool.
/datum/unit_test/general_mahoroacha_ascended
	var/list/captured_shots = list()
	var/list/captured_bolts = list()

/datum/unit_test/general_mahoroacha_ascended/Destroy()
	QDEL_LIST(captured_bolts)
	return ..()

/datum/unit_test/general_mahoroacha_ascended/proc/capture_shot(atom/source, obj/projectile/bolt, datum/fired_from, atom/original)
	SIGNAL_HANDLER
	captured_shots += list(list("damage" = bolt.damage, "speed" = bolt.speed, "angle" = bolt.angle))
	captured_bolts += bolt

/datum/unit_test/general_mahoroacha_ascended/Run()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/basic/cockroach/general_mahoroacha/normal = allocate(/mob/living/basic/cockroach/general_mahoroacha, center)
	var/mob/living/basic/cockroach/general_mahoroacha/ascended/ascended = allocate(/mob/living/basic/cockroach/general_mahoroacha/ascended, center)
	QDEL_NULL(normal.ai_controller)
	QDEL_NULL(ascended.ai_controller)
	MAHOROACHA_TEST_EQUAL(ascended.name, "Ascended Divine General Mahoroacha")
	MAHOROACHA_TEST_EQUAL(ascended.desc, normal.desc)
	MAHOROACHA_TEST_EQUAL(ascended.health, 5000)
	MAHOROACHA_TEST_EQUAL(ascended.maxHealth, 5000)
	MAHOROACHA_TEST_EQUAL(round(normal.speed * 1.1, 0.001), 1.25)
	MAHOROACHA_TEST_EQUAL(round(normal.speed / ascended.speed, 0.001), 1.5)
	MAHOROACHA_TEST_EQUAL(ascended.melee_damage_lower, 28)
	MAHOROACHA_TEST_EQUAL(ascended.melee_damage_upper, 34)
	MAHOROACHA_TEST_EQUAL(ascended.obj_damage, 120)
	MAHOROACHA_TEST_EQUAL(ascended.get_attack_damage(ascended.charge_hit_damage), 50)
	MAHOROACHA_TEST_EQUAL(ascended.charge_action.cooldown_time, 5 SECONDS)
	MAHOROACHA_TEST_EQUAL(ascended.wheel_action.cooldown_time, 5 SECONDS)
	MAHOROACHA_TEST_EQUAL(ascended.repulse_action.cooldown_time, 5 SECONDS)
	MAHOROACHA_TEST_EQUAL(ascended.death_bolt_cooldown, 2 SECONDS)
	MAHOROACHA_TEST_EQUAL(ascended.repulse_action.aoe_radius, 2 * normal.repulse_action.aoe_radius)

	RegisterSignal(ascended, COMSIG_PROJECTILE_FIRER_BEFORE_FIRE, PROC_REF(capture_shot))
	var/turf/shot_target = get_step(get_step(center, NORTH), NORTH)
	MAHOROACHA_TEST_ASSERT(ascended.shoot_death_bolt(shot_target), "Ascended RMB should fire a volley.")
	MAHOROACHA_TEST_EQUAL(length(captured_shots), 3)
	MAHOROACHA_TEST_ASSERT(!ascended.shoot_death_bolt(shot_target), "All three bolts must share one two-second cooldown.")
	MAHOROACHA_TEST_EQUAL(length(captured_shots), 3)
	for(var/list/shot as anything in captured_shots)
		MAHOROACHA_TEST_EQUAL(shot["damage"], 50)
		MAHOROACHA_TEST_EQUAL(shot["speed"], 2)
	var/list/left_shot = captured_shots[1]
	var/list/center_shot = captured_shots[2]
	var/list/right_shot = captured_shots[3]
	MAHOROACHA_TEST_ASSERT(left_shot["angle"] != center_shot["angle"] && right_shot["angle"] != center_shot["angle"], "The three simultaneous bolts need distinct shotgun angles.")
	UnregisterSignal(ascended, COMSIG_PROJECTILE_FIRER_BEFORE_FIRE)

	var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate, get_step(center, EAST))
	var/previous_integrity = crate.get_integrity()
	var/obj/projectile/mahoroacha_death_bolt/ascended/bolt = allocate(/obj/projectile/mahoroacha_death_bolt/ascended, center)
	MAHOROACHA_TEST_EQUAL(bolt.prehit_pierce(crate), PROJECTILE_PIERCE_NONE)
	bolt.firer = ascended
	bolt.original = crate
	bolt.aim_projectile(crate, ascended)
	bolt.impact(crate)
	MAHOROACHA_TEST_ASSERT(QDELETED(crate) || crate.get_integrity() < previous_integrity, "Ascended bolts must damage obstructing objects.")

	var/mob/living/carbon/human/same_tile = allocate(/mob/living/carbon/human/consistent, get_step(center, SOUTH))
	ascended.forceMove(get_turf(same_tile))
	var/previous_health = same_tile.health
	ascended.repulse_action.cast_on_thing_in_aoe(same_tile, ascended)
	MAHOROACHA_TEST_EQUAL(round(previous_health - same_tile.health, 0.001), 15)
	MAHOROACHA_TEST_EQUAL(same_tile.AmountParalyzed(), 5 SECONDS)
	var/mob/living/carbon/human/nearby = allocate(/mob/living/carbon/human/consistent, get_step(get_turf(ascended), EAST))
	// Isolate direct ability damage from later throw-collision damage.
	nearby.move_resist = INFINITY
	previous_health = nearby.health
	ascended.repulse_action.cast_on_thing_in_aoe(nearby, ascended)
	MAHOROACHA_TEST_EQUAL(round(previous_health - nearby.health, 0.001), 15)
	MAHOROACHA_TEST_EQUAL(nearby.AmountParalyzed(), 2 SECONDS)
	var/obj/structure/closet/crate/loose_object = allocate(/obj/structure/closet/crate, get_step(get_turf(ascended), WEST))
	loose_object.move_resist = INFINITY
	loose_object.set_armor_rating(MELEE, 0)
	previous_integrity = loose_object.get_integrity()
	ascended.repulse_action.cast_on_thing_in_aoe(loose_object, ascended)
	MAHOROACHA_TEST_EQUAL(round(previous_integrity - loose_object.get_integrity(), 0.001), 15)

	// Both Repulse variants must leave same-tile and nearby cockroach subtypes untouched.
	var/mob/living/basic/cockroach/friend = allocate(/mob/living/basic/cockroach, get_turf(ascended))
	var/mob/living/basic/cockroach/sewer/nearby_friend = allocate(/mob/living/basic/cockroach/sewer, get_step(get_turf(ascended), NORTH))
	var/turf/friend_turf = get_turf(nearby_friend)
	for(var/datum/action/cooldown/spell/aoe/repulse/mahoroacha/repulse as anything in list(normal.repulse_action, ascended.repulse_action))
		repulse.cast_on_thing_in_aoe(friend, ascended)
		repulse.cast_on_thing_in_aoe(nearby_friend, ascended)
		MAHOROACHA_TEST_ASSERT(!QDELETED(friend) && !QDELETED(nearby_friend), "Repulse must not kill allied roaches.")
		MAHOROACHA_TEST_EQUAL(friend.health, 1)
		MAHOROACHA_TEST_EQUAL(nearby_friend.health, 2)
		MAHOROACHA_TEST_ASSERT(!friend.IsParalyzed() && !nearby_friend.IsParalyzed(), "Repulse must not paralyze allied roaches.")
		MAHOROACHA_TEST_EQUAL(get_turf(nearby_friend), friend_turf)

	// Normal Repulse retains its native direct damage with the same reduced stun times.
	same_tile.SetParalyzed(0)
	previous_health = same_tile.health
	normal.repulse_action.cast_on_thing_in_aoe(same_tile, ascended)
	MAHOROACHA_TEST_EQUAL(round(previous_health - same_tile.health, 0.001), 5)
	MAHOROACHA_TEST_EQUAL(same_tile.AmountParalyzed(), 5 SECONDS)
	nearby.SetParalyzed(0)
	previous_health = nearby.health
	normal.repulse_action.cast_on_thing_in_aoe(nearby, ascended)
	MAHOROACHA_TEST_EQUAL(nearby.health, previous_health)
	MAHOROACHA_TEST_EQUAL(nearby.AmountParalyzed(), 2 SECONDS)

#undef MAHOROACHA_TEST_ASSERT
#undef MAHOROACHA_TEST_EQUAL

#endif
