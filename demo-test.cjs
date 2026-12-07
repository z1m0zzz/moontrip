const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const s=fs.readFileSync('index.html','utf8').split('<script>')[1].split('</script>')[0];
const ctx=vm.createContext({}); vm.runInContext(s,ctx);
const run=(a,b,ids,r)=>vm.runInContext('solve('+[a,b,JSON.stringify(ids),r].join(',')+')',ctx);
for(const rain of [true,false])for(let start=480;start<=960;start+=60)for(const deadline of [900,1020,1080])for(let mask=0;mask<32;mask++){
 const ids=[0,1,2,3,4].filter(i=>mask&(1<<i)),b=run(start,deadline,ids,rain);
 if(!b){assert(start+25>deadline);continue;}
 let t=start,prev=5;
 for(const p of b.path){const st=vm.runInContext('stops['+p.id+']',ctx);
 assert(ids.includes(p.id)&&!(rain&&st.out));assert(p.at>=st.open&&p.leave<=st.close);assert.equal(p.leave-p.at,st.d);
 assert.equal(t+vm.runInContext('travel['+prev+']['+p.id+']',ctx)+p.wait,p.at);prev=p.id;t=p.leave;}
 assert.equal(b.finish,t+vm.runInContext('travel['+prev+'][6]',ctx));assert(b.finish<=deadline);
}
assert.equal(run(540,565,[],false).finish,565);assert.equal(run(540,564,[],false),null);
const route=run(780,1020,[1,4],true);console.log(route.path.map(p=>[p.id,p.at,p.leave]),route.finish);console.log('1728 combinations and 2 arrival boundaries passed');
