// usage: node drive.js <url> <outDir> '<steps>'
// steps, separated by ';':  u:<regex>|<seconds> (wait for a console line, with a timeout)  w:<seconds>  c:<x>,<y> (click, page px)  s:<name> (screenshot)  k:<key>  m:<x>,<y> (hover)  d:<x1>,<y1>,<x2>,<y2> (drag)  r:<x>,<y> (right click)  e:<js> (eval, prints result)
const {chromium}=require('playwright-core');(async()=>{
const [url,out,steps]=process.argv.slice(2);
const b=await chromium.launch({channel:'chrome',headless:true,args:['--use-angle=gl','--enable-gpu','--ignore-gpu-blocklist']});
const p=await b.newPage({viewport:{width:1600,height:900}});
// Count the sounds the game starts and the audio state, for a sound check: e:JSON.stringify(window.__audio)
await p.addInitScript(()=>{window.__audio={started:0,state:'none'};const st=AudioBufferSourceNode.prototype.start;AudioBufferSourceNode.prototype.start=function(...a){window.__audio.started++;window.__audio.state=this.context.state;return st.apply(this,a)}});
const T=Date.now();const t=()=>((Date.now()-T)/1000).toFixed(1);
const seen=[];let n=0;p.on('console',m=>{const x=m.text();seen.push(x);if(/options-time-limit/.test(x))return;if(n++<+(process.env.LOGS||60))console.log(t(),x.slice(0,600))});
p.on('pageerror',e=>console.log('PAGEERROR',e.message.slice(0,800)));
await p.goto(url);await p.click('#play',{timeout:120000});
await p.waitForFunction(()=>document.getElementById('overlay').hidden||document.getElementById('reload')?.hidden===false,null,{timeout:240000});console.log(t(),'STARTED');
const click=async(x,y,btn)=>{await p.mouse.move(x-15,y-8);await p.mouse.move(x,y,{steps:3});await p.waitForTimeout(150);await p.mouse.down({button:btn||'left'});await p.waitForTimeout(80);await p.mouse.up({button:btn||'left'})};
for(const st of steps.split(';').filter(Boolean)){const i=st.indexOf(':');const k=st.slice(0,i),v=st.slice(i+1);
 if(k==='w')await p.waitForTimeout(+v*1000);
 else if(k==='c'){const [x,y]=v.split(',').map(Number);await click(x,y)}
 else if(k==='r'){const [x,y]=v.split(',').map(Number);await click(x,y,'right')}
 else if(k==='d'){const [a,c,d,e]=v.split(',').map(Number);await p.mouse.move(a,c);await p.mouse.down();await p.mouse.move(d,e,{steps:8});await p.mouse.up()}
 else if(k==='k')await p.keyboard.press(v);
 else if(k==='m'){const [x,y]=v.split(',').map(Number);await p.mouse.move(x-10,y-5);await p.mouse.move(x,y,{steps:4})}
 else if(k==='s'){await p.screenshot({path:out+'/'+v+'.png'});console.log(t(),'shot',v)}
 else if(k==='e')console.log(t(),'eval',JSON.stringify(await p.evaluate(v)));
 else if(k==='u'){const [re,sec]=v.split('|');const r=new RegExp(re);const until=Date.now()+(+sec||600)*1000;
  while(!seen.some(x=>r.test(x))&&Date.now()<until)await p.waitForTimeout(500);
  console.log(t(),seen.some(x=>r.test(x))?'reached':'TIMEOUT waiting for',re)}}
await b.close()})().catch(e=>{console.error(String(e).slice(0,800));process.exit(1)})
