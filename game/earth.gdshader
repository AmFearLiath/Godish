shader_type spatial;
varying vec3 p;
varying float up;
void vertex(){p=VERTEX; up=NORMAL.y;}
float hash(vec2 v){return fract(sin(dot(mod(v,512.),vec2(12.9898,78.233)))*43758.5);}
float n(vec2 v){
	vec2 i=floor(v),f=smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
	vec2 v=p.xz;
	float m=n(v*.4)*.68+n(v*1.6)*.22+n(v*8.)*.1;
	float h=p.y+m*.46;
	vec3 grass=mix(vec3(.055,.32,.11),vec3(.62,.85,.135),m);
	vec3 sand=mix(vec3(.68,.35,.15),vec3(1.,.79,.42),m);
	vec3 col=mix(sand,grass,smoothstep(.72,.93,h));
	col=mix(vec3(.19,.125,.18)+m*.16,col,smoothstep(.59,.82,up));
	ALBEDO=col*(.91+.14*n(v*19.));
	ROUGHNESS=.88;
}
