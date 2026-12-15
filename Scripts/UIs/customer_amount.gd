extends Node2D

@onready var amount: Label = $PanelContainer/MarginContainer/HBoxContainer/amount


func _ready() -> void:
	_update_customer_amount(Global.customers_allowed_per_day)
	Global.customer_amount_changed.connect(_update_customer_amount)


func _update_customer_amount(new_amount: int)  -> void:
	amount.text = "%d" % new_amount
	print("Updated customer amount: ", Global.customers_allowed_per_day)
