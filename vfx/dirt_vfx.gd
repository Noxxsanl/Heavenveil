class_name DirtVfx
extends Node3D
## Đất tung lên khi chìm xuống, trồi lên, và vệt đất trên đường đi ngầm của Độn Thổ.

@onready var _burst: GPUParticles3D = %Burst
@onready var _trail: GPUParticles3D = %Trail


func burst() -> void:
	_burst.restart()


func trail(on: bool) -> void:
	_trail.emitting = on
