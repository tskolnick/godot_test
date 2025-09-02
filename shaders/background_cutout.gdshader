shader_type canvas_item;

uniform vec2 window_center = vec2(0.0, 0.0);
uniform vec2 window_size = vec2(200.0, 500.0);

void fragment() {
	vec2 pixel_pos = UV * 800.0; // Assuming 800x600 screen
	vec2 center = window_center + vec2(400.0, 300.0); // Center of screen
	
	// Check if we're inside the window area
	if (abs(pixel_pos.x - center.x) < window_size.x/2.0 && 
		abs(pixel_pos.y - center.y) < window_size.y/2.0) {
		// Inside window - make transparent
		COLOR.a = 0.0;
	} else {
		// Outside window - keep blue background
		COLOR = vec4(0.2, 0.4, 0.8, 1.0);
	}
} 