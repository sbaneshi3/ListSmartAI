// Firestore Migration Script
// This script updates all documents with userId "current_user_id" to "dev_user"
// Run this in Firebase Console > Firestore > Query tab

const admin = require('firebase-admin');

// Initialize Firebase Admin (you'll need to add your service account key)
// Download from Firebase Console > Project Settings > Service Accounts
const serviceAccount = require('./path-to-your-service-account-key.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function migrateCollection(collectionName) {
  console.log(`\n=== Migrating ${collectionName} ===`);
  
  const snapshot = await db.collection(collectionName)
    .where('userId', '==', 'current_user_id')
    .get();
  
  console.log(`Found ${snapshot.size} documents to migrate`);
  
  const batch = db.batch();
  let count = 0;
  
  snapshot.forEach((doc) => {
    batch.update(doc.ref, { userId: 'dev_user' });
    count++;
    
    // Firestore batch limit is 500 operations
    if (count === 500) {
      console.log('Committing batch of 500...');
      batch.commit();
      count = 0;
    }
  });
  
  if (count > 0) {
    await batch.commit();
    console.log(`Committed final batch of ${count} documents`);
  }
  
  console.log(`✅ Migrated ${snapshot.size} documents in ${collectionName}`);
}

async function migrateAll() {
  try {
    // Migrate all collections
    await migrateCollection('groceryLists');
    await migrateCollection('shoppingSessions');
    await migrateCollection('priceHistory');
    await migrateCollection('stores');
    await migrateCollection('favoriteRecipes');
    
    console.log('\n✅ Migration complete!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Migration failed:', error);
    process.exit(1);
  }
}

migrateAll();
