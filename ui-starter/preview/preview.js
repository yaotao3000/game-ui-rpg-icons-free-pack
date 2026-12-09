/* The offline browser uses the same asset IDs and texture borders as the Godot demo. */
const { edition, themes } = window.UI_KIT;
const base = document.documentElement.dataset.assetPrefix;
const node = id => document.getElementById(id);
const items = [
  ['Field tonic','heart','Restores 24 health in this preview.'],
  ['Rare blade','sword','A selectable gear slot.'],
  ['Guard emblem','shield','A shield glyph for character sheets.'],
  ['Folded map','map','A route map for the next chapter.'],
  ['Silver coin','coin','A currency icon for menus and shops.'],
  ['Trail pack','backpack','An equipment slot example.']
];
let skin, selected = 0, health = 72;
let assets;
const select = node('skin');
for (const [i, skin] of themes.entries()) select.add(new Option(skin.theme.name, i));
select.value = Math.max(0,themes.findIndex(x=>x.theme.slug==='dark-slate-gold'));
node('edition').textContent = edition==='free'
  ? 'Dark Slate Gold free starter. Try the controls, or resize a nine-slice panel below.'
  : 'Switch between six installed themes and test their components.';

const asset = id => base+assets.get(id).png['1'];
const set = (name,id) => document.documentElement.style.setProperty('--'+name,'url("'+asset(id)+'")');
function render() {
  skin=themes[Number(select.value)];
  assets=new Map(skin.assets.map(row=>[row.id,row]));
  document.documentElement.style.setProperty('--ink',skin.theme.text);
  for (const [name,id] of Object.entries({
    panel:'main-panel',dialogue:'dialogue-box',slot:'slot-normal','slot-active':'slot-selected',
    button:'button-primary-normal',hover:'button-primary-hover',pressed:'button-primary-pressed',
    disabled:'button-primary-disabled',secondary:'button-secondary-normal',
    'health-track':'health-track','health-fill':'health-fill','mana-track':'mana-track','mana-fill':'mana-fill'
  })) set(name,id);
  const grid=node('slots');
  grid.replaceChildren();
  for(const [i,[title,icon]] of items.entries()) {
    const button=document.createElement('button');
    button.type='button';
    button.className='slot';
    button.addEventListener('click',()=>choose(i));
    const preview=new Image(24,24);
    preview.src=asset('icon-'+icon);
    preview.alt='';
    const label=document.createElement('span');
    label.textContent=title;
    button.append(preview,label);
    grid.append(button);
  }
  node('part').replaceChildren();
  for(const row of skin.assets.filter(row=>row.slice_ltrb['1'][0]>0))
    node('part').add(new Option(row.id,row.id));
  node('part').value='main-panel';
  node('gallery').replaceChildren();
  if(node('gallery').parentElement.open) renderGallery();
  choose(selected);
  stretch();
}
function choose(index) {
  selected=index;
  const [title,icon,detail]=items[index];
  node('item-name').textContent=title;
  node('item-image').src=asset('icon-'+icon);
  node('item-detail').textContent=detail;
  node('use').disabled=index!==0;
  node('notice').textContent='Selected '+title+'.';
  Array.from(node('slots').children).forEach((button,i)=>button.setAttribute('aria-pressed',String(i===index)));
}
function setHealth(next, status) {
  health=next;
  node('health-text').textContent=health+' / 100';
  node('fill').style.width=health+'%';
  node('notice').textContent=status;
}
function stretch(){
  const part=assets.get(node('part').value);
  const width=Math.max(part.minimum_display_1x[0],Number(node('size').value));
  const border=part.slice_ltrb['1'][0];
  const target=node('piece');
  target.style.setProperty('--slice',border);
  target.style.setProperty('--border',border+'px');
  target.style.borderImageSource='url("'+asset(part.id)+'")';
  target.style.width=width+'px';
  node('info').textContent=part.id+' · Source '+part.size_1x.join(' × ')+' px · Slice '+border+' px per side · Minimum '+part.minimum_display_1x.join(' × ')+' px';
  node('size-label').textContent=width+' px';
}
function renderGallery() {
  const gallery=node('gallery');
  if(gallery.childElementCount) return;
  for(const row of skin.assets) {
    const tile=document.createElement('figure');
    const preview=new Image();
    preview.src=asset(row.id);
    preview.alt='';
    preview.loading='lazy';
    const title=document.createElement('figcaption');
    title.textContent=row.id;
    tile.append(preview,title);
    gallery.append(tile);
  }
}
select.addEventListener('change',render);
node('use').addEventListener('click',()=>setHealth(Math.min(health+24,100),'Tonic used. Health restored.'));
node('rest').addEventListener('click',()=>setHealth(45,'Health reset for the demo.'));
node('part').addEventListener('change',stretch);
node('size').addEventListener('input',stretch);
node('gallery').parentElement.addEventListener('toggle',renderGallery);
render();
