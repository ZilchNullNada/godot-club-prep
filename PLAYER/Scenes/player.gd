extends CharacterBody2D
@onready var collisionshape2d: CollisionShape2D = $CollisionShape2D
@onready var playersprite: Sprite2D = $PlayerSprite
@export var speed = 300.0			## Player Move Speed
@export var lunge_v_velocity = -200.0 ## Height of Lunge
@export var tile_length = 32	## Size of Tiles Withing your tilemap
@export var  lunge_distance= 4  ## Number of tiles thrown, this is proportional with Tile Length
@export var air_friction = 0.10 ## Based on Ground Friction where Air Friction of 1 is equal with Ground Friction
@onready var climbtriger: RayCast2D = $climbtriger
@onready var aboveclear: RayCast2D = $aboveclear
@onready var slidetriger: RayCast2D = $slidetriger
@onready var slidetimer: Timer = $slidetimer

var facing = 1
var lunged = false
var prepos_y = 0

func _ready() -> void:
	prepos_y = 0
	lunge_v_velocity = -lunge_v_velocity


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("left", "right")
	
	if playersprite.flip_h == false:
		facing = 1
	else:
		facing = -1

	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		lunged = false

	# Handle jump.
	if Input.is_action_just_pressed("lunge") and not lunged:
		prepos_y = position.y
		lunged = true
		velocity.y = -300
		velocity.x = facing * 500
		
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	elif direction:
		
		if direction == 1:
			playersprite.flip_h = false
		else:
			playersprite.flip_h = true
		if not lunged:
			velocity.x = direction * speed
	elif is_on_floor():
		if (prepos_y > position.y):
			if slidetimer.is_stopped():
				slidetimer.start(1)
			if slidetimer.time_left>0:
				velocity.x = move_toward(velocity.x, 0, speed*0.03)
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
		
	if lunged:
		velocity.x = move_toward(velocity.x, 0, speed*0.01)

	move_and_slide()
