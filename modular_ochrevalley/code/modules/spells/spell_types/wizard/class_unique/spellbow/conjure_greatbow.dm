/datum/action/cooldown/spell/form_greatbow
	name = "Form Greatbow"
	desc = "Conjure an arcyne greatbow shaped by your will and mana alone. Only one conjured greatbow may exist at a time."
	button_icon = 'icons/mob/actions/mage_ferramancy.dmi'
	button_icon_state = "form_blade"
	spell_color = GLOW_COLOR_ARCANE
	glow_intensity = GLOW_INTENSITY_LOW
	sound = 'sound/combat/weaponr1.ogg'

	click_to_activate = TRUE
	self_cast_possible = TRUE

	primary_resource_type = SPELL_COST_ENERGY
	primary_resource_cost = SPELLCOST_FORM_BLADE

	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	charge_time = CHARGETIME_POKE
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	cooldown_time = 5 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 1
	spell_impact_intensity = SPELL_IMPACT_NONE
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

	var/obj/item/conjured_weapon
	/// Index into forms of the currently-selected weapon.
	var/form_index = 1
	/// Selectable forms, cycled with Shift+G. Each: label, weapon path, invocation.
	var/list/forms = list(
		list("label" = "Greatbow", "weapon" = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/greatbow, "say" = "Forma Arcus!"),
	)

/datum/action/cooldown/spell/form_greatbow/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	var/list/f = forms[form_index]
	var/weapon_type = f["weapon"]
	if(!weapon_type)
		return FALSE

	clear_form_weapons(H)

	if(!H.get_empty_held_indexes())
		to_chat(H, span_warning("I need a free hand to shape it into this form."))
		return FALSE

	if(f["say"])
		invocations = list(f["say"])
	var/obj/item/W = new weapon_type(H.drop_location())
	if(W.max_integrity)
		W.max_integrity = round(W.max_integrity * 0.5)
		W.obj_integrity = W.max_integrity
	W.AddComponent(/datum/component/conjured_item, "#5c7cff", FALSE, H, src)
	H.put_in_hands(W)
	conjured_weapon = W
	return TRUE

/datum/action/cooldown/spell/form_greatbow/proc/clear_form_weapons(mob/living/carbon/human/H)
	for(var/datum/action/cooldown/spell/form_greatbow/form in H.actions)
		if(form.conjured_weapon && !QDELETED(form.conjured_weapon))
			form.conjured_weapon.visible_message(span_warning("[form.conjured_weapon] shimmers and fades away!"))
			qdel(form.conjured_weapon)
		form.conjured_weapon = null
