const fs=require('fs'),{chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const dir='.tmp/cast-review/';
const vs=`#version 300 es
precision highp float;
layout(location=0) in vec3 pos;
layout(location=1) in vec3 norm;
layout(location=2) in vec2 tex;
layout(location=3) in vec4 tan4;
layout(location=4) in float oc;
out vec3 local_pos,axis,TANGENT,BINORMAL,VERTEX;
out vec4 COLOR;
out vec2 UV,UV2;uniform vec4 eyes;
uniform float scale,a,y;
void main(){
 local_pos=pos;axis=norm;COLOR=vec4(vec3(oc),1.);UV=tex; UV2=(pos.xy-eyes.xy)/eyes.z;COLOR.g=clamp(pos.y/2.08,0.,1.);COLOR.b=smoothstep(-1.42,-.45,(pos.z-eyes.w)/eyes.z);
 TANGENT=tan4.xyz;BINORMAL=cross(norm,TANGENT)*tan4.w;
 vec3 p=pos-vec3(0.,y,0.);
 vec3 eye=vec3(sin(a),0.,cos(a));
 VERTEX=p-eye*3.;
 gl_Position=vec4(dot(p,vec3(eye.z,0,-eye.x))/scale,p.y/scale,-dot(p,eye),1.);
}`
function shader(name){
let code=fs.readFileSync((name=='before'?dir+'before':'champion')+'.gdshader','utf8').replace(/#include "res:\/\/(.*?)"/g,(_,f)=>fs.readFileSync(f,'utf8')).replace(/shader_type spatial;|render_mode .*?;|void vertex\(\)[\s\S]*?\/\/ Resolve.*?\n| : [^;\n]*;| = vec3\(0\.\);/g,x=>x.startsWith(' :')||x.startsWith(' =')?';':'').replaceAll('varying vec3','in vec3').replace('void fragment()', 'void surface_pass()');
return `#version 300 es
precision highp float;
precision highp sampler2D;
#define PI 3.14159265
#define TAU 6.2831853
uniform vec3 look,offset;
uniform float zoom;
const float TIME=4.;
mat4 VIEW_MATRIX=mat4(1.),INV_VIEW_MATRIX=mat4(1.),MODEL_MATRIX=mat4(1.);
in vec3 VERTEX;in vec4 COLOR;in vec3 TANGENT,BINORMAL;vec3 NORMAL_MAP;float NORMAL_MAP_DEPTH,AO,AO_LIGHT_AFFECT;
in vec2 UV,UV2;
in vec3 axis,local_pos;vec3 VIEW,NORMAL,ALBEDO,EMISSION;
float ROUGHNESS,SPECULAR,METALLIC;
out vec4 color;
${code}
void main(){
 VIEW=zoom>0.?-look:normalize(-VERTEX);
 MODEL_MATRIX[3].xyz=offset;
 NORMAL=normalize(axis);SPECULAR=.5;
 surface_pass();
 vec3 sun=normalize(vec3(-.67,.485,.562));
 vec2 slope=NORMAL_MAP.xy*2.-1.;
 vec3 n=normalize(NORMAL*sqrt(max(0.,1.-dot(slope,slope)))+NORMAL_MAP_DEPTH*(slope.x*TANGENT+slope.y*BINORMAL));
 float light=max(dot(n,sun),0.);
 vec3 c=ALBEDO*(1.-METALLIC*.76)*(vec3(.39,.42,.465)*AO+vec3(.78,.694,.61)*light)+EMISSION;
 float r=pow(ROUGHNESS,4.);
 float h=max(dot(n,normalize(sun+VIEW)),0.);
 float shine=r/max(.001,3.14*pow(1.+(r-1.)*h*h,2.));
 c+=min(vec3(.55),mix(vec3(.16*SPECULAR),ALBEDO,METALLIC)*shine*light*.5);
 color=vec4(c,1.);
}`
}
(async()=>{
 let b=await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-background-networking']});
 try{
 let page=await b.newPage();
 await page.route('**/*',route=>{let key=new URL(route.request().url()).pathname.slice(1);let f=dir+key+'.bin';return route.fulfill(key==''?{contentType:'text/html',body:'<canvas width=640 height=640></canvas>'}:{body:fs.readFileSync(fs.existsSync(f)?f:'.tmp/water/'+key+'.bin')})});
 await page.goto('http://localhost/');
 for(let name of [process.argv[2]]){
 await page.evaluate(async ({code,vs,name})=>{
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
 if(["tooling","finish","dye"].includes(key))continue;let file=({portraits:'noise_map',wardrobe:'noise_map',veterans:'noise_map',court:'noise_map',vault:'sky',seabed:'soil_diff',swell_map:'swell'})[key]||key;
 let buf=await (await fetch('/'+file)).arrayBuffer();
 let [w,h]=({blocks_diff:[2048,2048],sky:[2048,1024],skyline:[6144,576],watershed:[2304,1680],sward:[2048,2048],noise_map:[512,512],trails:[1152,840]})[file]||[1024,1024];
 g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,g.createTexture());g.uniform1i(loc(key),i++);
 let hdr=file=='sky';
 g.texImage2D(g.TEXTURE_2D,0,hdr?g.RGBA32F:g.RGBA,w,h,0,g.RGBA,hdr?g.FLOAT:g.UNSIGNED_BYTE,hdr?new Float32Array(buf):new Uint8Array(buf));
 g.generateMipmap(g.TEXTURE_2D);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);
 if(['watershed','trails'].includes(key))for(let k of [g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE);
 if(g.getError())throw Error(key);
 }

 g.enable(g.DEPTH_TEST);g.clearColor(.24,.268,.279,1);
 let ab=g.createBuffer(),ix=g.createBuffer(),textures=[0,1,2].map(()=>g.createTexture());
 window.render=async(key,params)=>{
 let data=await(await fetch('/'+key)).arrayBuffer(),indices=await(await fetch('/'+key+'ix')).arrayBuffer();
 g.bindBuffer(g.ARRAY_BUFFER,ab);g.bufferData(g.ARRAY_BUFFER,data,g.STATIC_DRAW);
 [3,3,2,4,1].forEach((n,j)=>{g.enableVertexAttribArray(j);g.vertexAttribPointer(j,n,g.FLOAT,false,52,[0,12,24,32,48][j])});
 g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,ix);g.bufferData(g.ELEMENT_ARRAY_BUFFER,indices,g.STATIC_DRAW);
 for(let [j,k] of ['dye','tooling','finish'].entries()){
 let img=await createImageBitmap(await(await fetch('/'+key+k)).blob(),{colorSpaceConversion:'none'});
 g.activeTexture(g.TEXTURE0+i+j);g.bindTexture(g.TEXTURE_2D,textures[j]);g.uniform1i(loc(k),i+j);
 g.texImage2D(g.TEXTURE_2D,0,g.RGBA,g.RGBA,g.UNSIGNED_BYTE,img);g.generateMipmap(g.TEXTURE_2D);img.close()
 }
 for(let [k,v] of Object.entries(params))if(typeof v=='boolean')g.uniform1i(loc(k),+v);else g['uniform'+v.length+'fv'](loc(k),v);
 return [[1.81,.28,0],[1.55,.55,-.22],[1.04,1.08,.1]].map(([y,s,a])=>{
 g.clear(g.COLOR_BUFFER_BIT|g.DEPTH_BUFFER_BIT);g.uniform1f(loc('y'),y);g.uniform1f(loc('scale'),s);g.uniform1f(loc('a'),a);
 g.drawElements(g.TRIANGLES,indices.byteLength/4,g.UNSIGNED_INT,0);if(g.getError())throw Error('draw');return canvas.toDataURL()
 })
 }
 },{code:shader(name),vs,name});
 for(let key of process.argv.slice(3)){
 let params=fs.existsSync(dir+'params.json')?JSON.parse(fs.readFileSync(dir+'params.json'))[key]||{}:{};
 let shots=await page.evaluate(([k,p])=>window.render(k,p),[key,params]);
 shots.forEach((s,i)=>fs.writeFileSync(dir+name+key+i+'.png',Buffer.from(s.split(',')[1],'base64')))
 }
 }
 }finally{await b.close()}
})()
