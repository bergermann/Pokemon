#version 330 core

layout (location = 0) in vec2 position;
// layout (location = 1) in vec2 texcoord;

uniform uint frame;
uniform uint frame0;
uniform float speed;
uniform ivec2 offset;

out vec4 color;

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
    float h = hash(float(gl_InstanceID+int(frame0))+0.11);
    float lifetime = 360.0*(0.95+0.1*h);
    float size = ceil(2.0-1.25*h);

    float f = float(frame-frame0)-11.1*lifetime*hash(h);
    int   iter = int(floor(f/lifetime));
    float time = 1.0-m(speed*f/lifetime);
    
    float x0 = 256.0*hash(1.1*float(512*iter+gl_InstanceID+int(frame0)));
    float y0 = 192.0*hash(x0)-96.0;

    float t = max(time-0.3,0.0);
    float x = x0 + 16.0*sin(2.1*t+y0) + 2.0*sin(8.0*t) - 30.0*size*t;
          x = mod(x+128.0+float(offset.x),256.0)-128.0;
    float y = y0 + 2.0*128.0*t + 16.0*sin(7.7*t+x0);
          y = mod(y+96.0-float(offset.y),192.0)-96.0;

    color = vec4(1.0,1.0,1.0,0.95+min(0.0,time-0.25)/0.25);
    gl_Position = vec4((position.x/size+x)/120.0, (position.y/size+y)/80.0, 0.0, 1.0);
}