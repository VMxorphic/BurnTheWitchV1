extends Node2D

var in_tween: Tween
var food_recieved: Array=[]
var order_range = randi_range(1,2)

@onready var sprite_2d: Sprite2D = %Sprite2D
@onready var collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var line_spot_1: Marker2D = %LineSpot1
@onready var out_marker_2d: Marker2D = %OutMarker2D
@onready var speech_bubble_marker_2d: Marker2D = %SpeechBubbleMarker2D

@onready var customer_base: Node2D = $"."

const grey_neutral = preload("res://Assets/Customers/Grey/grey_neutral.png")
const kitsune_neutral = preload("res://Assets/Customers/Kitsune/kitsune_neutral.png")
const cerberus_neutral = preload("res://Assets/Customers/Cerberus/Cerberus.png")
const opossum_neutral = preload("res://Assets/Customers/opossum/Opossum_neutral.png")

const customer_sprites: Array = [grey_neutral, kitsune_neutral, cerberus_neutral, opossum_neutral]
var current_customer = null
const customer_order_options: Array = ["_order", "_order_2"]

#var week = int((DayNightCycleManager.time/ DayNightCycleManager.GAME_MINUTE_DURATION)/DayNightCycleManager.MINUTES_PER_DAY)
var customers_allowed_per_day = Global.customers_allowed_per_day
var total_customers_served = Global.total_customers_served

func _ready() -> void:
	_spawn_customer()
	Global.day_passed_button_pressed.connect(_update_internal_customer_variables)

func _spawn_customer() -> void:
	if total_customers_served < customers_allowed_per_day:
		Global.order.clear()
		food_recieved.clear()

		sprite_2d.texture = customer_sprites.pick_random()
		current_customer = sprite_2d.texture.resource_path.get_file().trim_suffix(".png").trim_suffix("_neutral")
		#print("the current customer is ", current_customer)
		Global.current_customer = current_customer
		
		#change hitbox size depending on customer
		if Global.current_customer == "Opossum":
			collision_shape_2d.scale = Vector2(1,1)
			sprite_2d.scale = Vector2(0.1,0.1)
		else:
			collision_shape_2d.scale = Vector2(1,1)
			sprite_2d.scale = Vector2(0.07,0.07)
			


		if Global.line_spot_1_occupied == false:
			#gets a random order, 1 to x items
			print("Spawned customer")
			for i in range(order_range):
				Global.order.append(Global.completed_recipes.pick_random())
			
			print("Order is:", Global.order)
			Global.food_still_needed.append_array(Global.order)
			
			await _in_tween()
			await _inital_timeline()
			Global.line_spot_1_occupied = true
			total_customers_served += 1
	
	elif total_customers_served == customers_allowed_per_day:
		SceneManager.switch_scene(SceneManager.day_passed)
		


#After a new day passes the customer varibles will update
func _update_internal_customer_variables():
	customers_allowed_per_day = Global.customers_allowed_per_day
	total_customers_served = Global.total_customers_served
	
	#Spawn a new customer
	_spawn_customer()


func _inital_timeline():
	#Dialogic
	var layout = Dialogic.Styles.load_style("text_bubble_style")
	var character_resource = load("res://Dialogic/Characters/character_test.dch")
	layout.register_character(character_resource, speech_bubble_marker_2d)
	
	
	Dialogic.start(current_customer.to_lower() + customer_order_options.pick_random())
	#print("timeline started ", current_customer.to_lower() + "_order")
 
	await Dialogic.timeline_ended

func _in_tween():
	#in tween
	if Global.line_spot_1_occupied == false:
		if in_tween: in_tween.kill() #if tween exists kill it
		in_tween = create_tween().set_parallel(true)
		in_tween.tween_property(sprite_2d, "position", line_spot_1.position, 1.0)
		#in_tween.tween_property(collision_shape_2d, "position", line_spot_1.position, 1.0)
		await in_tween.finished
		

func _out_tween():
	#out tween
	if in_tween: in_tween.kill() #if tween exists kill it
	in_tween = create_tween().set_parallel(true)
	in_tween.tween_property(sprite_2d, "position", out_marker_2d.position, 1.2)
	#in_tween.tween_property(collision_shape_2d, "position", out_marker_2d.position, 1.2)
	
	await in_tween.finished
	
	Global.line_spot_1_occupied = false
	customer_base.position = Vector2(86,0)
	_spawn_customer()


func _on_customer_hitbox_entered(body: RigidBody2D) -> void:
	print("Customer hitbox entered: ", body.get_recipe_name())
	
	if body.has_method("get_recipe_name"):
		if body.get_recipe_name() in Global.completed_recipes:
			if body.get_recipe_name() in Global.food_still_needed:
				food_recieved.append(str(body.get_recipe_name()))
				food_recieved.sort()
				Global.order.sort()
				body.queue_free()
				Global.food_still_needed.erase(body.get_recipe_name())
				
				#Currency 
				Global._add_runes(5)
				
				print("food_recieved: ", food_recieved)

			if food_recieved == Global.order:
				Dialogic.start(current_customer.to_lower() + "_right")
				Global._update_customer_amount(1)
				await Dialogic.timeline_ended
				_out_tween()

			elif body.get_recipe_name() not in Global.order:
				print("food_recieved: ", food_recieved, " Global.order: ", Global.order)
				Dialogic.start(current_customer.to_lower() + "_wrong")


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if Input.is_action_just_pressed("click"):
		Dialogic.start(current_customer.to_lower() + "_restate")
		await Dialogic.timeline_ended
