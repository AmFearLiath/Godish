shader_type canvas_item;
uniform int mode;
uniform float solid;
void fragment(){
	vec2 p = UV;
	float grain = fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
	float edge = smoothstep(.16,.73,length(p-.5));
	vec3 base=vec3(.023,.055,.065);
	float opacity=.38+edge*.43;
	if(mode==1){
		opacity=.10+edge*.24+.78*(1.-smoothstep(.15,.55,p.x));
	}else if(mode==2){
		opacity=.36*(1.-smoothstep(0.,.20,p.y))+.21*smoothstep(.82,1.,p.y);
	}else if(mode==3){
		base=mix(vec3(.047,.093,.104),vec3(.105,.175,.177),.84-p.y*.6+sin(p.x*3.14)*.23);
		base+=.018*grain;
		opacity=.97;
	}else if(mode==4){
		opacity=.97*(1.-smoothstep(.49,1.,p.x));
	}else if(mode==5){
		opacity=smoothstep(.08,.99,p.x)*.93;
	}
	COLOR=vec4(base+grain*.009,min(1.,opacity*(1.+solid*.38)));
}
