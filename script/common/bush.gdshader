shader_type canvas_item;

uniform float phase_offset;

void vertex() {
    float strength = (1.0 - UV.y);
    VERTEX.x += sin(TIME + phase_offset + VERTEX.y) * 2.0 * strength;
}