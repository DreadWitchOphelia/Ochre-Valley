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

	projectile_type = /obj/projectile/magic/splitting_arrow
	cast_range = SPELL_RANGE_PROJECTILE
	projectiles_per_fire = 3
	point_cost = 3

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MINOR_PROJECTILE

	invocations = list("Telum Magistri!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = FALSE
	charge_time = CHARGETIME_POKE
	charge_swingdelay_type = SWINGDELAY_NORMAL
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 10 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_MEDIUM

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

/obj/projectile/magic/splitting_arrow
	name = "splitting arrow"
	icon = 'icons/obj/magic_projectiles.dmi'
	icon_state = "arcyne_bolt"
	damage = SPELL_DMG(20)
	damage_type = BRUTE
	nodamage = FALSE
	woundclass = BCLASS_PIERCE
	arcshot = TRUE
	flag = "piercing"
	range = 16
	speed = MAGE_PROJ_SLOW
	guard_deflectable = TRUE
	expose_caster_on_deflect = TRUE
	intdamfactor = SPELL_INTDAM(1)
	spell_damage_scaled = TRUE
	color = "#00a2ff"
	hitsound = 'sound/combat/hits/bladed/genthrust (1).ogg'
	homing_turn_speed = 35
	homing_inaccuracy_max = 12
	var/list/impact_sounds = list('sound/combat/hits/bladed/genthrust (1).ogg', 'sound/combat/hits/bladed/genthrust (2).ogg')

/datum/action/cooldown/spell/projectile/splitting_arrow/cast(atom/cast_on)
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE

	var/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/held_weapon = H.get_active_held_item()
	if(!istype(held_weapon))
		to_chat(H, span_warning("I need my conjured bow in hand!"))
		return FALSE
	. = ..()


/obj/projectile/magic/splitting_arrow/process_homing()
	if(QDELETED(homing_target))
		homing = FALSE
		return FALSE
	if(loc == homing_target)
		qdel(src)
		return FALSE
	var/desired_angle = Get_Angle(src, homing_target)
	var/diff = closer_angle_difference(Angle, desired_angle)
	if(!isnum(diff))
		return FALSE
	setAngle(Angle + CLAMP(diff, -homing_turn_speed, homing_turn_speed))
	return TRUE

/datum/action/cooldown/spell/projectile/splitting_arrow/proc/fire_splitting_arrow(atom/target)
	var/list/volley = list()
	for(var/i in 1 to projectiles_per_fire)
		var/obj/projectile/to_fire = new projectile_type(owner.loc)
		ready_projectile(to_fire, target, owner, i)
		if(istype(to_fire, /obj/projectile/magic/splitting_arrow))
			var/obj/projectile/magic/splitting_arrow = to_fire
			splitting_arrow = volley
			volley += splitting_arrow
		to_fire.fire()
	return TRUE

/datum/action/cooldown/spell/projectile/splitting_arrow/ready_projectile(obj/projectile/to_fire, atom/target, mob/user, iteration)
	. = ..()
	if(istype(to_fire, /obj/projectile/magic/splitting_arrow))
		var/obj/projectile/magic/splitting_arrow = to_fire
		var/mob/living/mark = isliving(target) ? target : pick_arrow_target(user)
		if(mark)
			splitting_arrow.set_homing_target(mark)
			splitting_arrow.original = mark
		splitting_arrow.Angle += ((iteration - (projectiles_per_fire + 1) / 2) * 60)
		if(iteration != (projectiles_per_fire + 1) / 2)
			splitting_arrow.woundclass = null

/datum/action/cooldown/spell/projectile/splitting_arrow/proc/pick_arrow_target(mob/user)
	var/list/mob/living/pool = list()
	for(var/mob/living/M in view(cast_range, user))
		if(M.stat == DEAD)
			continue
		pool += M
	return length(pool) ? pick(pool) : null
