shader_type spatial;
render_mode cull_disabled;
uniform bool wind=false;
uniform bool orchard=false;
uniform bool canopy=false;
uniform bool mineral=false;
uniform bool boulder=false;
uniform bool faerie=false;
uniform bool thatch=false;
uniform vec3 focus;
uniform vec3 observer;
uniform float glow=0.;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 surface;
void vertex(){
	pos=VERTEX;
	surface=NORMAL;
	if(boulder){
		float radius=length(MODEL_MATRIX[1].xyz);
		vec3 rock=MODEL_MATRIX[3].xyz+vec3(0.,radius*.56,0.);
		vec3 axis=focus-observer;
		float u=clamp(dot(rock-observer,axis)/max(dot(axis,axis),.01),0.,1.);
		float gap=distance(rock,observer+axis*u)/max(.1,radius);
		float shrink=mix(.035,1.,smoothstep(.85,1.5,gap));
		VERTEX*=mix(shrink,1.,smoothstep(2.4,4.,distance(observer,rock)));
	}
	if(canopy){
		vec3 crown = MODEL_MATRIX[3].xyz + vec3(0.,3.45*length(MODEL_MATRIX[1].xyz),0.);
		vec3 axis=focus-observer;
		float u=clamp(dot(crown-observer,axis)/max(dot(axis,axis),.01),0.,1.);
		float gap=distance(crown,observer+axis*u);
		VERTEX*=mix(.025,1.,smoothstep(1.7,3.8,gap));
	}
	if(wind){
		float gust=sin(TIME*1.8+MODEL_MATRIX[3].x*1.17+VERTEX.y)+.4*sin(TIME*3.+MODEL_MATRIX[3].z*.56);
		VERTEX.x+=(canopy?.012:(orchard?.006:.19))*VERTEX.y*VERTEX.y*gust;
	}
}
void fragment(){
	vec3 w=pow(abs(surface),vec3(3.));
	w/=max(.001,w.x+w.y+w.z);
	vec3 uv=pos*(mineral?1.1:2.5);
	if(thatch) uv.y*=4.;
	float patina=dot(w,vec3(texture(grain,uv.yz).r,texture(grain,uv.zx).r,texture(grain,uv.xy).r));
	float grit=texture(grain,pos.xy*9.7+pos.z*.92).r;
	vec3 raw=COLOR.rgb;
	vec3 col=raw*clamp(1.+(patina-.5)*1.12+(grit-.5)*.43,.26,1.8);
	if(mineral){
		float layer=abs(fract(pos.y*9.+patina*1.69+pos.z*3.)-.5);
		col*=.69+.45*smoothstep(.0,.11,layer);
		col=mix(col,vec3(.11,.125,.043)*grit,smoothstep(.48,.78,patina)*smoothstep(.24,.86,surface.y));
	}
	if(!wind && dot(NORMAL,VIEW)<0.) NORMAL=-NORMAL;
	if(wind){
		col*=.91+max(0.,NORMAL.y)*.45;
		NORMAL=normalize(mix(FRONT_FACING?NORMAL:-NORMAL,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz,.39));
	}
	ALBEDO=col;
	float brass=smoothstep(.11,.36,raw.r-raw.b)*float(!wind && raw.g>.13 && !mineral);
	ROUGHNESS=mix(.85,.38,brass);
	METALLIC=brass*.33;
	EMISSION=col*glow+raw*smoothstep(.77,1.,raw.r)*.88;
	if(faerie) EMISSION+=vec3(1.,.72,.24)*smoothstep(.9,1.,raw.r)*2.1;
	if(wind) EMISSION+=raw*.13;
	NORMAL_MAP=vec3(.5+(patina-.5)*.16,.5+(grit-.5)*.1,1.);
}
