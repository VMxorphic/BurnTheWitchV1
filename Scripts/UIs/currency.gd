extends Node2D

@onready var amount: Label = $PanelContainer/MarginContainer/HBoxContainer/amount

func _ready() -> void:
	_update_runes(Global.currency)
	Global.currency_changed.connect(_update_runes)


func _update_runes(new_amount: int)  -> void:
	amount.text = "%d" % new_amount
	#print("Runes amount: ", new_amount)
	#print("Amount.text: ", amount.text)
