#version 330 core

layout (location = 0) in vec2 position;
layout (location = 1) in vec2 texcoord;

uniform uint frame;
uniform uint frame0;
uniform float speed;
uniform ivec2 offset;
// uniform sampler1D noise;

out vec3 texCoord;

float hash(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

void main() {
    const float lifetime = 256.0;

    float x; float x0;
    float y; float y0;
    float i; int iter;
    float time;

    iter = int(floor(float(frame-frame0)*(1.0/lifetime)));

    // // x0 = 2.0*noise[mod(iter+gl_InstanceID  ,noise.length)]-1.0;
    // // y0 = 2.0*noise[mod(iter+gl_InstanceID+1,noise.length)]-1.0;
    x0 = 2.0*hash(float(100*iter+gl_InstanceID));
    y0 = 2.0*hash(x0);

    time = mod(speed*float(frame-frame0),lifetime);

    x = x0 -     max(time,0.91) - offset.x;
    y = y0 + 2.0*max(time,0.91) + offset.y;
    i = float(time > 0.91) + float(time > 0.94) + float(time > 0.97);
    // i = 1.0*(time > 0.91)+1.0*(time>0.94)+1.0*(time>0.97);

    // texCoord = vec3(texcoord,i);
    // gl_Position = vec4((position.x)*1.0/240.0+x, (position.y)*1.0/160.+y, 0.0, 1.0);

    // x0 = hash(float(iter+gl_InstanceID));

    texCoord = vec3(texcoord,0);
    gl_Position = vec4(position.x/32.0, position.y/32.0, 0.0, 1.0);
}