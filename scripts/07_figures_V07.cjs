// Depuis la racine du dépôt, après génération des figures V06.
const fs=require("node:fs");
const names=["01_volumes.svg","02_taux.svg","05_itinerance.svg","08_tendances.svg"];
function revise(name,s){
 if(name==="01_volumes.svg"||name==="02_taux.svg"){
  const mark='<line x1="313.5" y1="94" x2="313.5" y2="345" stroke="#868e96" stroke-dasharray="5 5"/><text x="320" y="107" class="note">DUC : définition modifiée en 2018</text>';
  s=s.replace("<path d=",mark+"<path d=");
  s=s.replace(/(<path d="[^"]*?) L313\.5 /g,"$1 M313.5 ");
 } else {
  const xx=name==="05_itinerance.svg"?"711.0":"671.3";
  let i=0;
  s=s.replace(/<path d="[^"]*"[^>]*\/>/g,p=>{
   i++;if(name==="08_tendances.svg"&&i>1)return p;
   return p.replace(" L"+xx+" "," M"+xx+" ");
  });
  s=s.replace("HIFIS : changement de collecte","HIFIS : changement de collecte (2024)");
 }
 return s;
}
function decomposition(svgcsv){
 const data=svgcsv.trim().split(/\r?\n/).slice(1).map(l=>l.split(","));
 const W=900,H=380,zero=625,scale=65;
 const fr=v=>Number(v).toFixed(2).replace(".",",").replace("-","−");
 let b='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 380" role="img" aria-label="Décomposition du ratio de classement"><style>text{font-family:Arial,sans-serif;font-size:14px;fill:#24333b}.title{font-size:21px;font-weight:bold}.sub{font-size:13px;fill:#52636e}.note{font-size:11px;fill:#52636e}</style><rect width="900" height="380" fill="white"/><text x="30" y="31" class="title">Décomposition de la variation du ratio de classement</text><text x="30" y="54" class="sub">Points de pourcentage, Codiac</text><rect x="30" y="70" width="18" height="12" fill="#357e76"/><text x="55" y="81">Composition des infractions</text><rect x="300" y="70" width="18" height="12" fill="#17465c"/><text x="325" y="81">Ratios au sein des catégories</text>';
 b+=`<line x1="${zero}" x2="${zero}" y1="98" y2="320" stroke="#929da3"/>`;
 data.forEach(([a,z,total,mix,intra],i)=>{const y=106+i*55;b+=`<text x="30" y="${y+17}">${a}–${z}</text>`;[mix,intra].forEach((v,j)=>{let n=Number(v),x=zero+scale*n,yy=y+j*22;b+=`<rect x="${Math.min(zero,x)}" y="${yy}" width="${Math.abs(x-zero)}" height="16" fill="${j===0?"#357e76":"#17465c"}"/><text x="${x+(n<0?-7:7)}" y="${yy+13}" text-anchor="${n<0?"end":"start"}">${n>0?"+":""}${fr(n)}</text>`;});});
 return b+'<text x="30" y="350" class="note">Source : DUC, 35-10-0178-01. Décomposition arithmétique symétrique, non causale.</text><text x="30" y="366" class="note">La comparaison 2015–2025 traverse la modification des définitions de la DUC en 2018.</text></svg>\n';
}
fs.mkdirSync("rapport/figures_V07",{recursive:true});
for(const n of names) fs.writeFileSync("rapport/figures_V07/"+n,revise(n,fs.readFileSync("rapport/figures/"+n,"utf8")));
fs.writeFileSync("rapport/figures_V07/12_decomposition.svg",decomposition(fs.readFileSync("results/V07_decomposition_classement.csv","utf8")));
