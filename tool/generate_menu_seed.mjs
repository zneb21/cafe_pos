// Builds data/seed/menu.json from the Café Nahum menu (posted 2 December 2026).
// Prices are whole pesos here and written as centavos. null = size not offered.
// Also writes the copy bundled in the app (apps/pos/assets/data/menu.json).
// Run: node tool/generate_menu_seed.mjs
import { writeFileSync } from 'node:fs';

const S = {
  i16: 'Iced 16oz', i12: 'Iced 12oz', h12: 'Hot 12oz', h8: 'Hot 8oz',
  tea: 'Tea 16oz', soda: 'Soda 16oz', o20: '20oz', one: 'Regular',
};
const TASTE = ['sweetness', 'ice'];
const DRINK_MODS = [...TASTE, 'milk', 'add-ons', 'extras'];

const categories = [
  ['house-blends', 'Nahum House Blends', 'bar', ['i16', 'i12', 'h12'], DRINK_MODS, [
    ['Nahum Latte', 175, 159, 175], ['Biscoff Latte', 185, 169, 185], ['Coco Latte', 159, 139, 159],
    ['Nutella Latte', 159, 139, 159], ['Dark Mocha', 175, 159, 175], ['White Mocha', 159, 139, 159],
    ['Pumpkin Spice Latte', 169, 149, 169]]],
  ['classic-blends', 'Classic Blends', 'bar', ['i16', 'i12', 'h12', 'h8'], DRINK_MODS, [
    ['Americano', 109, 99, 99, 89], ['Coffee Latte', 119, 109, 119, 109], ['Vanilla Latte', 129, 119, 129, 119],
    ['Caramel Macchiato', 155, 139, 155, 129], ['Spanish Latte', 155, 139, 155, 129],
    ['Vietnamese Latte', 155, 139, 155, 129], ['Salted Caramel Latte', 155, 139, 155, 129]]],
  ['barista-specials', 'Barista Specials', 'bar', ['i16'], DRINK_MODS, [
    ['Mont Blanc', 179], ['Seasalt Cream Latte', 179], ['Pistachio Cream Latte', 190],
    ['Honey Oat Latte', 170], ['Cinnamon Oat Latte', 165]]],
  ['matcha-series', 'Matcha Series', 'bar', ['i16', 'i12', 'h12'], DRINK_MODS, [
    ['Matcha Latte', 139, 129, 139], ['Matcha Oat Latte', 179, 169, 179], ['Dirty Matcha', 179, 169, 179],
    ['Caramel Matcha', 155, 139, 155], ['Seasalt Cream Matcha', 169, 159, null],
    ['Strawberry Matcha', 159, 149, null], ['Biscoff Matcha', 185, 169, 185], ['Coco Matcha', 169, 159, null]]],
  ['milk-drinks', 'Milk Drinks', 'bar', ['i16', 'h12'], DRINK_MODS, [
    ['Biscoff Milk', 119, 119], ['Nutella Milk', 119, 119], ['Strawberry Milk', 119, 119],
    ['Dark Chocolate Milk', 119, 119], ['White Chocolate Milk', 119, 119]]],
  ['fruit-tea', 'Fruit Tea Series', 'bar', ['tea', 'soda'], [...TASTE, 'add-ons'], [
    ['Menta Cubano', 119, 135], ['Strawberry', 119, 135], ['Lemon Blue Ocean', 129, 145],
    ['Passionfruit', 119, 135], ['Lychee', 119, 135]]],
  ['frappes-shakes', 'Milkshakes & Frappés', 'bar', ['o20'], ['sweetness', 'add-ons', 'extras'], [
    ['Biscoff Frappé', 225], ['Nutella Frappé', 225], ['Dark Mocha Frappé', 225], ['White Mocha Frappé', 225],
    ['Biscoff Milkshake', 185], ['Nutella Milkshake', 185], ['Dark Choco Milkshake', 185],
    ['Strawberry Milkshake', 185], ['Matcha Milkshake', 185]]],
  ['snacks', 'Snacks', 'kitchen', ['one'], [], [
    ['Nahum Bacon Double Cheeseburger', 275, 'soon'], ['Nahum Junior Burger', 185, 'soon'],
    ['Meaty Nachos', 135], ['Veggie ’n Salsa Chips', 169], ['Potato Frenzy', 169],
    ['Potato Wedges', 169], ['Quesadilla', 169]]],
  ['sandwiches', 'Sandwiches', 'kitchen', ['one'], [], [
    ['Bacon Eggdrop', 155], ['Grilled Ham ’n Cheese', 165], ['Spamwich', 155],
    ['French Toast ’n Egg', 245], ['Biscoff Sandwich', 109], ['Nutella Sandwich', 109]]],
  ['all-day-breakfast', 'All-Day Breakfast', 'kitchen', ['one'], [], [
    ['Spamsilog', 99], ['Cornsilog', 99], ['Hamsilog', 99], ['Chosilog', 99], ['Tocilog', 99],
    ['Bangsilog', 139, 'soon']]],
  ['rice-meals', 'House Specialty Rice Meals', 'kitchen', ['one'], [], [
    ['Chicken Pastil', 119], ['Cheesy Con Carne', 129], ['Chili Con Carne', 129], ['Bacon Egg Rice', 135],
    ['Hungarian Sausage', 145], ['Sardine Rice', 129], ['Extra Rice', 20]]],
  ['pasta', 'Pasta', 'kitchen', ['one'], [], [
    ['Chicken Cheesy Pesto', 199], ['Red Tuna Pesto', 199], ['Nahum Red Sauce', 199], ['Italian Carbonara', 220]]],
];

const slug = (s) => s.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '')
  .replace(/[’']/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
const peso = (n) => n * 100;

const modifierGroups = [
  { id: 'sweetness', name: 'Sweetness', minSelected: 0, maxSelected: 1, modifiers: [
    { id: 'no-sugar', name: 'No sugar', price: 0 },
    { id: 'less-sweet', name: 'Less sweet', price: 0 },
    { id: 'extra-sweet', name: 'Extra sweet', price: 0 }] },
  { id: 'ice', name: 'Ice', minSelected: 0, maxSelected: 1, icedOnly: true, modifiers: [
    { id: 'no-ice', name: 'No ice', price: 0 },
    { id: 'less-ice', name: 'Less ice', price: 0 },
    { id: 'extra-ice', name: 'Extra ice', price: 0 }] },
  { id: 'milk', name: 'Milk substitute', minSelected: 0, maxSelected: 1, modifiers: [
    { id: 'regular-milk', name: 'Regular milk', price: peso(45) },
    { id: 'oat-milk', name: 'Oat milk', price: peso(50) },
    { id: 'almond-milk', name: 'Almond milk', price: peso(55) }] },
  { id: 'add-ons', name: 'Add-ons', minSelected: 0, maxSelected: 3, modifiers: [
    { id: 'biscoff-biscuit', name: 'Biscoff biscuit', price: peso(25) },
    { id: 'sinkers', name: 'Sinkers', price: peso(20) },
    { id: 'whipped-cream', name: 'Whipped cream', price: peso(40) }] },
  { id: 'extras', name: 'More choices', minSelected: 0, maxSelected: 2, modifiers: [
    { id: 'extra-shot', name: 'Extra espresso shot', price: peso(45) },
    { id: 'syrup', name: 'Syrup', price: peso(15) }] },
];

const seen = new Set();
const out = categories.map(([id, name, station, sizes, mods, items], sortOrder) => ({
  id, name, station, sortOrder,
  items: items.map(([itemName, ...rest]) => {
    const comingSoon = rest.at(-1) === 'soon';
    const prices = comingSoon ? rest.slice(0, -1) : rest;
    if (prices.length !== sizes.length) throw new Error(`${itemName}: price count`);
    let itemId = slug(itemName);
    if (seen.has(itemId)) itemId = `${id}-${itemId}`;
    seen.add(itemId);
    return {
      id: itemId, name: itemName, comingSoon, modifierGroupIds: mods,
      variants: sizes.flatMap((s, i) => prices[i] == null ? [] : [{ id: s, name: S[s], price: peso(prices[i]) }]),
    };
  }),
}));

const seed = {
  source: 'Café Nahum menu posted on Instagram, 2 December 2026',
  currency: 'PHP', priceUnit: 'centavos', modifierGroups, categories: out,
};
const json = JSON.stringify(seed, null, 2) + '\n';
for (const target of ['../data/seed/menu.json', '../apps/pos/assets/data/menu.json']) {
  writeFileSync(new URL(target, import.meta.url), json);
}
console.log(`${out.length} categories, ${out.reduce((n, c) => n + c.items.length, 0)} items`);
