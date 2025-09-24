shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.5, 0.8, 1.0); // Rosa
uniform float outline_width : hint_range(0, 10) = 2.0;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    float alpha = tex_color.a;

    // Detecta bordas
    float outline_alpha = 0.0;
    outline_alpha += texture(TEXTURE, UV + vec2(outline_width / 100.0, 0.0)).a;
    outline_alpha += texture(TEXTURE, UV - vec2(outline_width / 100.0, 0.0)).a;
    outline_alpha += texture(TEXTURE, UV + vec2(0.0, outline_width / 100.0)).a;
    outline_alpha += texture(TEXTURE, UV - vec2(0.0, outline_width / 100.0)).a;

    outline_alpha = min(outline_alpha, 1.0);

    // Aplica a borda
    if (outline_alpha > 0.0 && alpha == 0.0) {
        COLOR = outline_color;
    } else {
        COLOR = tex_color;
    }
}
