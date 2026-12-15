/datum/action/cooldown/spell/projectile/splitting_arrow
	button_icon = 'icons/mob/actions/mage_telomancy.dmi'
	name = "Splitting Arrow"
	desc = "Advanced Offensive Magyck, refined over millennium and turned into a true Telomancer's ultimate thesis! Toggle firing mode (Shift+G) while the spell is active: \
	Cascade looses a rapid stream of bolts at a single foe, Seeker sends homing orbs that pass harmlessly through all but their mark, and Soulshot fires a piercing beam through several foes."
	button_icon_state = "arcyne_bolt"
	sound = 'sound/magic/vlightning.ogg'
	spell_color = GLOW_COLOR_ARCANE
	glow_intensity = GLOW_INTENSITY_MEDIUM
	attunement_school = ASPECT_NAME_TELOMANCY

	projectile_type = /obj/projectile/magic/greater_arcyne_bolt/flurry
	cast_range = SPELL_RANGE_PROJECTILE
	point_cost = 3

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MINOR_PROJECTILE

	invocations = list("Telum Magistri!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_POKE
	charge_swingdelay_type = SWINGDELAY_NORMAL
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 7.5 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_MEDIUM

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

	modes = list(
		list("name" = "Seeker", "tag" = "SEEK", "fire" = "homing", "proj" = /obj/projectile/magic/seeker_orb/greater, "per_fire" = 5, "cost" = SPELLCOST_MINOR_PROJECTILE, "cooldown" = 5.5 SECONDS, "charge" = CHARGETIME_POKE, "slowdown" = CHARGING_SLOWDOWN_SMALL, "color" = "#00ccff", "sound" = 'sound/magic/vlightning.ogg', "invocation" = "Sequere, Telum!", "icon" = "seeker"),
	)

/datum/action/cooldown/spell/projectile/arcyne_volley/get_impact_turfs(atom/center)
	. = list()
	var/turf/start = get_turf(owner)
	var/turf/epicenter = get_turf(center)
	if(!start || !epicenter || start == epicenter)
		return
	switch(modes[current_mode]["fire"])
		if("homing")
			return
		if("single")
			epicenter = get_turf_in_angle(Get_Angle(start, epicenter), start, cast_range) || epicenter
	. = getline(start, epicenter)
	. -= start

/datum/action/cooldown/spell/projectile/arcyne_volley/fire_projectile(atom/target)
	switch(modes[current_mode]["fire"])
		if("homing")
			return fire_seeker_volley(target)
	return ..()

/datum/action/cooldown/spell/projectile/arcyne_volley/proc/fire_seeker_volley(atom/target)
	var/list/volley = list()
	for(var/i in 1 to projectiles_per_fire)
		var/obj/projectile/to_fire = new projectile_type(owner.loc)
		ready_projectile(to_fire, target, owner, i)
		if(istype(to_fire, /obj/projectile/magic/seeker_orb/greater))
			var/obj/projectile/magic/seeker_orb/greater/orb = to_fire
			orb.volley = volley
			volley += orb
		to_fire.fire()
	return TRUE

/datum/action/cooldown/spell/projectile/arcyne_volley/ready_projectile(obj/projectile/to_fire, atom/target, mob/user, iteration)
	. = ..()
	if(istype(to_fire, /obj/projectile/magic/seeker_orb))
		var/obj/projectile/magic/seeker_orb/orb = to_fire
		var/mob/living/mark = isliving(target) ? target : pick_seeker_target(user)
		if(mark)
			orb.set_homing_target(mark)
			orb.original = mark
		orb.Angle += ((iteration - (projectiles_per_fire + 1) / 2) * 60)
		if(iteration != (projectiles_per_fire + 1) / 2)
			orb.woundclass = null

/datum/action/cooldown/spell/projectile/arcyne_volley/proc/pick_seeker_target(mob/user)
	var/list/mob/living/pool = list()
	for(var/mob/living/M in view(cast_range, user))
		if(M.stat == DEAD)
			continue
		pool += M
	return length(pool) ? pick(pool) : null

/datum/action/cooldown/spell/projectile/arcyne_volley/get_spell_statistics(mob/living/user)
	var/list/stats = ..()
	for(var/i in stats.Copy())
		if(findtext(i, "Damage:") || findtext(i, "Arc Mode"))
			stats -= i
	stats += span_info("Seeker (3x20 homing, marks)")
	return stats

/obj/projectile/magic/seeker_orb/greater
	damage = SPELL_DMG(15)
	flag = "piercing"
	woundclass = BCLASS_PIERCE
	speed = 5
	hitsound = 'sound/combat/hits/bladed/genthrust (1).ogg'
	impact_sounds = list('sound/combat/hits/bladed/genthrust (1).ogg', 'sound/combat/hits/bladed/genthrust (2).ogg')
	var/list/volley

/obj/projectile/magic/seeker_orb/greater/on_guard_deflect(mob/living/defender, silent = FALSE)
	var/mob/living/caster = firer
	var/list/flight = volley
	. = ..()
	if(!isliving(caster) || QDELETED(caster) || !flight)
		return
	for(var/obj/projectile/magic/seeker_orb/greater/orb in flight)
		if(QDELETED(orb))
			continue
		orb.firer = defender
		orb.original = caster
		orb.set_homing_target(caster)
