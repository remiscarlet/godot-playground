extends CharacterBody2D
class_name Actor

@export_group("Targets")
@export var desired_marker: Marker2D
@export var target_marker: Marker2D

@export_group("Movement")
@export var speed: float = 220.0
@export var arrive_distance: float = 10.0

@export_group("Avoidance")
@export var avoidance_radius: float = 8.0
@export var neighbor_distance: float = 120.0
@export var max_neighbors: int = 10
@export var time_horizon: float = 1.0

@export_group("Debug")
@export var debug_print: bool = false

@onready var agent: NavigationAgent2D = $NavigationAgent2D

var _desired_velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
    if desired_marker != null:
        global_position = desired_marker.global_position
        # Teleporting requires resetting the internal avoidance sim velocity.
        agent.set_velocity_forced(Vector2.ZERO)

    # agent.avoidance_enabled = true
    # agent.radius = avoidance_radius
    # agent.neighbor_distance = neighbor_distance
    # agent.max_neighbors = max_neighbors
    # agent.time_horizon = time_horizon
    # agent.max_speed = speed

    agent.velocity_computed.connect(_on_velocity_computed)

    agent.set_target_position(target_marker.global_position)

func _physics_process(_delta: float) -> void:
    # Same safety guard as the official template.
    if NavigationServer2D.map_get_iteration_id(agent.get_navigation_map()) == 0:
        return

    if target_marker == null:
        _desired_velocity = Vector2.ZERO
        agent.set_velocity(Vector2.ZERO)
        return

    var to_target := target_marker.global_position - global_position
    if to_target.length() <= arrive_distance:
        _desired_velocity = Vector2.ZERO
        agent.set_velocity(Vector2.ZERO)
        return

    _desired_velocity = to_target.normalized() * speed
    agent.set_velocity(_desired_velocity)

func _on_velocity_computed(safe_velocity: Vector2) -> void:
    if debug_print:
        print("desired=", _desired_velocity, " safe=", safe_velocity)

    velocity = safe_velocity
    move_and_slide()
