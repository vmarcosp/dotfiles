const duration = 24;

// 1. The change moves through a single worktree to the PR.
const plan=by("plan");
heading(plan,"One worktree.",124);
const stageX=[160,540,920],stageY=552;
const process=[
  flowH(plan,160,stageY,540,stageY),
  flowH(plan,540,stageY,920,stageY)
];
const planNodes=stageX.map(x=>node(plan,x,stageY,40));
const stages=["Plan","Implement","Open PR"];
const actions=["Slices + checks","Commit + gates","Push"];
const planLabels=stageX.map((x,i)=>{
  let g=element(plan,"g");
  label(g,x,446,stages[i],"label","middle");
  label(g,x,671,actions[i],"detail","middle",muted);
  return g;
});
line(plan,"M80 786H1000",rule,2);
label(plan,80,850,"BASE","mono","start",muted);
label(plan,80,912,"7034ab1","hash");
const planHead=element(plan,"g");
label(planHead,1000,850,"HEAD","mono","end",muted);
label(planHead,1000,912,"a17c9e2","hash","end");
const ticks=element(plan,"g");
for(let x=340;x<758;x+=20)line(ticks,"M"+x+" 870v"+(x%100===40?22:11),rule,2);
line(plan,"M340 880H740",rule,1.6);
const progression=line(plan,"M340 880H740",ink,2.2,{pathLength:1,"stroke-dasharray":"1 1"});

// 2. Review the diff independently while required CI also runs.
const review=by("review");
heading(review,"Independent review.",100);
label(review,540,355,"PR · a17c9e2","mono","middle",muted);
const reviewBranches=[
  flowV(review,540,408,252,547),
  flowV(review,540,408,828,547)
];
const reviewReturns=[
  flowV(review,252,696,540,855,rust),
  flowV(review,828,696,540,855,rust)
];
const reviewTop=node(review,540,408,23);
const reviewNodes=[node(review,252,547,29),node(review,828,547,29)];
const revLabels=[element(review,"g"),element(review,"g")];
label(revLabels[0],252,625,"Reviewer","label","middle");
label(revLabels[1],828,625,"CI","label","middle");
const reviewResults=[
  label(revLabels[0],252,681,"Diff + spec","detail","middle",muted),
  label(revLabels[1],828,681,"Running","detail","middle",muted)
];
const finding=node(review,540,855,32,rust);
const fixLabel=label(review,540,963,"Fix","serif","middle",rust);
fixLabel.style.fontSize="72px";
const reviewRule=line(review,"M80 753H220 M860 753H1000",rule,2);

// 3. A changed commit can go through another independent review.
const fix=by("fix");
heading(fix,"A fix changes HEAD.",98);
label(fix,80,371,"a17c9e2","hash","start",muted);
const newHash=label(fix,1000,371,"9a742bd","hash","end",rust);
const shaLink=flowH(fix,350,352,730,352,rust,{n:9,spread:5,width:1.6});
const oldStrike=line(fix,"M80 351H314",rust,3);
const topFixNode=node(fix,540,453,26,rust);
const capBranches=[
  flowV(fix,540,453,242,533,muted,{ghost:"#959488",ghostWidth:2.4,n:7,spread:5}),
  flowV(fix,540,453,818,533,rust)
];
const capEnds=[
  flowV(fix,242,664,540,878,muted,{ghost:"#959488",ghostWidth:2.4,n:7,spread:5}),
  flowV(fix,818,664,818,738,rust,{n:9,spread:5}),
  flowV(fix,818,738,540,878,green)
];
const local=element(fix,"g");
label(local,242,592,"Local patch","label","middle",muted);
label(local,242,642,"Reviewed code","detail","middle",muted);
const design=element(fix,"g");
label(design,818,590,"Design change","label","middle",ink);
label(design,818,640,"or unreviewed code","detail","middle",ink);
const fixForkL=node(fix,242,533,16,muted);
const fixForkR=node(fix,818,533,19,rust);
const second=node(fix,818,738,23,green);
// The label sits inside the open center of the dependency curve.
const again=label(fix,763,750,"Review again","detail","end",green);
const finalFix=node(fix,540,878,28,green);
const proofText=label(fix,540,975,"Proof + QA","serif","middle",green);
proofText.style.fontSize="66px";

// 4. Evidence from four checks must correspond to the current HEAD.
const verify=by("verify");
heading(verify,"Verify current HEAD.",96,paper);
label(verify,540,349,"HEAD","mono","middle",darkMuted);
const verifyHash=label(verify,540,418,"9a742bd","hash","middle",paper);
verifyHash.style.fontSize="69px";
const headGate=node(verify,540,485,27,pale,"#20241f","#727467");
const columns=[177,419,661,903];
const deadlines=[17.55,18.55,19.55,20.55];
const gateLabels=["Tested SHA","Required CI","Mergeable","Threads"];
const pass=["9a742bd","Passed","Yes","0 open"];
const waiting=["a17c9e2","Running","Checking","1 open"];
const upper=[],lower=[],gates=[],gateTitles=[],gateStates=[];
columns.forEach((x,i)=>{
  upper.push(flowV(verify,540,485,x,608,darkMuted,{ghost:"#5e6556",n:9,spread:5,width:1.4}));
  lower.push(flowV(verify,x,730,540,855,pale,{ghost:"#5e6556",n:9,spread:5,width:1.4}));
  gates.push(node(verify,x,608,23,pale,"#20241f","#6c7061"));
  gateTitles.push(label(verify,x,672,gateLabels[i],"detail","middle",paper));
  gateStates.push(label(verify,x,719,waiting[i],"mono","middle",i===0||i===3?copper:darkMuted));
});
const endGate=node(verify,540,855,31,pale,"#20241f","#6c7061");
const endText=label(verify,540,998,"Awaiting evidence","serif","middle",darkMuted);
endText.style.fontSize="84px";
line(verify,"M80 904H418 M662 904H1000","#5e6556",1.5);

function draw(t){
  const darken=ease(15.15,15.62,t);
  attr(by("dark"),{opacity:darken});
  attr(by("darkgrain"),{opacity:darken*.08});
  const hdr=mix([32,36,31],[241,237,223],darken);
  by("signature").style.color="rgb("+hdr.join(",")+")";
  const p1=1-ease(4.42,4.68,t);
  const p2=ease(4.68,4.96,t)*(1-ease(9.1,9.39,t));
  const p3=ease(9.39,9.67,t)*(1-ease(15.05,15.36,t));
  const p4=ease(15.4,15.8,t);
  fade(plan,p1,-26*(1-p1));
  fade(review,p2,26*(1-ease(4.68,4.96,t))-26*ease(9.1,9.39,t));
  fade(fix,p3,26*(1-ease(9.39,9.67,t))-26*ease(15.05,15.36,t));
  fade(verify,p4,32*(1-p4));

  process[0].draw(ease(.55,1.9,t));
  process[1].draw(ease(2.05,3.35,t));
  planNodes.forEach((n,i)=>n.draw(ease([-.5,1.65,3.05][i],[0,2.0,3.4][i],t),pulse([0,1.8,3.2][i],[.8,2.5,4.0][i],t)));
  planLabels.forEach((e,i)=>appear(e,ease([-.4,1.25,2.9][i],[0,1.9,3.4][i],t)));
  appear(planHead,ease(3.15,3.68,t));
  progression.setAttribute("stroke-dashoffset",1-ease(.55,3.35,t));

  reviewTop.draw(ease(4.65,5.2,t),pulse(4.85,5.65,t));
  reviewBranches.forEach((b,i)=>b.draw(ease(5.05+i*.10,6.02+i*.10,t)));
  reviewNodes.forEach((n,i)=>n.draw(ease(5.83+i*.1,6.25+i*.1,t),pulse(6.09+i*.1,6.78+i*.1,t)));
  revLabels.forEach((e,i)=>appear(e,ease(5.65+i*.1,6.23+i*.1,t)));
  change(reviewResults[0],t<7.25?"Diff + spec":"1 blocker",t<7.25?muted:rust);
  change(reviewResults[1],t<7.60?"Running":"1 failed",t<7.60?muted:rust);
  reviewReturns.forEach((b,i)=>b.draw(ease(7.25+i*.35,8.35+i*.2,t)));
  finding.draw(ease(8.28,8.7,t),pulse(8.5,9.15,t),rust);
  appear(fixLabel,ease(8.35,8.77,t));

  shaLink.draw(ease(9.72,10.53,t));
  oldStrike.setAttribute("opacity",ease(9.8,10.15,t));
  appear(newHash,ease(10.25,10.65,t));
  topFixNode.draw(ease(10.28,10.65,t),pulse(10.45,11,t),rust);
  capBranches[0].draw(0);
  capBranches[1].draw(ease(10.65,11.6,t));
  fixForkL.draw(0);
  fixForkR.draw(ease(11.4,11.8,t),pulse(11.55,12.1,t),rust);
  appear(local,ease(10.72,11.25,t));
  appear(design,ease(10.72,11.25,t));
  capEnds[0].draw(0);
  capEnds[1].draw(ease(12.05,12.78,t));
  second.draw(ease(12.54,13.0,t),pulse(12.78,13.48,t),green);
  appear(again,ease(12.55,13.07,t));
  capEnds[2].draw(ease(13.05,14.05,t));
  finalFix.draw(ease(13.8,14.2,t),pulse(14,14.65,t),green);
  appear(proofText,ease(13.88,14.32,t));

  headGate.draw(ease(15.65,16.15,t),pulse(15.9,16.7,t),pale);
  columns.forEach((x,i)=>{
    const deadline=deadlines[i],done=ease(deadline-.35,deadline+.07,t);
    const color=t<deadline?(i===0||i===3?copper:darkMuted):pale;
    upper[i].draw(ease(16.05+i*.06,16.75+i*.06,t),color);
    gates[i].draw(ease(16.5+i*.08,17+i*.08,t),pulse(deadline,deadline+.68,t),color);
    appear(gateTitles[i],ease(16.4+i*.06,16.87+i*.06,t));
    appear(gateStates[i],ease(16.55+i*.06,17.0+i*.06,t));
    change(gateStates[i],t<deadline?waiting[i]:pass[i],color);
    lower[i].draw(ease(deadline,deadline+.68,t),pale);
  });
  endGate.draw(ease(21.16,21.6,t),pulse(21.3,22.16,t),pale);
  const ready=t>=21.55;
  change(endText,ready?"Ready for approval":"Awaiting evidence",ready?paper:darkMuted);
  endText.style.fontSize=ready?"91px":"84px";
  endText.setAttribute("opacity",ready?ease(21.48,21.85,t):1-ease(21.0,21.46,t));
}
