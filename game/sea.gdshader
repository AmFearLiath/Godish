shader_type spatial;
uniform sampler2D field : filter_linear,repeat_disable;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec2 p;
uniform float storm;
uniform float daylight;
uniform float clock;
uniform float drift;
uniform vec2 vessel;
uniform vec2 bow;
uniform float speed;
void vertex(){
	// Dense vertices near the coast, a sparse apron to the horizon.
	vec2 q=VERTEX.xz/350.;
	p=q*44.+306.*pow(abs(q),vec2(12.))*sign(q);
	VERTEX.xz=p;
	float depth=-textureLod(field,(p*2.+48.5)/97.,0.).r;
	VERTEX.y=mix(.17,1.,storm)*smoothstep(.04,.65,depth)*(.145*sin(dot(p,vec2(.72,.58))-clock*1.9)+.064*sin(p.y*1.86+clock*2.7));
}
void fragment(){
	float t=TIME;
	float d=-texture(field,(p*2.+48.5)/97.).r;
	d=mix(d,3.8,smoothstep(22.7,25.5,max(abs(p.x),abs(p.y))));
	vec2 flow=vec2(.026,.013)*(t+drift*.45);
	float low=texture(grain,p*.043+flow*.28).r;
	float a=texture(grain,p*vec2(.14,.28)+flow+low*.05).r;
	float b=texture(grain,p*vec2(.31,.59)-flow*.53).r;
	float c=texture(grain,p*vec2(.72,1.46)+flow*1.6).r;
	vec3 sea=mix(vec3(.062,.175,.146),vec3(.009,.039,.055),smoothstep(.0,2.2,d+low*.21));
	float edge=d+.18*(a+b-1.)+.061*sin(t*1.1+p.y*.42+low*5.);
	float foam=1.-smoothstep(.0,.14,edge+.18*(c-.57));
	foam+=smoothstep(.63,.74,c+.36*(b-.5))*(1.-smoothstep(.03,.41,edge));
	vec3 perturb=vec3((a-.5)*.39+(c-.5)*.22,0.,(b-.5)*.5+(a-.5)*.18);
	vec2 rel=p-vessel;
	float trail=-dot(rel,bow);
	float width=abs(dot(rel,vec2(-bow.y,bow.x)));
	float crest=1.-smoothstep(.0,.56,abs(width-.77-.28*trail+(b-.5)*.51));
	foam+=speed*smoothstep(-1.7,-.4,trail)*(1.-smoothstep(1.,8.,trail))*(crest+smoothstep(.52,.75,c)*step(width,1.+.26*trail));
	foam+=storm*smoothstep(.69,.78,a+(b-.5)*.39)*smoothstep(.36,.65,c);
	perturb*=1.+storm*1.15;
	sea=mix(sea,vec3(.014,.055,.074),storm*.46);
	NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(perturb,0.)).xyz);
	float fresnel=pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),3.);
	ALBEDO=mix(sea*(.74+.59*low),vec3(.45,.5,.46),clamp(foam*(c+.24),0.,1.));
	EMISSION=vec3(.23,.27,.29)*fresnel*mix(.19,1.,daylight);
	ROUGHNESS=.2+.32*foam;
}
