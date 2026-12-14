shader_type sky;
uniform sampler2D grain : repeat_enable,filter_linear;
uniform vec3 star;
uniform float daylight;
uniform float storm;
uniform float clock;

void sky(){
	vec3 dir=EYEDIR;
	float h=max(0.,dir.y);
	float sun=max(0.,dot(dir,star));
	float moon=max(0.,dot(dir,-star));
	float dusk=1.-smoothstep(.0,.45,abs(star.y));
	vec3 rim=mix(vec3(.061,.108,.166),vec3(.58,.68,.73),daylight);
	rim=mix(rim,vec3(1.29,.49,.199),dusk*(.25+.75*sun));
	vec3 zenith=mix(vec3(.006,.013,.046),vec3(.052,.213,.422),daylight);
	vec3 sky=mix(rim,zenith,1.-exp(-h*4.3));
	sky+=vec3(1.,.648,.317)*(pow(sun,12.)*.36+pow(sun,250.)*1.5+smoothstep(.99981,.9999,sun)*6.);
	sky+=vec3(.62,.78,1.)*(pow(moon,160.)*.38+smoothstep(.99963,.99971,moon)*1.6);
	vec2 uv=dir.xz/(h+.09)*.15+vec2(clock*.0024,clock*.00087);
	vec2 warp=vec2(texture(grain,uv*.35).r,texture(grain,uv.yx*.26).r)*.086;
	float layer=texture(grain,uv+warp).r;
	float detail=texture(grain,uv*2.7+warp*2.+clock*.00087).r;
	float cloud=layer*.54+detail*.22+texture(grain,uv*7.2).r*.08+texture(grain,uv*.26).r*.16;
	float cover=smoothstep(.462,.65,cloud+storm*.22)*smoothstep(.01,.27,h);
	vec3 light=mix(vec3(.041,.062,.105),vec3(1.25,1.26,1.29),daylight);
	light+=vec3(.92,.44,.17)*dusk*sun;
	light*=clamp(1.56-cloud*1.37+detail*.26,.48,1.1);
	vec2 grid=dir.xz/(h+.42)*186.;
	float seed=fract(sin(dot(floor(grid),vec2(123.4,67.1)))*1345.54);
	sky+=step(.976,seed)*(1.-smoothstep(.0,.18,length(fract(grid)-.5)))*(1.-daylight)*smoothstep(.03,.46,h);
	sky=mix(sky,light,cover);
	COLOR=mix(sky,vec3(.19,.254,.33)*(.36+daylight*.64)*(.59+detail*.7),storm*.89);
}
