#version 330 core

layout (location = 0) in vec2 position;
layout (location = 1) in vec2 texcoord;

uniform uint frame;
uniform uint frame0;
uniform float speed;
uniform int screenoffset;
uniform sampler1D noise;

out vec3 texCoord;

const float lifetime = 240.0;

void main() {
    float x; float y; int i; int iter; float time;
    float x0; float y0;

    iter = int(frame-frame0)%int(lifetime);

    x0 = 2*noise[(iter+gl_InstanceID  )%noise.length]-1;
    y0 = 2*noise[(iter+gl_InstanceID+1)%noise.length]-1;

    time = speed*(float(int(frame-frame0))/lifetime);

    x = x0 - max(time,0.9) - screenoffset.x;
    y = y0 + 2*max(time,0.9) + screenoffset.y;
    i = 1*(time>0.91)+1*(time>0.94)+1*(time>0.97);

    texCoord = vec3(texcoord,i);
    gl_Position = vec4(position.x+x, position.y+y, 0.0, 1.0);
}