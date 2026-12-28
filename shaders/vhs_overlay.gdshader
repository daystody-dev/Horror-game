shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength : hint_range(0.0,1.0)=0.18;
uniform float blood_tint : hint_range(0.0,1.0)=0.0;
uniform float fear : hint_range(0.0,1.0)=0.0;
float hash_noise(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void fragment() {
    vec2 uv=SCREEN_UV;
    float frame_id=floor(TIME*24.0);
    float wobble=(hash_noise(vec2(floor(uv.y*82.0),frame_id))-0.5)*0.0032*strength;
    vec2 sample_uv=uv+vec2(wobble,0.0);
    float chroma=(0.0007+fear*0.0018)*strength;
    vec3 color;
    color.r=textureLod(screen_texture,sample_uv+vec2(chroma,0.0),0.0).r;
    color.g=textureLod(screen_texture,sample_uv,0.0).g;
    color.b=textureLod(screen_texture,sample_uv-vec2(chroma,0.0),0.0).b;
    float grain=hash_noise(uv*vec2(960.0,540.0)+frame_id)-0.5;
    color+=grain*(0.045*strength+fear*0.018);
    float scan=0.985+0.015*sin(uv.y*540.0*3.14159);
    color*=mix(1.0,scan,strength);
    float vignette=1.0-smoothstep(0.22,0.88,distance(uv,vec2(0.5)));
    float edge_dark=mix(0.78+0.22*vignette,0.55+0.45*vignette,fear);
    color*=mix(1.0,edge_dark,strength+fear*0.32);
    color=mix(color,vec3(color.r*1.12,color.g*0.82,color.b*0.82),blood_tint*0.23);
    color=mix(color,vec3(color.r*1.08,color.g*0.72,color.b*0.78),fear*0.10);
    COLOR=vec4(color,1.0);
}
