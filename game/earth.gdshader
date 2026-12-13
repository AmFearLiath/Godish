shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 p;
varying vec3 n;
void vertex(){p=VERTEX;n=NORMAL;}
float field(vec2 uv){return texture(grain,uv).r;}
void fragment(){
	vec2 v=p.xz+vec2(.17,.48)*p.y;
	float m=field(v*.057);
	float l=field(v*.21+m*.025);
	float g=field(v*1.4);
	float f=field(v*7.2);
	float h=p.y+.48*(l-.45)+.18*(g-.5);
	float ridge=abs(fract(p.y*4.+p.x*.31-.12*p.z+.32*g+l)-.5);
	float rock=clamp((.88-n.y)*5.+.86*(m-.3)+g-.63,0.,1.);
	vec3 slate=mix(vec3(.051,.052,.049),vec3(.27,.278,.27),g)*(.59+.52*smoothstep(.009,.058,ridge));
	vec3 sand=mix(vec3(.115,.087,.059),vec3(.41,.345,.258),smoothstep(.04,.5,h));
	vec3 grass=mix(vec3(.054,.078,.028),vec3(.256,.228,.076),smoothstep(.27,.76,l+.3*(m-.5)));
	float wear=1.-smoothstep(1.1,2.9,length(p.xz)+1.2*(g-.5));
	grass=mix(grass,vec3(.21,.134,.072),clamp(1.8*(m+g-.96)+wear,0.,1.));
	vec3 col=mix(sand,grass,smoothstep(.47,.86,h));
	col=mix(col,slate,rock);
	ALBEDO=col*clamp(.93+1.12*(g-.5)+.78*(f-.5)+.52*(m-.5),.18,1.56);
	NORMAL_MAP=vec3(.5+.29*(g-.5)+.19*(l-.5),.5+.28*(f-.5),1.);
	ROUGHNESS=mix(.31,.91,smoothstep(.04,.34,h));
}
