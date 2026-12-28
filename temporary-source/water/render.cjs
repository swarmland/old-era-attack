const fs=require('fs'),{chromium}=require(process.env.HOME+'/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const dir='.tmp/water/';
function shader(name) {
 let code=fs.readFileSync(name+'.gdshader','utf8').replace(/#include "res:\/\/(.*?)"/g,(_,f)=>fs.readFileSync(f,'utf8')).replace(/shader_type spatial;|void vertex\(\).*?\}| : [^;\n]*;|=true;/g,x=>x.startsWith(' :')||x=='=true;'?';':'').replace('varying vec2','vec2').replace('void fragment()', 'void surface_pass()');
 const sea=name=='water';
 return `#version 300 es
precision highp float;
precision highp sampler2D;
#define PI 3.14159265
#define TAU 6.2831853
uniform float TIME;
uniform int mode;
mat4 VIEW_MATRIX=mat4(1.),INV_VIEW_MATRIX=mat4(1.);
vec3 VIEW,NORMAL,ALBEDO,EMISSION;
float ROUGHNESS,SPECULAR;
out vec4 color;
${code}
void main(){
 vec2 uv=(gl_FragCoord.xy-vec2(480.,270.))/270.;
 float angle=mode==0?.56:mode==1?.646:.93;
 vec3 forward=vec3(0.,-sin(angle),-cos(angle));
 vec3 right=vec3(1.,0.,0.);
 vec3 up=cross(right,forward);
 vec3 ray=normalize(forward+(uv.x*right+uv.y*up)*(mode==0?.767:.424));
 if(${sea?'true':'false'} && mode==0){
  ray=vec3(-ray.x,ray.y,-ray.z);
  forward=vec3(-forward.x,forward.y,-forward.z);
 }
 vec3 aim=${sea?'vec3(-348.,0.,246.)':'vec3(-1.,0.,-10.)'};
 if(mode==0 && ${sea?"true":"false"})aim.z+=2.;
 vec3 eye=aim-forward*(mode==0?${sea?'4.46':'3.05'}:16.);
 if(mode==2){eye=aim-forward*48.+(uv.x*right+uv.y*up)*13.;ray=forward;}
 vec3 wp=eye+ray*(-eye.y/min(-.002,ray.y));
 if(ray.y>=-.002){color=vec4(sky_light(ray,1.),1.);return;}
 VIEW=-ray;
 ${sea?'point':'p'}=wp.xz;
 surface_pass();
 vec3 sun=normalize(vec3(-.67,.485,.562));
 vec3 c=ALBEDO*(vec3(.44,.48,.53)+vec3(.76,.67,.60)*max(0.,dot(sun,NORMAL)))+EMISSION;
 ${sea?'if(texture(watershed,point/map_extent+.5).r>.475)c=vec3(.19,.19,.17);':''}
 color=vec4(mix(c,vec3(.68,.76,.82),.66*smoothstep(32.,170.,length(eye-wp))),1.);
}`
}
(async()=>{
 let b=await chromium.launch({channel:'chrome',headless:true,args:['--enable-unsafe-swiftshader','--use-angle=swiftshader','--disable-background-networking']});
 try{
 let page=await b.newPage();
 await page.route('**/*',route=>{let key=new URL(route.request().url()).pathname.slice(1);return route.fulfill(key==''?{contentType:'text/html',body:'<canvas width=960 height=540></canvas>'}:{body:fs.readFileSync(dir+key+'.bin')})});
 await page.goto('http://localhost/');
 for(let name of ['water','meadow']){
 const shots=await page.evaluate(async code=>{
 let canvas=document.querySelector('canvas'),g=canvas.getContext('webgl2',{preserveDrawingBuffer:true});
 g.getExtension('OES_texture_float_linear');g.getExtension('EXT_color_buffer_float');
 let prog=g.createProgram();
 function stage(type,s){let sh=g.createShader(type);g.shaderSource(sh,s);g.compileShader(sh);if(!g.getShaderParameter(sh,g.COMPILE_STATUS))throw Error(g.getShaderInfoLog(sh));g.attachShader(prog,sh)}
 stage(g.VERTEX_SHADER,'#version 300 es\nvoid main(){gl_Position=vec4(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.,0.,1.);}');
 stage(g.FRAGMENT_SHADER,code);g.linkProgram(prog);if(!g.getProgramParameter(prog,g.LINK_STATUS))throw Error(g.getProgramInfoLog(prog));g.useProgram(prog);
 const loc=n=>g.getUniformLocation(prog,n);
 g.uniform1i(loc('chop'),1);g.uniform2f(loc('map_extent'),1152,840);g.uniform2f(loc('city_offset'),-327,240);
 let i=0;
 for(let [,key] of code.matchAll(/uniform sampler2D (\w+);/g)){
 let file=({vault:'sky',seabed:'soil_diff',swell_map:'swell'})[key]||key;
 let buf=await (await fetch('/'+file)).arrayBuffer();
 let [w,h]=({sky:[2048,1024],skyline:[6144,576],watershed:[2304,1680],sward:[2048,2048],noise_map:[512,512],trails:[1152,840]})[file]||[1024,1024];
 g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,g.createTexture());g.uniform1i(loc(key),i++);
 let hdr=file=='sky';
 g.texImage2D(g.TEXTURE_2D,0,hdr?g.RGBA32F:g.RGBA,w,h,0,g.RGBA,hdr?g.FLOAT:g.UNSIGNED_BYTE,hdr?new Float32Array(buf):new Uint8Array(buf));
 g.generateMipmap(g.TEXTURE_2D);g.texParameteri(g.TEXTURE_2D,g.TEXTURE_MIN_FILTER,g.LINEAR_MIPMAP_LINEAR);
 if(['watershed','trails'].includes(key))for(let k of [g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,k,g.CLAMP_TO_EDGE);
 if(g.getError())throw Error(key);
 }
 return [0,1,2,0].map((m,i)=>{g.uniform1i(loc('mode'),m);g.uniform1f(loc('TIME'),i==3?4.25:4);g.drawArrays(g.TRIANGLES,0,3);if(g.getError())throw Error('render');return canvas.toDataURL()})
 },shader(name));
 shots.forEach((s,i)=>fs.writeFileSync(dir+name+i+'.png',Buffer.from(s.split(',')[1],'base64')))
 }
 }finally{await b.close()}
})()
