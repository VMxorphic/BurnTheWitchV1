extends Node2D


func _on_continue_pressed() -> void:
	print("Button was pressed")
	
	#after pressing the button it signals a day has passed
	Global.day += 1
	if Global.day % 5 == 0:
		Global.week += 1
	
	#Reupdate the customers allowed per day variable
	var amount = 1 + int(round(Global.week*1.5))
	Global._update_customer_amount(-amount)
	print("new customers allowed per day: ", Global.customers_allowed_per_day)
	Global.total_customers_served = 0
	
	Global.day_passed_button_pressed.emit()
	
	SceneManager.switch_scene(SceneManager.kitchen)
