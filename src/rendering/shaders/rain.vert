#version 330 core

layout (location = 0) in vec2 position;
layout (location = 1) in vec2 texcoord;

uniform uint frame;
uniform uint frame0;
uniform float speed;
uniform ivec2 offset;

out vec3 texCoord;

float hash(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float m(float x) {
    return x-floor(x)*sign(x);
}

void main() {
    const float lifetime = 30.0;

    float f = float(frame-frame0)-301.0*hash(float(gl_InstanceID));
    float iter = int(floor(f*(1.0/lifetime)));
    float time = 1.0-m(speed*f*(1.0/lifetime));
    float i = float(time < 0.3) + float(time < 0.2) + float(time < 0.1);
    
    float x0 = 256.0*hash(float(256*iter+gl_InstanceID))-128.0;
    float y0 = 192.0*hash(x0)-96.0;

    float x = x0 +     128.0*max(time-0.3,0.0); 
          x = mod(x+128.0+float(offset.x),256.0)-128.0; 
    float y = y0 + 2.0*128.0*max(time-0.3,0.0);
        //   y = mod(y+96.0-float(offset.y),192.0)-96.0;

    texCoord = vec3(texcoord,i);
    gl_Position = vec4((-8.0*position.x+x)/120.0, (-16.0*position.y+y)/80.0, 0.0, 1.0);
}