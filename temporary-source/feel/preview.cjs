const fs=require('fs'),{chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const dir='.tmp/feel/';
const vs=`#version 300 es
precision highp float;
layout(location=0) in vec3 pos;
layout(location=1) in vec3 norm;
layout(location=2) in vec4 pig;
layout(location=3) in vec2 shade;
out vec3 local_pos,axis,VERTEX;
out vec4 COLOR;
layout(location=4) in vec2 cloth;out vec2 UV2,UV;
uniform vec3 eye,right,up,look,offset;
uniform float zoom;
void main(){
 local_pos=pos;axis=norm;COLOR=pig;UV2=shade;UV=cloth;
 if(UV.x< -1.5){
  float u=-UV.x-2.,phase=14.4-7.5*u+offset.x*.51;
  local_pos.z+=u*(.17*sin(phase)+.058*sin(phase*1.89+UV.y));
  local_pos.y+=u*.062*sin(phase+.47);
 }
 VERTEX=local_pos+offset-eye;
 float z=dot(VERTEX,look);
 vec2 uv=vec2(dot(VERTEX,right)*.5625,dot(VERTEX,up));
 gl_Position=zoom>0.?vec4(uv/zoom,z/75.-1.,1.):vec4(uv/-zoom,z*.999-.15,z);
}`
function shader(name){
let code=fs.readFileSync((name=='after'?'enamel':dir+'before')+'.gdshader','utf8').replace(/#include "res:\/\/(.*?)"/g,(_,f)=>fs.readFileSync(f,'utf8')).replace(/shader_type spatial;|render_mode .*?;|void vertex\(\)[\s\S]*?\/\/ Resolve.*?\n| : [^;\n]*;| = vec3\(0\.\);/g,x=>x.startsWith(' :')||x.startsWith(' =')?';':'').replaceAll('varying vec3','in vec3').replace('void fragment()', 'void surface_pass()');
return `#version 300 es
precision highp float;
precision highp sampler2D;
#define PI 3.14159265
#define TAU 6.2831853
uniform vec3 look,offset;
uniform float zoom;
const float TIME=4.;
mat4 VIEW_MATRIX=mat4(1.),INV_VIEW_MATRIX=mat4(1.),MODEL_MATRIX=mat4(1.);
in vec3 VERTEX;in vec4 COLOR;in vec2 UV2;
in vec2 UV;
vec3 VIEW,NORMAL,ALBEDO,EMISSION;
float ROUGHNESS,SPECULAR,METALLIC;
out vec4 color;
${code}
void main(){
 VIEW=zoom>0.?-look:normalize(-VERTEX);
 MODEL_MATRIX[3].xyz=offset;
 NORMAL=normalize(axis);
 if(COLOR.a<-.5){
 float course=offset.x< -7.?1.45:(offset.x<0.?2.9:4.785);
 vec3 site=local_pos;
 float AO;
 
 vec2 uv=vec2(site.x+.71*site.z,site.y);
 float grain=texture(noise_map,uv*vec2(.42,1.49)).r;
 float dust=texture(noise_map,uv*3.9).r;
 float top=course+.062*(grain-.5);
 if(site.y>top || UV.x< -1.5) discard;
 vec3 pigment=COLOR.rgb;
 // Unlit openings and the pale edge of a freshly laid course.
 if((-COLOR.a-1.)>.91) pigment=vec3(.16,.115,.082);
 pigment=mix(pigment,vec3(.73,.595,.417),.33*(1.-smoothstep(.0,.105,top-site.y)));
 float openness=1.-.73*UV2.x;
 ALBEDO=pigment*openness*(.72+.31*grain+.23*dust);
 ROUGHNESS=.89;
 AO=openness;
 EMISSION=ALBEDO*.17;
}
else surface_pass();
 vec3 sun=normalize(vec3(-.67,.485,.562));
 if(local_pos.y<-.001)discard;vec3 c=ALBEDO*(vec3(.44,.48,.53)+vec3(.76,.67,.60)*max(0.,dot(sun,NORMAL)))+EMISSION;
 color=vec4(c,1.);
}`
}
(async()=>{
 let b=await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-background-networking']});
 try{
 let page=await b.newPage();
 await page.route('**/*',route=>{let key=new URL(route.request().url()).pathname.slice(1);let f=(key.startsWith('after')?dir:'.tmp/buildings/')+key+'.bin';return route.fulfill(key==''?{contentType:'text/html',body:'<canvas width=1280 height=720></canvas>'}:{body:fs.readFileSync(fs.existsSync(f)?f:'.tmp/water/'+key+'.bin')})});
 await page.goto('http://localhost/');
 for(let name of process.argv.slice(2)){
 const shots=await page.evaluate(async ({code,vs,name})=>{
 let canvas=document.querySelector('canvas'),g=canvas.getContext('webgl2',{preserveDrawingBuffer:true});
 g.getExtension('OES_texture_float_linear');g.getExtension('EXT_color_buffer_float');
 let prog=g.createProgram();
 function stage(type,s){let sh=g.createShader(type);g.shaderSource(sh,s);g.compileShader(sh);if(!g.getShaderParameter(sh,g.COMPILE_STATUS))throw Error(g.getShaderInfoLog(sh));g.attachShader(prog,sh)}
 stage(g.VERTEX_SHADER,vs);
 stage(g.FRAGMENT_SHADER,code);g.linkProgram(prog);if(!g.getProgramParameter(prog,g.LINK_STATUS))throw Error(g.getProgramInfoLog(prog));g.useProgram(prog);
 const loc=n=>g.getUniformLocation(prog,n);
 g.uniform1i(loc('chop'),1);g.uniform2f(loc('map_extent'),1152,840);g.uniform2f(loc('city_offset'),-327,240);
 let i=0;
 for(let [,key] of code.matchAll(/uniform sampler2D (\w+);/g)){
 let file=({portraits:'noise_map',wardrobe:'noise_map',veterans:'noise_map',court:'noise_map',vault:'sky',seabed:'soil_diff',swell_map:'swell'})[key]||key;
 let buf=await (await fetch('/'+file)).arrayBuffer();
 let [w,h]=({blocks_diff:[2048,2048],sky:[2048,1024],skyline:[6144,576],watershed:[2304,1680],sward:[2048,2048],noise_map:[512,512],trails:[1152,840]})[file]||[1024,1024];
 g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,g.createTexture());g.uniform1i(loc(key),i++);
 let hdr=file=='sky';
 g.texImage2D(g.TEXTURE_2D,0,hdr?g.RGBA32F:g.RGBA,w,h,0,g.RGBA,hdr?g.FLOAT:g.UNSIGNED_BYTE,hdr?new Float32Array(buf):new Uint8Array(buf));
 g.generateMipmap(g.TEXTURE_2D);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);
 if(['watershed','trails'].includes(key))for(let k of [g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE);
 if(g.getError())throw Error(key);
 }
 const mesh={};
 for(let key of [0,1,2,3]){
 let data=new Float32Array(await(await fetch('/'+name+key)).arrayBuffer());
 let vao=g.createVertexArray();g.bindVertexArray(vao);g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());g.bufferData(g.ARRAY_BUFFER,data,g.STATIC_DRAW);
 [3,3,4,2,2].forEach((n,i)=>{g.enableVertexAttribArray(i);g.vertexAttribPointer(i,n,g.FLOAT,false,56,[0,12,24,40,48][i])});
 mesh[key]=[vao,data.length/14]
 }
 g.enable(g.DEPTH_TEST);g.clearColor(.155,.189,.205,1);
 function draw(items,target,d,a,p,z){
 g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);
 let back=[Math.sin(a)*Math.cos(p),Math.sin(p),Math.cos(a)*Math.cos(p)];
 g.uniform3fv(loc('eye'),back.map((v,i)=>v*d+target[i]));
 g.uniform3fv(loc('look'),back.map(v=>-v));g.uniform3f(loc('right'),Math.cos(a),0,-Math.sin(a));
 g.uniform3f(loc('up'),-Math.sin(a)*Math.sin(p),Math.cos(p),-Math.cos(a)*Math.sin(p));g.uniform1f(loc('zoom'),z);
 for(let [key,x=0,y=0,k=0] of items){
  let [vao,count]=mesh[key];g.bindVertexArray(vao);
  g.uniform3f(loc('offset'),x,y,k);g.drawArrays(g.TRIANGLES,0,count);
 }
 if(g.getError())throw Error('render');return canvas.toDataURL()
 }
 return [draw([[0,-9],[1,-3],[2,3],[3,9]],[0,2.5,0],46,0,.37,8.1)]
 },{code:shader(name),vs,name});
 shots.forEach((s,i)=>fs.writeFileSync(dir+name+i+'.png',Buffer.from(s.split(',')[1],'base64')))
 }
 }finally{await b.close()}
})()
