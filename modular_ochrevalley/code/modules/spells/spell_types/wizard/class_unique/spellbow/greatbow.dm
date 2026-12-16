/datum/intent/shoot/bow/conjured
	name = "shoot"
	charging_slowdown = 4

/datum/intent/shoot/bow/conjured/arc
	name = "arc shot"
	desc = "Fires the shot in an arc that allows it to passes through mob in the way. Will also tracks the target IF you have your cursor over them. This also allows you to aims at a target above or below."
	icon_state = "inarc"
	charging_slowdown = 4

/datum/intent/shoot/bow/conjured/arc/arc_check()
	return TRUE

/datum/intent/shoot/bow/conjured/lance
	name = "lance"
	icon_state = "inlance"
	desc = "Fires a powerful, piercing arcyne lance that passes through mobs in the way indiscriminately, up to 5 of them without damage reduction."
	chargetime = 3 SECONDS
	no_early_release = TRUE
	charging_slowdown = 5

/obj/item/ammo_casing/caseless/rogue/arrow/iron/conjured
	name = "arcyne broadhead"
	color = GLOW_COLOR_ARCANE
	projectile_type = /obj/projectile/bullet/reusable/arrow/iron/conjured
	icon_state = "paint_arrow"

/obj/projectile/bullet/reusable/arrow/iron/conjured
	color = GLOW_COLOR_ARCANE
	trains_ranged_skill = FALSE
	armor_penetration = PEN_NONE
	damage = 35
	embedchance = 0
	icon_state = "paint_arrow"

/obj/projectile/bullet/reusable/arrow/iron/conjured/on_hit()
	. = ..()
	qdel(dropped)

/obj/projectile/bullet/reusable/arrow/iron/conjured/handle_drop()
	qdel(dropped)
	return

/obj/item/ammo_box/magazine/internal/shot/bow/conjured
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron/conjured
	start_empty = FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow
	name = "arcyne greatbow"
	desc = "A longbow of condensed arcyne light. It draws on the wielder's own energy in place of arrows, looses with a heavy and deliberate pull, and is far too unwieldy to fire on the move."
	icon_state = "paintbow"
	color = GLOW_COLOR_ARCANE
	minstr = 0
	associated_skill = /datum/skill/combat/bows
	ranged_skill = /datum/skill/combat/bows
	mag_type = /obj/item/ammo_box/magazine/internal/shot/bow/conjured
	spill_ammo_on_drop = FALSE
	possible_item_intents = list(
		/datum/intent/shoot/bow/conjured,
		/datum/intent/shoot/bow/conjured/arc,
	//	/datum/intent/shoot/bow/conjured/lance,
		INTENT_GENERIC,
		)
	var/reload_cost = 5
	var/lance_energy = 20
	var/reload_time = 2 SECONDS
	var/reloading = FALSE
	var/lance_cooldown = 10 SECONDS
	COOLDOWN_DECLARE(lance_cd)

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/can_quick_load(mob/user)
	to_chat(user, span_warning("[src] will not take any arrows from a normal quiver."))
	return FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Its draw answers to my <b>Arcyne Armament</b>, not any common archer's training.")

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/Initialize(mapload)
	. = ..()
	chamber_round()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	/*if(istype(user.used_intent, /datum/intent/shoot/bow/conjured/lance))
		if(!COOLDOWN_FINISHED(src, lance_cd))
			balloon_alert(user, "Lance CD:[CEILING(COOLDOWN_TIMELEFT(src, lance_cd) * 0.1, 1)]s remaining")
			return FALSE
		if(user.energy < lance_energy)
			to_chat(user, span_warning("I haven't the arcyne energy to loose the lance!"))
			return FALSE
		user.energy_add(-lance_energy)
		COOLDOWN_START(src, lance_cd, lance_cooldown)
		fire_lance(target, user)
		return TRUE
	*/
	if(!chambered)
		if(!reloading)
			start_reload()
		to_chat(user, span_warning("My greatbow has not yet conjured its next arrow!"))
		return FALSE
	. = ..()
	if(!chambered && !reloading)
		start_reload()
	return .

/* /obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/proc/fire_lance(atom/target, mob/living/user)
	user.Immobilize(1 SECONDS)
	playsound(get_turf(user), 'sound/magic/soulshot.ogg', 80, TRUE)
	var/obj/projectile/magic/arcyne_lance/greatbow/P = new(get_turf(user))
	P.firer = user
	P.preparePixelProjectile(target, user)
	P.fire()
*/
/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/proc/start_reload()
	if(reloading)
		return
	reloading = TRUE
	addtimer(CALLBACK(src, PROC_REF(finish_reload)), reload_time)

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow/proc/finish_reload()
	if(QDELETED(src) || !magazine)
		reloading = FALSE
		return
	var/mob/living/holder = isliving(loc) ? loc : null
	if(holder && holder.energy < reload_cost)
		addtimer(CALLBACK(src, PROC_REF(finish_reload)), reload_time)
		return
	reloading = FALSE
	if(holder)
		holder.energy_add(-reload_cost)
	if(!chambered && !magazine.ammo_count())
		magazine.give_round(new /obj/item/ammo_casing/caseless/rogue/arrow/iron/conjured(magazine))
	chamber_round()
	update_icon()
	if(holder)
		playsound(loc, 'sound/foley/nockarrow.ogg', 50, TRUE)
