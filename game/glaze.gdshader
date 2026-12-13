shader_type spatial;
render_mode cull_disabled;
uniform bool wind=false;
uniform bool canopy=false;
uniform vec3 focus;
uniform vec3 observer;
uniform float glow=0.;
void vertex(){
	if(canopy){
		vec3 crown = MODEL_MATRIX[3].xyz + vec3(0.,2.35*length(MODEL_MATRIX[1].xyz),0.);
		vec3 axis=focus-observer;
		float u=clamp(dot(crown-observer,axis)/max(dot(axis,axis),.01),0.,1.);
		float gap=distance(crown,observer+axis*u);
		float shrink=smoothstep(1.7,3.3,gap);
		VERTEX*=mix(.04,1.,shrink);
	}
	if(wind){VERTEX.x+=.053*VERTEX.y*sin(TIME*1.86+MODEL_MATRIX[3].x*1.6+VERTEX.y);}
}
void fragment(){
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.64;
	EMISSION=COLOR.rgb*glow;
	RIM=.18;
	RIM_TINT=.67;
}
