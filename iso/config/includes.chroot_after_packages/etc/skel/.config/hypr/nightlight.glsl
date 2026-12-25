#version 300 es
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 color = texture(tex, v_texcoord);
    color.rgb *= vec3(1.0, 0.85, 0.65);
    fragColor = color;
}
