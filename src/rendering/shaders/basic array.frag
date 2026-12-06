#version 330 core

uniform sampler2DArray tex;

in vec3 texCoord;
out vec4 FragColor;

void main() {
    FragColor = texture(tex,texCoord);
}