const NS="http://www.w3.org/2000/svg";
const token=name=>getComputedStyle(document.documentElement).getPropertyValue("--"+name).trim();
const ink=token("ink"),paper=token("paper"),rule=token("rule"),muted="#706f64",
  rust="#963e25",green="#325e4d",pale="#ead8b4",darkMuted="#aaa995",copper="#e79a75";
const by=id=>document.getElementById(id);
const clamp=(v,a=0,b=1)=>Math.max(a,Math.min(v,b));
const ease=(a,b,t)=>{const v=clamp((t-a)/(b-a));return v*v*(3-2*v)};
const mix=(a,b,s)=>a.map((v,i)=>Math.round(v+(b[i]-v)*s));
const attr=(e,a)=>{for(const [key,value] of Object.entries(a))e.setAttribute(key,value);return e};
const element=(parent,name,attrs={})=>{let e=document.createElementNS(NS,name);attr(e,attrs);parent.append(e);return e};
function label(parent,x,y,value,cls="",anchor="start",color=ink){
  let e=element(parent,"text",{x,y,class:cls,"text-anchor":anchor,style:"color:"+color});
  e.textContent=value;
  return e;
}
function change(e,value,color){
  e.textContent=value;
  if(color)e.style.color=color;
}
const line=(parent,d,color=rule,width=1.5,other={})=>element(parent,"path",{d,stroke:color,"stroke-width":width,fill:"none",...other});
const circle=(parent,x,y,r,fill,stroke="none",w=1)=>element(parent,"circle",{cx:x,cy:y,r,fill,stroke,"stroke-width":w});
function heading(parent,value,size=104,color=ink){
  let e=label(parent,80,265,value,"title","start",color);
  e.style.fontSize=size+"px";
  return e;
}
// The crossed strokes are the hand-offs. A strand stops at its own
// boundary until the next role can consume that result.
function bundle(parent,path,color=ink,{ghost=rule,ghostWidth=1.6,n=13,width=1.65,spread=7}={}){
  const g=element(parent,"g",{class:"trace"});
  const base=line(g,path(0),ghost,ghostWidth,{"stroke-dasharray":"3 8","stroke-linecap":"round"});
  const live=element(g,"g",{fill:"none",stroke:color});
  for(let i=0;i<n;i++){
    const q=(i/(n-1)-.5)*2;
    line(live,path(q*spread),color,width,{pathLength:1,"stroke-dasharray":"1 1","stroke-dashoffset":1,opacity:.68+(1-Math.abs(q))*.31});
  }
  return {
    draw(p,newColor=color){
      base.setAttribute("opacity",1-.65*p);
      for(const stroke of live.children){
        stroke.setAttribute("stroke-dashoffset",1-p);
        stroke.setAttribute("stroke",newColor);
      }
    },
    group:g
  }
}
function flowH(parent,x,y,x2,y2,color=ink,opts={}){
  return bundle(parent,o=>{
    const dx=(x2-x)*.49;
    return "M"+x+" "+(y+o)+" C"+(x+dx)+" "+(y+o*3)+" "+(x2-dx)+" "+(y2-o*3)+" "+x2+" "+(y2-o);
  },color,opts);
}
function flowV(parent,x,y,x2,y2,color=ink,opts={}){
  return bundle(parent,o=>{
    const dy=(y2-y)*.58;
    return "M"+(x+o)+" "+y+" C"+(x+o*2.8)+" "+(y+dy)+" "+(x2-o*2.8)+" "+(y2-dy)+" "+(x2-o)+" "+y2;
  },color,opts);
}
function node(parent,x,y,r,color=ink,bg=paper,off="#b9b6aa"){
  const g=element(parent,"g",{transform:"translate("+x+" "+y+")"});
  const outer=circle(g,0,0,r+13,"none",off,1.5);
  const radial=element(g,"g",{stroke:color,"stroke-width":1.5});
  for(let i=0;i<32;i++){
    const a=i*Math.PI/16;
    const p=k=>[(r+4+k)*Math.cos(a),(r+4+k)*Math.sin(a)];
    const [x1,y1]=p(0),[x2,y2]=p(i%4===0?15:7);
    line(radial,"M"+x1+" "+y1+" L"+x2+" "+y2,color,1.4);
  }
  const ring=circle(g,0,0,r,bg,color,2);
  const dot=circle(g,0,0,r*.30,color);
  const halo=circle(g,0,0,r,"none",color,2);
  return {draw(p,pulse=0,c=color){
    radial.setAttribute("opacity",.12+.88*p);
    ring.setAttribute("stroke",p>.01?c:off);
    dot.setAttribute("r",Math.max(.1,r*.30*p));
    dot.setAttribute("fill",c);
    halo.setAttribute("r",r+42*pulse);
    halo.setAttribute("opacity",.6*(1-pulse)*(pulse>0?1:0));
    halo.setAttribute("stroke",c);
    outer.setAttribute("stroke",p>.5?c:off);
  },group:g};
}
function fade(g,p,dy=0){attr(g,{opacity:p,transform:"translate(0 "+dy+")"})}
function appear(e,p,dy=12){attr(e,{opacity:p,transform:"translate(0 "+((1-p)*dy)+")"})}
function pulse(a,b,t){return t>a&&t<b?clamp((t-a)/(b-a)):0}
