shader_type canvas_item;

// COLOR CONSTANTS - NOT NORMALIZED
const vec3 ORANGE_OUTLINE  = vec3(145, 112, 78); // #91704E
const vec3 ORANGE_INLINE  = vec3(206, 147, 87); // #CE9357
const vec3 BLUE_OUTLINE  = vec3(91, 135, 157); // #5B879D
const vec3 BLUE_INLINE  = vec3(105, 164, 197); // #69A4C4
const vec3 GREEN_OUTLINE  = vec3(112, 160, 115); // #70A073
const vec3 GREEN_INLINE  = vec3(138, 189, 142); // #8ABD8E

const vec3 OUTLINE_COLOR = vec3(255, 255, 255); // #FFFFFF

// Shader State
uniform bool is_outline = false;

bool is_in_array(vec3 target, vec3 arr[3], float tolerance) {
	for (int i = 0; i < arr.length(); i++) {
		if (distance(target, arr[i]) < tolerance){
			return true;
		}
	}
	return false;
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec4 color = texture(TEXTURE, UV);
	vec3 normalized_outline_colors[3] = vec3[](
		ORANGE_OUTLINE / vec3(255),
		BLUE_OUTLINE / vec3(255),
		GREEN_OUTLINE / vec3(255)
	);
	
	if (is_in_array(color.rgb, normalized_outline_colors, 0.01) && is_outline) {
		color.rgb = OUTLINE_COLOR / vec3(255);
	}
	
	COLOR = color;
}
