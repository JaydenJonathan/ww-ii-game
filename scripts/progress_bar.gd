extends ProgressBar

func _ready():
	# Set the bar to full when the game starts
	print("I am the health bar ")
	value = globl.base_health 
	# Listen for the messenger signal
	globl.base_health_changed.connect(update_bar)
	


func update_bar(new_health):
	print("UI HEARD THE SIGNAL! New health is: ", new_health)
	value = new_health
	if new_health <= 0:
		print("GAME OVER! The base was destroyed!")
		# You can add get_tree().quit() here later to actually end the game
