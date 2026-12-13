shader_type spatial;
render_mode cull_disabled;
uniform sampler2D field : filter_linear,repeat_disable;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float noise(vec2 c){
	vec2 i=floor(c),f=smoothstep(vec2(0.),vec2(1.),fract(c));
	vec4 k=vec4(0.,1.,57.,58.)+dot(i,vec2(1.,57.));
	vec4 v=fract(sin(k)*43758.54);
	return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y);
}
void fragment(){
	float t=TIME;
	float d=-texture(field,(p*2.+48.5)/97.).r;
	float roll=noise(p*.18+t*.045);
	vec2 q=p+vec2(.21*sin(t+p.y*2.),.32*sin(p.x*1.45+t))+roll*2.;
	float ripple=sin(q.x*3.+q.y*5.+t)+sin(q.x*2.-q.y*6.+t*1.4);
	float crest=smoothstep(1.72,1.97,ripple)*smoothstep(.45,.78,noise(q*.8-t*.32));
	vec3 sea=mix(vec3(.065,.81,.65),vec3(.011,.13,.31),smoothstep(.0,4.2,d+.065*ripple+.7*roll));
	sea*=.81+.38*roll;
	float foam=1.-smoothstep(.05,.17,d+.04*ripple+.055*sin(t*2.));
	foam+=.52*(1.-smoothstep(.0,.034,abs(d-.29+.06*ripple+.09*sin(t*1.5))));
	ALBEDO=mix(sea,vec3(.78,1.,.98),clamp(foam+crest*.48,0.,1.));
	NORMAL=normalize(NORMAL+vec3(.04*sin(q.x*4.+t),.045*ripple,0));
	ROUGHNESS=.34;
}
