// Usage: node tools/set_role.js <email> <customer|vendor|rider> [vendorId]
process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';

const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

initializeApp({ projectId: 'demo-trotro-eats' });

async function main() {
  const [email, role, vendorId] = process.argv.slice(2);
  const allowed = ['customer', 'vendor', 'rider'];
  if (!email || !allowed.includes(role)) {
    console.log('Usage: node tools/set_role.js <email> <role> [vendorId]');
    process.exit(1);
  }
  const user = await getAuth().getUserByEmail(email);
  const claims = role === 'vendor' ? { role, vendorId } : { role };
  await getAuth().setCustomUserClaims(user.uid, claims);
  console.log(`Set ${JSON.stringify(claims)} on ${email}`);
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
