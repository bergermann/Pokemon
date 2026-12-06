#version 330 core

layout (location = 0) in vec2 position;
layout (location = 1) in vec2 texcoord;

uniform uint frame;
uniform uint frame0;
uniform float speed;
uniform ivec2 screenoffset;
uniform sampler1D noise;

out vec3 texCoord;

const float lifetime = 256.0;

void main() {
    float x; float x0;
    float y; float y0;
    float i; int iter;
    float time;

    iter = int(floor(float(frame-frame0)*(1.0/lifetime)));

    x0 = 2.0*noise[mod(iter+gl_InstanceID  ,noise.length)]-1.0;
    y0 = 2.0*noise[mod(iter+gl_InstanceID+1,noise.length)]-1.0;

    time = mod(speed*float(frame-frame0),lifetime);

    x = x0 -     max(time,0.91) - screenoffset.x;
    y = y0 + 2.0*max(time,0.91) + screenoffset.y;
    i = 1.0*(time>0.91)+1.0*(time>0.94)+1.0*(time>0.97);

    texCoord = vec3(texcoord,i);
    gl_Position = vec4(position.x+x, position.y+y, 0.0, 1.0);
}