extends CanvasLayer

const THRESHOLD := 30
const SHADER_CODE := """
shader_type canvas_item;
uniform float strength = 0.0;
void fragment() {
	vec2 uv = UV - vec2(0.5);
	float d = length(uv) * 1.4142;
	float a = smoothstep(0.35, 1.0, d) * strength * 0.8;
	COLOR = vec4(0.28, 0.0, 0.06, a);
}
"""

var _rect: ColorRect
var _mat: ShaderMaterial
var _pulse: Tween


func _ready() -> void:
	layer = 8
	var sh := Shader.new()
	sh.code = SHADER_CODE
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_rect = ColorRect.new()
	_rect.size = Vector2(1152, 648)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.material = _mat
	_rect.visible = false
	add_child(_rect)
	Global.stats_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var active := Global.sanity <= THRESHOLD and not Global.is_over
	_rect.visible = active
	if _pulse:
		_pulse.kill()
		_pulse = null
	if not active:
		return
	
	var base := 0.25 + 0.6 * float(THRESHOLD - Global.sanity) / THRESHOLD
	base = clampf(base, 0.0, 1.0)
	_pulse = create_tween().set_loops()
	_pulse.tween_method(_set_strength, base * 0.7, base, 1.1).set_trans(Tween.TRANS_SINE)
	_pulse.tween_method(_set_strength, base, base * 0.7, 1.1).set_trans(Tween.TRANS_SINE)


func _set_strength(v: float) -> void:
	_mat.set_shader_parameter("strength", v)