shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(1.0, 0.5, 0.8, 1.0); // Rosa
uniform float glow_intensity : hint_range(0, 5) = 1.5;
uniform float glow_spread : hint_range(0, 2) = 0.5;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Cria um efeito de glow
    if (tex_color.a > 0.0) {
        COLOR = mix(tex_color, glow_color, glow_spread) * glow_intensity;
    } else {
        COLOR = tex_color;
    }
}