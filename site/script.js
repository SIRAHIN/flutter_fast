(function(){
var d=document,root=d.documentElement,pages=[].slice.call(d.querySelectorAll('.page')),side=d.getElementById('side'),menu=d.getElementById('menu'),q=d.getElementById('q'),hits=d.getElementById('hits');
root.classList.add('js');
function each(list,fn){[].forEach.call(list,fn)}
function closeMenu(){side.classList.remove('open');menu.setAttribute('aria-expanded','false')}
var KW=[['do','DO'],['dont','DON’T'],['prefer','PREFER'],['avoid','AVOID'],['consider','CONSIDER']];
function kwOf(r){var k=r.querySelector('h3 .kw');return k?k.className.replace('kw','').trim():''}
/* Filter one page's rules to a keyword; '' shows all. */
function filter(p,kw){
  each(p.querySelectorAll('.rule'),function(r){var off=!!kw&&kwOf(r)!==kw;r.hidden=off;
    each(p.querySelectorAll('.toc a[href="#'+r.id+'"],.jump a[href="#'+r.id+'"]'),function(a){a.parentNode.hidden=off})});
  each(p.querySelectorAll('.tally [data-kw]'),function(b){b.setAttribute('aria-pressed',b.dataset.kw===kw)});
}
/* Per page: section label with rule count, keyword tally that filters, and a count in the index. */
pages.forEach(function(p){
  var link=side.querySelector('[data-nav="'+p.id+'"]'),rs=p.querySelectorAll('.rule'),h1=p.querySelector('h1');
  var group=link&&link.closest('ul').previousElementSibling;
  if(group&&h1){var c=d.createElement('p');c.className='crumb';var g=d.createElement('span');g.textContent=group.textContent;c.appendChild(g);
    if(rs.length){var n=d.createElement('span');n.textContent=rs.length+(rs.length===1?' rule':' rules');c.appendChild(n)}
    h1.parentNode.insertBefore(c,h1)}
  if(!rs.length)return;
  if(link){var s=d.createElement('span');s.className='n';s.textContent=rs.length;s.setAttribute('aria-label',rs.length+' rules');link.appendChild(s)}
  var count={};each(rs,function(r){var k=kwOf(r);count[k]=(count[k]||0)+1});
  var t=d.createElement('div');t.className='tally';t.setAttribute('role','group');t.setAttribute('aria-label','Show rules by keyword');
  function chip(kw,html){var b=d.createElement('button');b.type='button';b.dataset.kw=kw;b.innerHTML=html;b.setAttribute('aria-pressed',kw==='');
    b.addEventListener('click',function(){filter(p,kw)});t.appendChild(b);return b}
  if(Object.keys(count).length>1){chip('','All '+rs.length).className='all';
    KW.forEach(function(k){if(count[k[0]])chip(k[0],'<span class="kw '+k[0]+'">'+k[1]+'</span>'+count[k[0]])})}
  var grab=p.querySelector('.grab'),copy=grab&&grab.querySelector('.copyrules');
  if(copy)t.appendChild(copy);
  if(grab)grab.parentNode.replaceChild(t,grab);else{var lead=p.querySelector('.lead');if(lead)lead.parentNode.insertBefore(t,lead.nextSibling)}
});
function show(){
  var id=location.hash.slice(1),el=id&&d.getElementById(id),page=el&&el.closest('.page')||pages[0];if(!id)page=pages[0];
  pages.forEach(function(p){p.classList.toggle('on',p===page)});
  if(el&&el.hidden)filter(page,'');
  each(d.querySelectorAll('[data-nav]'),function(a){if(a.dataset.nav===page.id)a.setAttribute('aria-current','page');else a.removeAttribute('aria-current')});
  closeMenu();hits.hidden=true;
  each(d.querySelectorAll('.jump[open]'),function(j){j.open=false});
  if(el&&el!==page)el.scrollIntoView();else window.scrollTo(0,0);
  var c=side.querySelector('[aria-current]');if(c&&side.offsetParent!==null){var t=c.offsetTop;if(t<side.scrollTop||t>side.scrollTop+side.clientHeight-60)side.scrollTop=t-120}mark();
}
function mark(){
  var p=d.querySelector('.page.on');if(!p)return;var now=null;
  each(p.querySelectorAll('.part,.rule'),function(s){if(!s.hidden&&s.getBoundingClientRect().top<130)now=s.id});
  each(p.querySelectorAll('.toc a'),function(a){a.classList.toggle('now',a.getAttribute('href')==='#'+now)});
}
var wait=0;window.addEventListener('scroll',function(){if(!wait)wait=requestAnimationFrame(function(){wait=0;mark()})},{passive:true});
function copies(b,get){var was=b.textContent;if(!navigator.clipboard){b.remove();return}
  b.addEventListener('click',function(){navigator.clipboard.writeText(get()).then(function(){b.textContent='Copied'},function(){b.textContent='Copy failed'}).then(function(){setTimeout(function(){b.textContent=was},1600)})})}
each(d.querySelectorAll('.copyrules'),function(b){copies(b,function(){var p=b.closest('.page');
  return '# '+p.dataset.title+'\n\n'+[].map.call(p.querySelectorAll('.rule'),function(r){var h=r.querySelector('h3').cloneNode(true);h.querySelector('.anchor').remove();var g=r.querySelector('.good pre');
    return '- '+h.textContent.trim()+' ['+r.id+']\n  '+r.querySelector('.meta+p').textContent+(g?'\n\n  ```dart\n'+g.textContent.replace(/^/gm,'  ')+'\n  ```':'')}).join('\n\n')+'\n'})});
each(d.querySelectorAll('.code.good'),function(f){
  var b=d.createElement('button');b.type='button';b.textContent='Copy';copies(b,function(){return f.querySelector('pre').textContent});
  f.querySelector('figcaption').appendChild(b)});
window.addEventListener('hashchange',show);show();
d.addEventListener('click',function(e){var a=e.target.closest('a[href^="#"]');if(a&&a.getAttribute('href')===location.hash)show();if(!e.target.closest('.find'))hits.hidden=true});
menu.addEventListener('click',function(){var o=side.classList.toggle('open');menu.setAttribute('aria-expanded',o)});
var rules=[].map.call(d.querySelectorAll('.rule'),function(r){var h=r.querySelector('h3').cloneNode(true);h.querySelector('.anchor').remove();return{id:r.id,head:h.innerHTML,where:r.closest('.page').dataset.title,text:r.textContent.toLowerCase(),title:(h.textContent+' '+r.id).toLowerCase()}});
q.addEventListener('input',function(){
  var w=q.value.toLowerCase().trim().split(/\s+/).filter(Boolean);hits.innerHTML='';hits.hidden=!w.length;if(!w.length)return;
  function has(t){return w.every(function(x){return t.indexOf(x)>-1})}
  var m=rules.filter(function(r){return has(r.title)}).concat(rules.filter(function(r){return !has(r.title)&&has(r.text)})).slice(0,12);
  if(!m.length){var n=d.createElement('li');n.className='none';n.textContent='No rule mentions that.';hits.appendChild(n)}
  m.forEach(function(r){var li=d.createElement('li'),a=d.createElement('a'),s=d.createElement('small');a.href='#'+r.id;a.innerHTML=r.head;s.textContent=r.where+' · '+r.id;a.appendChild(s);li.appendChild(a);hits.appendChild(li)});
});
d.addEventListener('keydown',function(e){var typing=/INPUT|TEXTAREA/.test(e.target.tagName);
  if((e.key==='/'&&!typing)||(e.key==='k'&&(e.metaKey||e.ctrlKey))){e.preventDefault();q.focus();q.select()}
  if(e.key==='Escape'){hits.hidden=true;closeMenu();if(e.target===q)q.blur()}});
d.getElementById('theme').addEventListener('click',function(){var cur=root.getAttribute('data-theme')||(matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light');root.setAttribute('data-theme',cur==='dark'?'light':'dark')});
})();
