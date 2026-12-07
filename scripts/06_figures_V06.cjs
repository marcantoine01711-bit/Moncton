// Node.js >= 18. Exécuter depuis la racine : node scripts/06_figures_V06.cjs
const fs = require("node:fs");
const paths = [
  "results/V03_panel_criminalite.csv",
  "results/V03_infractions_codiac.csv",
  "results/V03_indicateurs_contexte.csv",
  "results/V03_classement_infractions_codiac.csv",
  "data/public/statcan_gravite_detail_2015_2025.csv",
  "data/public/appels_communautaires.csv",
  "data/public/statcan_codiac_securite_2015_2025.csv"
];
function generate(inputs){
 const parse=s=>{const [h,...ls]=s.trim().split(/\r?\n/);const split=l=>Array.from(l.matchAll(/(?:^|,)(?:"((?:[^"]|"")*)"|([^,]*))/g),m=>(m[1]??m[2]).replace(/""/g,'"'));const hdr=split(h);return ls.map(l=>Object.fromEntries(split(l).map((v,i)=>[hdr[i],v])))};
 const [panel,detail,ctx,clear,ig,app,security]=inputs.map(parse);
 const files={};const esc=s=>String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");
 const fmt=v=>new Intl.NumberFormat("fr-CA",{maximumFractionDigits:1}).format(v).replace(/\u00a0/g," ");
 const colors=["#17465c","#ae592e","#357e76","#747a83"];const years=Array.from({length:11},(_,i)=>2015+i);
 const series=(rows,filter,key,year="annee")=>rows.filter(filter).map(r=>[+r[year],r[key]===""?null:+r[key]]).filter(([y,v])=>Number.isFinite(y)&&v!==null&&Number.isFinite(v)).sort((a,b)=>a[0]-b[0]);
 const c=(geo,key)=>series(panel,r=>r.geo_code===geo,key);
 function line(name,title,unit,ss,yr,ticks,source,opts={}){
  const W=900,H=420,L=75,R=30,T=94,B=75;const x=y=>L+(y-yr[0])/(yr.at(-1)-yr[0])*(W-L-R);const max=ticks.at(-1),min=ticks[0];const y=v=>H-B-(v-min)/(max-min)*(H-T-B);
  let body=`<text x="30" y="31" class="title">${esc(title)}</text><text x="30" y="54" class="sub">${esc(unit)}</text>`;
  ticks.forEach(v=>body+=`<line x1="${L}" y1="${y(v)}" x2="${W-R}" y2="${y(v)}" stroke="#dce3e7"/><text x="${L-12}" y="${y(v)+4}" text-anchor="end">${fmt(v)}</text>`);
  yr.forEach((v,i)=>body+=`<text x="${x(v)}" y="${H-B+24}" text-anchor="middle">${v}</text>`);
  if(opts.breakYear)body+=`<line x1="${x(opts.breakYear)}" x2="${x(opts.breakYear)}" y1="${T}" y2="${H-B}" stroke="#868e96" stroke-dasharray="5 5"/><text x="${x(opts.breakYear)-5}" y="${T+13}" text-anchor="end" class="note">HIFIS : changement de collecte</text>`;
  let lx=30;ss.forEach(([label,arr],i)=>{const col=colors[i];const good=arr.filter(([a,v])=>yr.includes(a)&&v!==null&&Number.isFinite(v));if(good.some(([a,v])=>v<min||v>max))throw Error(name+" out of bounds");
   let d="";good.forEach(([a,v],j)=>{d+=(j&&a-good[j-1][0]===1?" L":" M")+x(a).toFixed(1)+" "+y(v).toFixed(1)});
   body+=`<path d="${d}" fill="none" stroke="${col}" stroke-width="${i===0?3.4:2.5}" ${i===3?'stroke-dasharray="6 5"':''}/>`;good.forEach(([a,v])=>body+=`<circle cx="${x(a)}" cy="${y(v)}" r="3.1" fill="${col}"><title>${esc(label)} ${a} : ${fmt(v)}</title></circle>`);
   body+=`<line x1="${lx}" x2="${lx+23}" y1="76" y2="76" stroke="${col}" stroke-width="3"/><text x="${lx+30}" y="80" class="legend">${esc(label)}</text>`;lx+=40+label.length*7.1;
  });body+=`<text x="30" y="${H-17}" class="note">${esc(source)}</text>`;
  files[name]=wrap(W,H,body);
 }
 function wrap(w,h,b){return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${w} ${h}" role="img"><style>text{font-family:Arial,sans-serif;font-size:13px;fill:#24333b}.title{font-size:21px;font-weight:bold}.sub{font-size:14px;fill:#52636e}.legend{font-size:13px}.note{font-size:11px;fill:#52636e}</style><rect width="100%" height="100%" fill="white"/>${b}</svg>\n`}
 function bars(name,title,unit,rows,source,signed=false){
  const W=900,H=120+rows.length*37,L=315,R=75,T=80;const low=signed?Math.min(0,...rows.map(r=>r[1])):0,high=Math.max(0,...rows.map(r=>r[1]));const span=high-low||1;const inner=signed?50:0;const x=v=>L+inner+(v-low)/span*(W-L-R-inner);let b=`<text x="30" y="31" class="title">${esc(title)}</text><text x="30" y="54" class="sub">${esc(unit)}</text><line x1="${x(0)}" x2="${x(0)}" y1="${T-6}" y2="${T+rows.length*37}" stroke="#a7b0b5"/>`;
  rows.forEach(([label,v],i)=>{let y=T+i*37;b+=`<text x="${L-14}" y="${y+15}" text-anchor="end">${esc(label)}</text><rect x="${Math.min(x(0),x(v))}" y="${y}" width="${Math.abs(x(v)-x(0))}" height="21" fill="${v<0?colors[2]:colors[0]}"/><text x="${x(v)+(v<0?-8:8)}" y="${y+15}" text-anchor="${v<0?"end":"start"}">${signed&&v>0?"+":""}${fmt(v)}</text>`});b+=`<text x="30" y="${H-15}" class="note">${esc(source)}</text>`;files[name]=wrap(W,H,b);
 }
 line("01_volumes.svg","Crimes contre les biens à Codiac","Affaires réelles, 2015–2025",[["Codiac",c("13709","affaires")]],years,[0,2000,4000,6000,8000,10000],"Source : Statistique Canada, DUC, 35-10-0178-01.");
 line("02_taux.svg","Taux de crimes contre les biens","Pour 100 000 habitants",[["Codiac",c("13709","taux_100000")],["Fredericton",c("13007","taux_100000")],["Saint John",c("13027","taux_100000")],["N.-B.",c("13","taux_100000")]],years,[0,2000,4000,6000,8000],"Source : DUC, 35-10-0178-01. Territoires policiers et province.");
 const cats=[["210","Introductions par effraction"],["220","Vols de véhicules"],["2142","Vols dans un véhicule ≤ 5 000 $"],["2143","Vols à l’étalage ≤ 5 000 $"],["2160","Fraudes"],["250","Méfaits"]];
 const by=(code,year,key)=>{const a=detail.filter(r=>r.code_duc===code&&+r.annee===year);if(a.length!==1)throw Error(code);return +a[0][key]};
 bars("03_infractions.svg","Évolution par infraction, 2015–2025","Variation du taux pour 100 000 habitants (%)",cats.map(([k,n])=>[n,100*(by(k,2025,"taux_100000_approx")/by(k,2015,"taux_100000_approx")-1)]).sort((a,b)=>b[1]-a[1]),"Source : DUC, Codiac. Catégories sélectionnées, non additives.",true);
 bars("04_classement.svg","Affaires classées en 2025","Affaires classées / affaires réelles (%)",[[...cats[3]],[...cats[0]],["200","Ensemble des crimes contre les biens"],[...cats[1]],[...cats[5]],[...cats[4]],[...cats[2]]].map(([k,n])=>[n,+clear.find(r=>r.code_duc===k&&r.annee==="2025").pct_classees]).sort((a,b)=>b[1]-a[1]),"Source : DUC, Codiac. Ratio annuel, pas de suivi de cohorte.");
 line("05_itinerance.svg","Personnes recensées en situation d’itinérance","Au moins un jour en mars, communauté de Moncton",[["Ensemble",series(ctx,()=>true,"communaute_itinerance_mars")],["Itinérance chronique",series(ctx,()=>true,"communaute_itinerance_chronique_mars")]],years.slice(5),[0,200,400,600,800,1000],"Source : HDC, Community Homelessness Report 2024–25.",{breakYear:2024});
 line("06_loyer.svg","Loyer moyen à Moncton","Deux chambres, immeubles de six logements et plus, $ courants",[["Loyer mensuel",series(ctx,()=>true,"moncton_loyer_2ch_6plus")]],years,[0,400,800,1200,1600],"Source : Statistique Canada / SCHL, 34-10-0133-01.");
 line("07_inoccupation.svg","Taux d’inoccupation à Moncton","Immeubles de six logements et plus (%)",[["Inoccupation",series(ctx,()=>true,"moncton_inoccupation_6plus")]],years,[0,2,4,6,8],"Source : Statistique Canada / SCHL, 34-10-0127-01.");
 const ix=k=>{const a=series(ctx,r=>+r.annee>=2021,k);return a.map(([y,v])=>[y,100*v/a[0][1]])};
 line("08_tendances.svg","Évolutions concomitantes, 2021–2025","Indice 100 = 2021; périmètres et périodes distincts",[["Itinérance",ix("communaute_itinerance_mars")],["Loyer",ix("moncton_loyer_2ch_6plus")],["Taux crimes contre les biens",ix("codiac_biens_taux")]],years.slice(6),[0,100,200,300],"Sources : DUC, HDC et SCHL. Comparaison descriptive, non causale.",{breakYear:2024});
 line("09_igc.svg","Gravité de la criminalité à Codiac","Indices global et non violent",[["IGC global",c("13709","igc_global")],["IGC non violent",series(ig,r=>r.geo_code==="13709"&&r.metric==="igc_non_violent","valeur")]],years,[0,40,80,120,160],"Source : Statistique Canada, 35-10-0186-01. IGC non violent ≠ crimes contre les biens.");
 line("10_appels.svg","Appels aux agents de sécurité communautaire","Ville de Moncton, catégories sélectionnées",[["Enjeux sociaux",series(app,r=>r.indicateur==="enjeux_sociaux","valeur")],["Campements",series(app,r=>r.indicateur==="campements","valeur")],["Seringues",series(app,r=>r.indicateur==="seringues","valeur")]],years.slice(7),[0,1000,2000,3000],"Source : Ville de Moncton. Campements 2022 : donnée manquante.");
 line("11_troubles.svg","Troubles de la paix à Codiac","Taux pour 100 000 habitants",[["Troubles de la paix",series(security,r=>r.code_duc==="3430","taux_100000")]],years,[0,400,800,1200,1600],"Source : DUC, code 3430. Lieu de commission non disponible.");
 return files;
}
const figures = generate(paths.map(p => fs.readFileSync(p,"utf8")));
fs.mkdirSync("rapport/figures",{recursive:true});
for(const [name,svg] of Object.entries(figures)) fs.writeFileSync("rapport/figures/"+name,svg);
console.log(Object.keys(figures).length+" figures générées.");
