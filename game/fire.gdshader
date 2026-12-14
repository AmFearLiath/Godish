shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(0.,1.,0.,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
}
void fragment(){
	vec2 uv=UV;
	float height=1.-uv.y;
	float noise=texture(grain,uv*vec2(.47,.35)+vec2(.09,.68)*TIME).r;
	float fine=texture(grain,uv*vec2(1.3,.6)+vec2(.11,1.1)*TIME).r;
	float x=abs(uv.x-.5-height*(noise-.62)*.45);
	float heat=clamp(.65-x*1.52-height*.63+(noise-.5)*.8+(fine-.5)*.54,0.,1.);
	ALBEDO=vec3(3.9,1.1,.12)*heat+vec3(1.,.88,.45)*smoothstep(.38,.75,heat);
	ALPHA=smoothstep(.02,.23,heat)*smoothstep(0.,.09,height)*(1.-smoothstep(.75,1.,height));
}
