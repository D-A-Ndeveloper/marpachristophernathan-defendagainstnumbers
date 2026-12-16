extends PathFollow2D

signal base_damage(damage)
signal enemy_killed(reward)
signal enemy_removed

var money_reward = 20
var speed = 130
var hp = 40
var base_getsdamaged = 20

var removed = false

@onready var health_bar = get_node("HealthBar")

func _ready():
	health_bar.max_value = hp
	health_bar.value = hp

	
func _physics_process(delta):
	if progress_ratio >= 1.0 and not removed:
		base_damage.emit(base_getsdamaged)
		enemy_removed.emit()
		queue_free()
		
	move(delta)

func move(delta):
	set_progress(get_progress() + speed * delta)
	

func on_hit(damage):
	hp -= damage
	health_bar.value = hp
	if hp <= 0:
		on_destroy()
		
func on_destroy():
	if removed:
		return
	removed = true
	enemy_killed.emit(money_reward)
	enemy_removed.emit()
	self.queue_free()
	
	
