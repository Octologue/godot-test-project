class_name ActionManager
extends Node

@export var effect_manager : EffectManager
var action_result : BattleActionResult


#region CREATE ACTION RESULT

func create_action_result(actor:Character, move: Move, targets: Array[Character]):
	action_result = BattleActionResult.new()
	action_result.actor = actor
	action_result.move = move
	
	if is_sp_enough(actor,move) == false:
		action_result.enough_sp = false
		return action_result
	else:
		action_result.enough_sp = true
	
	for target in targets:
		var target_result = BattleTarget.new()
		target_result.target = target
		move_compute(target_result,actor,move)
		action_result.targets.append(target_result)
	
	return action_result

func is_sp_enough(actor:Character,move:Move):
	if move.sp_cost >= actor.sp:
		return false
	else:
		return true

func move_compute(target_result:BattleTarget,actor:Character,move:Move):
	if randf() <= move.accuracy:
		target_result.missed = false

		if move is AttackMove:
			attack_character(target_result,actor,move)
		elif move is HealMove:
			heal_character(target_result,move)
		elif move is StatusMove:
			proc_character(target_result,move)
	else:
		target_result.missed = true

func attack_character(target_result:BattleTarget,actor:Character,move:AttackMove):

	target_result.damage = damage_compute(target_result,actor,move)
	for move_effect in move.effects:
		if randf() <= move_effect.proc :
			target_result.effects.append(move_effect.effect)
	if target_result.damage > target_result.target.hp:
		target_result.kill = true
	
func damage_compute(target_result:BattleTarget,actor:Character,move:AttackMove):
	var damage := 0
	var target = target_result.target
	if move.category == move.Category.MELEE:
		damage = (move.power * actor.matk) / target.mdef
	elif move.category == move.Category.RANGED:
		damage = (move.power * actor.ratk) / target.rdef
	
	damage = damage * randf_range(0.9,1.1)\
	 * get_type_modifier(target_result,move)\
	 * get_stab(actor,move)\
	 * get_crit_modifier(target_result)
	return damage

func get_crit_modifier(target_result:BattleTarget):
	if randf() <= 0.05:
		target_result.crit = true
		return 1.5
	else:
		target_result.crit = false
		return 1

func get_type_modifier(target_result:BattleTarget,move:AttackMove):
	var target = target_result.target
	if move.type in target.weaknesses:
		target_result.weakness = target_result.Weakness.WEAK
		return 1.5
	elif move.type in target.resistances:
		target_result.weakness = target_result.Weakness.RESIST
		return 0.5
	else:
		target_result.weakness = target_result.Weakness.NEUTRAL
		return 1

func get_stab(actor:Character,move:AttackMove):
	if move.type == actor.attack_type:
		action_result.stab = true
		return 1.5
	else:
		action_result.stab = false
		return 1

func heal_character(target_result:BattleTarget,move:HealMove):
	var heal_amount = max(move.amount , target_result.target.HP)
	target_result.damage = -heal_amount

func proc_character(target_result:BattleTarget,move:StatusMove):
	for move_effect in move.effects:
		if randf() <= move_effect.proc :
			target_result.effects.append(move_effect.effect)

#endregion

func resolve_action(action : BattleActionResult):
	
	for t_result in action.targets:
		
		if t_result.missed :
			print("missed")
			return
		
		action.actor.use_sp(action.move.sp_cost)
		
		if t_result.damage < 0:
			t_result.target.damage(t_result.damage)
		else:
			t_result.target.heal(t_result.damage)

		if t_result.effects.is_empty()==false:
			for effect in t_result.effects:
				effect_manager.inflict_effect(t_result.target,effect.duplicate(),t_result,action)
		
		
