const { chromium } = require("playwright-core");
(async()=>{
 const b=await chromium.launch({executablePath:"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",headless:true});
 await Promise.all(["en","hi"].map(async lang=>{
  const mk=async()=>{const c=await b.newContext({viewport:{width:390,height:800},deviceScaleFactor:3,colorScheme:"light",isMobile:true,hasTouch:true});
  await c.route("**/*",r=>{const q=r.request(); if(q.method()!=="GET"||/posthog/.test(q.url())) return r.abort(); r.continue();}); return c;};
  const p=await (await mk()).newPage();
  await p.goto(`https://app.aspiran.in/app/#tour/path-pol-federalism`); await p.waitForTimeout(4000);
  if(lang==="hi") await p.getByText("हिं",{exact:true}).first().click();
  await p.waitForTimeout(800); await p.locator(".sr-quiet").click(); await p.waitForTimeout(1500);
  for(const [i,ts] of [[4,[5000,1500,1500,1500]],[7,[5000,2000,2000,2000,2000]],[9,[6000,3000,2000]],[11,[5000,3000,2000]]]){
   await p.evaluate(i=>document.querySelectorAll(".sr-seg")[i].click(),i);
   let k=0; for(const t of ts){await p.waitForTimeout(t); await p.screenshot({path:`h-${lang}-${i}-${k++}.png`});}
  }
  const q=await (await mk()).newPage();
  await q.goto(`https://app.aspiran.in/app/?lang=${lang}#try/path-pol-federalism`); await q.waitForTimeout(6000); await q.screenshot({path:`h-${lang}-try-0.png`});
 }));
 await b.close();
})().catch(e=>{console.error(e);process.exit(1)});
