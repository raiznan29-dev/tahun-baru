<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Selamat Tahun Baru 2027</title>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400;12..96,800&display=swap" rel="stylesheet">
<style>
*{box-sizing:border-box;margin:0}
body{min-height:100vh;background:linear-gradient(#0d1033,#27205c 70%,#4a2a63) fixed;color:#fff6e8;font:400 1rem/1.6 'Bricolage Grotesque',system-ui,sans-serif;text-align:center}
canvas{position:fixed;inset:0;width:100%;height:100%;pointer-events:none}
main{position:relative;max-width:34rem;margin:auto;padding:12vh 1.25rem 4rem}
h1{font-size:clamp(2.6rem,11vw,5rem);line-height:1;font-weight:800}
#hitung{display:flex;justify-content:center;gap:1.25rem;margin:2rem 0 3rem;min-height:4.5rem}
#hitung b{display:block;font-size:2.4rem;color:#ffb547;font-variant-numeric:tabular-nums}
form{display:grid;gap:.75rem;text-align:left}
input,textarea,button{font:inherit;border-radius:.6rem;padding:.75rem 1rem;border:2px solid #7a70c0;background:#171a45;color:inherit}
button{background:#ffb547;border-color:#ffb547;color:#1b1440;font-weight:800;cursor:pointer}
:focus-visible{outline:3px solid #4fe0c0;outline-offset:2px}
ul{list-style:none;padding:0;margin-top:2.5rem;display:grid;gap:1rem;text-align:left}
li{background:#fff6e8;color:#1b1440;padding:1rem;border-radius:.3rem 1.4rem;overflow-wrap:anywhere;animation:naik .7s ease-out}
li a{color:#8a2458;font-weight:800}
@keyframes naik{from{opacity:0;transform:translateY(3rem) rotate(-4deg)}}
@media(prefers-reduced-motion:reduce){li{animation:none}}
</style>
</head>
<body>
<canvas id="langit" aria-hidden="true"></canvas>
<main>
  <h1 id="judul">Menuju 2027</h1>
  <div id="hitung"></div>
  <form id="form">
    <label for="nama">Nama kamu</label>
    <input id="nama" required maxlength="40">
    <label for="pesan">Harapan untuk tahun baru</label>
    <textarea id="pesan" rows="3" required maxlength="200"></textarea>
    <button>Terbangkan harapan</button>
  </form>
  <ul id="daftar" aria-live="polite"></ul>
</main>
<script>
const $=id=>document.getElementById(id);
const c=$('langit'),x=c.getContext('2d');
const diam=matchMedia('(prefers-reduced-motion: reduce)').matches;
const warna=['#ffb547','#ff5d8f','#4fe0c0','#fff6e8','#9d8cff'];
let p=[];
function ukur(){c.width=innerWidth;c.height=innerHeight}
addEventListener('resize',ukur);ukur();
function ledak(px=Math.random()*c.width,py=Math.random()*c.height*.5){
  if(diam)return;
  const w=warna[Math.random()*warna.length|0];
  for(let i=0;i<60;i++){
    const a=Math.random()*7,v=Math.random()*5+1;
    p.push({x:px,y:py,vx:Math.cos(a)*v,vy:Math.sin(a)*v,h:1,w});
  }
}
(function gambar(){
  x.clearRect(0,0,c.width,c.height);
  p=p.filter(q=>q.h>0);
  for(const q of p){
    q.x+=q.vx;q.y+=q.vy;q.vy+=.04;q.vx*=.98;q.h-=.013;
    x.globalAlpha=Math.max(q.h,0);x.fillStyle=q.w;
    x.beginPath();x.arc(q.x,q.y,2.2,0,7);x.fill();
  }
  requestAnimationFrame(gambar);
})();
addEventListener('pointerdown',e=>{if(!e.target.closest('form,li'))ledak(e.clientX,e.clientY)});
setInterval(()=>{if(!document.hidden)ledak()},1800);

const target=new Date(2027,0,1);
function hitung(){
  const s=Math.floor((target-Date.now())/1000);
  if(s<=0){$('judul').textContent='Selamat Tahun Baru 2027!';$('hitung').textContent='Semoga tahun ini penuh hal baik.';return}
  $('hitung').innerHTML=[['hari',s/86400],['jam',s/3600%24],['menit',s/60%60],['detik',s%60]]
    .map(([n,v])=>`<div><b>${String(Math.floor(v)).padStart(2,'0')}</b>${n}</div>`).join('');
}
hitung();setInterval(hitung,1000);

let data=[];
try{data=JSON.parse(localStorage.getItem('harapan'))||[]}catch(e){}
function tampil(d){
  const li=document.createElement('li'),a=document.createElement('a');
  li.textContent=`“${d.pesan}” dari ${d.nama}. `;
  a.textContent='Kirim lewat WhatsApp';a.target='_blank';a.rel='noopener';
  a.href='https://wa.me/?text='+encodeURIComponent(`Selamat Tahun Baru 2027! ${d.pesan} (dari ${d.nama})`);
  li.append(a);$('daftar').prepend(li);
}
data.forEach(tampil);
$('form').onsubmit=e=>{
  e.preventDefault();
  const d={nama:$('nama').value.trim(),pesan:$('pesan').value.trim()};
  if(!d.nama||!d.pesan)return;
  data.push(d);
  try{localStorage.setItem('harapan',JSON.stringify(data))}catch(e){}
  tampil(d);e.target.reset();
  [0,250,500].forEach(t=>setTimeout(ledak,t));
};
</script>
</body>
</html>
