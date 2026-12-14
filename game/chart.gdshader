shader_type canvas_item;
uniform sampler2D field : filter_linear,repeat_disable;
float elevation(vec2 p){
	return mix(texture(field,(2.*p+48.5)/97.).r,-3.8,smoothstep(23.6,25.,max(abs(p.x),abs(p.y))));
}
void fragment(){
	vec2 p=(UV-.5)*60.;
	float h=elevation(p);
	float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
	float shade=clamp(2.*(elevation(p+.23)-elevation(p-.23)),-.5,.5);
	vec3 ocean=mix(vec3(.063,.134,.15),vec3(.17,.288,.29),smoothstep(-2.7,.0,h));
	vec3 land=mix(vec3(.47,.47,.35),vec3(.22,.29,.26),smoothstep(.0,2.4,h))+shade*.22;
	float interval=h<0.?.48:.35;
	float ink=1.-smoothstep(.015,.05,abs(fract(h/interval+.5)-.5));
	vec3 col=mix(ocean,land,smoothstep(-.02,.04,h));
	col+=vec3(.39,.30,.15)*(1.-smoothstep(.02,.13,abs(h)));
	col+=(.5-grain)*.054+ink*mix(.039,-.069,step(0.,h));
	col*=1.-smoothstep(24.,45.,length(p))*.54;
	COLOR=vec4(col,1.);
}
