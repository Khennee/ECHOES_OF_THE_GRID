extends TextureRect

@export var float_amplitude: float = 15.0
@export var float_duration: float = 6.0

var initial_position: Vector2
var elapsed_time: float = 0.0


func _ready() -> void:
	initial_position = position


func _process(delta: float) -> void:
	elapsed_time += delta

	position.y = initial_position.y + sin(elapsed_time * TAU / float_duration) * float_amplitude
