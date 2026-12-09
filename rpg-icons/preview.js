const {icons, categories, palette} = window.RPG_ICONS;
const byId = id => document.getElementById(id);
const category = byId("category");
const tone = byId("palette");
const search = byId("search");
const grid = byId("icons");
let current;

function addOption(select, label, value) {
  select.add(new Option(label, value));
}
addOption(category, "All categories", "");
for (const item of categories) addOption(category, item.label, item.id);
for (const key of Object.keys(palette)) addOption(tone, key[0].toUpperCase() + key.slice(1), key);
byId("summary").textContent = icons.length === 40
  ? "Try 40 included icons across ten categories, with 64 and 128 px PNGs plus editable SVGs."
  : "Browse 500 icons. Switch palettes, inspect filenames and download individual files.";

function choose(icon) {
  current = icon;
  const image = byId("big");
  image.src = icon.png[tone.value]["128"];
  image.alt = icon.label;
  image.hidden = false;
  byId("name").textContent = icon.label;
  byId("path").textContent = icon.png[tone.value]["128"].split("/").pop();
  byId("png64").href = icon.png[tone.value]["64"];
  byId("png128").href = icon.png[tone.value]["128"];
  byId("svg").href = icon.svg;
  byId("files").hidden = false;
  for (const button of grid.children) {
    button.setAttribute("aria-pressed", String(button.dataset.id === icon.id));
  }
}

function render() {
  document.body.classList.toggle("light-stage", tone.value === "dark");
  const query = search.value.trim().toLowerCase();
  const visible = icons.filter(icon => (!category.value || icon.category === category.value) && icon.label.toLowerCase().includes(query));
  byId("count").textContent = visible.length ? `${visible.length} icons` : "No matches. Try a shorter search or another category.";
  grid.replaceChildren();
  for (const icon of visible) {
    const button = document.createElement("button");
    button.type = "button";
    button.dataset.id = icon.id;
    const preview = new Image(46, 46);
    preview.alt = "";
    preview.src = icon.png[tone.value]["64"];
    preview.loading = "lazy";
    button.append(preview, icon.label);
    button.addEventListener("click", () => choose(icon));
    grid.append(button);
  }
  const match = visible.find(icon => icon.id === current?.id) || visible[0];
  if (match) {
    choose(match);
  } else {
    byId("big").hidden = true;
    byId("files").hidden = true;
    byId("name").textContent = "No matching icon";
    byId("path").textContent = "";
  }
}

for (const field of [category, tone, search]) field.addEventListener("input", render);
render();
