import {readFileSync} from 'node:fs';
const cs=JSON.parse(readFileSync(process.argv[2]+'/metrics.json')).cases;const B=JSON.parse(readFileSync('lab/site/calc/data.json')).blocks;
const re=/conveyor|conduit|router|sorter|gate|junction|node|bridge|unloader|container|vault|duct|diode|battery/;
for(const n of process.argv.slice(3)){const r=cs.find(c=>c.name===n);if(!r)continue;let m=0,t=0;const o={};for(const [b,k] of Object.entries(r.buildings)){const a=(B[b]?.size??({'phase-conveyor':1}[b]??(/vault|distributor|large/.test(b)?(b=='vault'?3:2):b=='container'?2:1)))**2*k;if(re.test(b))t+=a;else{m+=a;o[b]=k}}
console.log(n,r.copies+'x',r.size,'area',r.area,'machines',(100*m/r.area).toFixed(0)+'%','transport',(100*t/r.area).toFixed(0)+'%','empty',(100*(1-(m+t)/r.area)).toFixed(0)+'%',JSON.stringify(o))}
