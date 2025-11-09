extends Resource
class_name Interpolator

signal finished

@export var duration: float = 0.5
@export var ease: Tween.EaseType = Tween.EaseType.EASE_OUT
@export var transition: Tween.TransitionType = Tween.TransitionType.TRANS_EXPO

var _tween: Tween

static func create(tween_duration: float, tween_ease: Tween.EaseType, tween_transition: Tween.TransitionType) -> Interpolator:
	var new_tween: Interpolator = Interpolator.new()
	new_tween.duration = tween_duration
	new_tween.ease = tween_ease
	new_tween.transition = tween_transition
	return new_tween

static func instant():
	return Interpolator.create(0, Tween.EASE_OUT, Tween.TRANS_LINEAR)
	
static func expo_out(tween_duration: float) -> Interpolator:
	return create(tween_duration, Tween.EASE_OUT, Tween.TRANS_EXPO)
	
static func expo_in(tween_duration: float) -> Interpolator:
	return create(tween_duration, Tween.EASE_IN, Tween.TRANS_EXPO)
	
static func cubic_out(tween_duration: float) -> Interpolator:	
	return create(tween_duration, Tween.EASE_OUT, Tween.TRANS_CUBIC)

static func quart_in_out(tween_duration: float) -> Interpolator:
	return create(tween_duration, Tween.EASE_IN_OUT, Tween.TRANS_QUART)
	
static func quart_in(tween_duration: float) -> Interpolator:
	return create(tween_duration, Tween.EASE_IN, Tween.TRANS_QUART)
	
static func linear(tween_duration: float) -> Interpolator:
	return create(tween_duration, Tween.EASE_IN_OUT, Tween.TRANS_LINEAR)

func tween(target: Object, property_name: String, final_value: Variant) -> Interpolator:
	_tween = Global.create_tween()
	_tween.set_ease(ease)
	_tween.set_trans(transition)
	_tween.tween_property(target, property_name, final_value, duration)
	_tween.finished.connect(func(): finished.emit())

	return self

func get_tween() -> Tween:
	return _tween
	
func kill() -> void:
	if _tween != null:
		_tween.kill()

func step(to: float) -> void:
	if _tween != null:
		_tween.custom_step(to)
