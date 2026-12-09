class_name Utils

#get the facing direction name (for exemple for animation perpuses)
static func vec2_to_direction_name(facing: Vector2) -> String:
	if facing.x > 0: return "right"
	if facing.x < 0: return "left"
	if facing.y > 0: return "down"
	return "up"

static func vec3_to_array(v: Vector3)-> Array:
	return [v.x, v.y, v.z]

static func array_to_vec3(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])
