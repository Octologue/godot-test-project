class_name EffectManager
extends Node


func inflict_effect(target:Character,effect:Effect,t_result:BattleTarget,action:BattleActionResult):
	
	if effect is StatusEffect:
		target.add_effect(effect,action.actor)
	
	elif effect is DrainEffect:
		var drain_amount : int = effect.damage_fraction*t_result.damage
		action.actor.heal(drain_amount)

func apply_stat_change(target,effect):
	pass

func tick_effects(actor):
	for effect in actor.effects:
		effect.count -=1
		if effect.count%effect.frequency == 0:
			trigger_effect(actor,effect)
		if effect.count <= 0:
			actor.remove_effect(effect)
		print("EFFECT",effect.title, "TICK")

func trigger_effect(actor:Character,effect:Effect):
	if effect is PoisonEffect:
		actor.damage(effect.amount)
		print("POISON TRIGGER")
