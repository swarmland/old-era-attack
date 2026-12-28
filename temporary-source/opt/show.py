from pathlib import Path
s=Path('.tmp/feel/preview.cjs').read_text()
s=s.replace('const dir=\'.tmp/feel/\'','const dir=\'.tmp/feel/\'').replace('uniform float zoom;','uniform float zoom,course;uniform bool shadowPass;')
s=s.replace('uniform vec3 look,offset;','uniform vec3 eye,look,offset;\nuniform sampler2D groundTexture;uniform sampler2D soilTexture;uniform sampler2D shadows;')
s=s.replace('void main(){\n local_pos','void main(){\n local_pos')
s=s.replace(' gl_Position=zoom>', ''' if(shadowPass){
  vec3 light=normalize(vec3(-.67,.485,.562));
  vec3 side=normalize(cross(vec3(0.,1.,0.),light));
  vec3 wp=local_pos+offset;
  gl_Position=vec4(dot(wp,side)/9.,dot(wp,cross(light,side))/9.,-dot(wp,light)/20.,1.);
 }else gl_Position=zoom>''')
i=s.index(' if(COLOR.a<-.5)')
j=s.index(' color=vec4(c,1.);',i)
s=s[:i]+''' if(shadowPass){
  if(COLOR.a<-.5 && (local_pos.y>course || UV.x< -1.5))discard;
  color=vec4(1.);return;
 }
 vec3 wp=local_pos+offset;
 if(COLOR.a>4.){color=vec4(sky_light(normalize(VERTEX),0.),1.);return;}
 if(COLOR.a>2.){
 vec2 xz=wp.xz;
 float scatter=texture(noise_map,xz*.17).r;
 float road=smoothstep(.65,1.6,abs(xz.x)+scatter*.84-.49);
 float yard=smoothstep(2.1,3.6,max(abs(xz.x),abs(xz.y))+.54*scatter);
 ALBEDO=mix(texture(soilTexture,xz*.36).rgb,texture(groundTexture,xz*.41).rgb,road*yard);
 ALBEDO*=.66+.46*scatter;
 ALBEDO*=.52+.48*smoothstep(1.83,2.57,max(abs(xz.x),abs(xz.y)*1.18));
 EMISSION=vec3(0.); METALLIC=0.; ROUGHNESS=.94;
 }else if(COLOR.a<-.5){
 vec3 site=local_pos;vec3 face_axis=axis;float AO;METALLIC=0.;
 '''+Path("construction.gdshader").read_text().split("void fragment(){")[1].replace("COLOR.a","(-COLOR.a-1.)")+'''
 else surface_pass();
 vec3 sun=normalize(vec3(-.67,.485,.562));
 vec3 side=normalize(cross(vec3(0.,1.,0.),sun));
 vec3 at=wp+.014*normalize(axis);
 vec2 sc=vec2(dot(at,side),dot(at,cross(sun,side)))/18.+.5;
 float cover=0.;
 for(int x=-2;x<=2;x++)for(int y=-2;y<=2;y++){
  cover+=step(.49983-dot(at,sun)/40.,texture(shadows,sc+vec2(x,y)/1840.).r)*.04;
 }
 if(min(sc.x,sc.y)<.005||max(sc.x,sc.y)>.995) cover=1.;
 float diffuse=max(0.,dot(sun,NORMAL));
 vec3 c=ALBEDO*(vec3(.43,.49,.57)+vec3(.13)*NORMAL.y+vec3(1.07,.91,.73)*diffuse*cover)+EMISSION;
 c+=vec3(1.,.92,.8)*pow(max(0.,dot(NORMAL,normalize(VIEW+sun))),mix(78.,16.,ROUGHNESS))*cover*(.032+METALLIC*.25);
 c=mix(c,vec3(.77,.83,.88),smoothstep(13.,85.,length(VERTEX)));
 c=clamp(c*1.1,0.,1.);
''' +s[j:]
s=s.replace('let file=({portraits:', '''if(key=='shadows')continue;
 let file=({groundTexture:'turf_diff',soilTexture:'soil_diff',portraits:''')
s=s.replace(' let data=new Float32Array(await(await fetch(\'/\'+name+key)).arrayBuffer());', ''' let data;
 if(key<4)data=new Float32Array(await(await fetch('/'+name+key)).arrayBuffer());
 else{
 let v=[];
 let corners=[[-1,-1],[1,-1],[1,1],[-1,-1],[1,1],[-1,1]];
 for(let [x,z] of corners)v.push(88*x,-.002,88*z,0,1,0,1,1,1,3,0,0,0,0);
 for(let [x,y] of corners)v.push(200*x,200*y,-103,0,0,1,1,1,1,6,0,0,0,0);
 data=new Float32Array(v)
 }''').replace('for(let key of [0,1,2,3])','for(let key of [0,1,2,3,4])')
s=s.replace(' function draw(items',''' let fb=g.createFramebuffer();g.bindFramebuffer(g.FRAMEBUFFER,fb);
 let tex=g.createTexture();g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,tex);
 g.texImage2D(g.TEXTURE_2D,0,g.DEPTH_COMPONENT24,2048,2048,0,g.DEPTH_COMPONENT,g.UNSIGNED_INT,null);
 g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.NEAREST);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MAG_FILTER,g.NEAREST);
 g.framebufferTexture2D(g.FRAMEBUFFER,g.DEPTH_ATTACHMENT,g.TEXTURE_2D,tex,0);g.drawBuffers([g.NONE]);g.readBuffer(g.NONE);
 g.uniform1i(loc('shadows'),i);
 function draw(items''')
s=s.replace(' for(let [key,x=0,y=0,k=0] of items){',''' for(let pass of [true,false]){
 g.uniform1i(loc('shadowPass'),+pass);g.bindFramebuffer(g.FRAMEBUFFER,pass?fb:null);g.bindTexture(g.TEXTURE_2D,pass?null:tex);
 g.viewport(0,0,pass?2048:canvas.width,pass?2048:canvas.height);g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);
 for(let [key,x=0,y=0,k=0] of items){
 g.uniform1f(loc('course'),[1.45,2.9,4.785,20,20][key]);''').replace(" if(g.getError())throw Error('render');"," } if(g.getError())throw Error('render');")
s=s.replace("return [draw([[0,-9],[1,-3],[2,3],[3,9]],[0,2.5,0],46,0,.37,8.1)]","return [0,1,2,3].map(k=>draw([[k],[4]],[0,2.7,0],9.5,-.59,.196,-.435))").replace('dir+name+i+',"""'.tmp/opt/'+name+i+""")
Path('.tmp/opt/show.cjs').write_text(s)
