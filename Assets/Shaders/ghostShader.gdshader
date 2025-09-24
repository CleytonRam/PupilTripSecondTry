shader_type canvas_item;

uniform vec4 ghost_color : source_color = vec4(1.0, 0.5, 0.8, 0.7); // Rosa transparente
uniform float time_effect : hint_range(0, 1) = 0.0;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Efeito de dissipação baseado no tempo
    float wave = sin(TIME * 5.0 + UV.x * 10.0) * 0.1;
    
    if (tex_color.a > 0.1) {
        COLOR = ghost_color;
        COLOR.a *= (1.0 - time_effect) * (0.8 + wave);
    } else {
        COLOR = vec4(0.0);
    }
}
