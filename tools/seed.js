process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080';

const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
initializeApp({ projectId: 'demo-trotro-eats' });
const db = getFirestore();

const vendors = [
  { id: 'v1', name: "Auntie Ama's Kitchen", location: 'Main Gate',
    lat: 5.6050, lng: -0.1870 },
  { id: 'v2', name: 'Banku Base', location: 'Hostel B',
    lat: 5.6062, lng: -0.1852 },
  { id: 'v3', name: 'Chop Corner', location: 'Science Block',
    lat: 5.6041, lng: -0.1845 },
];

const menu = {
  v1: [
    ['Jollof with Chicken', 35, 'Rice'], ['Waakye Special', 30, 'Rice'],
    ['Fried Rice and Chicken', 40, 'Rice'], ['Plain Rice and Stew', 25,
      'Rice'], ['Gizzard Jollof', 38, 'Rice'], ['Kelewele', 15, 'Snacks'],
    ['Sobolo (500ml)', 10, 'Drinks'], ['Asaana (500ml)', 10, 'Drinks'],
  ],
  v2: [
    ['Banku and Tilapia', 55, 'Local'], ['Banku and Okro Stew', 35,
      'Local'], ['Fufu and Light Soup', 40, 'Local'], ['Kenkey and Fish',
      30, 'Local'], ['Ampesi and Kontomire', 30, 'Local'], ['Red Red', 25,
      'Local'], ['Tom Brown', 12, 'Breakfast'], ['Hausa Koko and Koose',
      12, 'Breakfast'],
  ],
  v3: [
    ['Chicken Burger', 45, 'Snacks'], ['Beef Shawarma', 40, 'Snacks'],
    ['Chicken Shawarma', 40, 'Snacks'], ['Chips and Sausage', 30,
      'Snacks'], ['Spaghetti Jollof', 30, 'Rice'], ['Indomie and Egg',
      25, 'Snacks'], ['Fruit Salad', 20, 'Snacks'], ['Malt (330ml)', 10,
      'Drinks'],
  ],
};

async function main() {
  let n = 1;
  for (const v of vendors) {
    await db.doc(`vendors/${v.id}`).set({
      name: v.name, location: v.location, isOpen: true,
      lat: v.lat, lng: v.lng,
    });
    for (const [name, price, category] of menu[v.id]) {
      await db.doc(`vendors/${v.id}/meals/m${n}`).set({
        vendorId: v.id,
        name,
        nameLower: name.toLowerCase(),
        description: `${name} from ${v.name}`,
        price,
        category,
        portionsLeft: n % 7 === 0 ? 0 : 10,
      });
      n++;
    }
  }
  // One meal with a single portion, for the transaction test.
  await db.doc('vendors/v1/meals/m2').update({ portionsLeft: 1 });
  console.log(`Seeded ${vendors.length} vendors and ${n - 1} meals.`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
