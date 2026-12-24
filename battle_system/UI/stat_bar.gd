extends Control
var character : Character
var is_hp : bool

func init_bar(_character):
	character = _character
	if is_hp:
		$ProgressBar.max_value = character.HP
	else:
		$ProgressBar.max_value = character.SP
	
func update_bar():
	if is_hp :
		print(character.hp)
		$ProgressBar.value = character.hp
		$Label.text = "HP " + str(character.hp) + "/" + str(character.HP)
	else:
		$ProgressBar.value = character.sp
		$Label.text = "SP " + str(character.sp) + "/" + str(character.SP)
