(()=>{
  let frame=0,start=null;
  window.seek=seconds=>{
    cancelAnimationFrame(frame);
    const t=Number(seconds);
    draw(Number.isFinite(t)?clamp(t,0,duration):0);
  };
  function tick(now){
    if(start===null)start=now;
    const t=clamp((now-start)/1000,0,duration);
    draw(t);
    if(t<duration)frame=requestAnimationFrame(tick);
  }
  draw(0);
  if(matchMedia("(prefers-reduced-motion: reduce)").matches)draw(duration);
  else frame=requestAnimationFrame(tick);
})();
