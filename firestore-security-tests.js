/**
 * Firestore Security Rules Test Suite
 * Run with: npm test
 */

const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const fs = require('fs');
const path = require('path');

let testEnv;

// Test users
const alice = { uid: 'alice', email: 'alice@test.com' };
const bob = { uid: 'bob', email: 'bob@test.com' };
const charlie = { uid: 'charlie', email: 'charlie@test.com' };

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'listsmartai-test',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, 'firestore.rules'), 'utf8'),
      host: 'localhost',
      port: 8080,
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

afterEach(async () => {
  await testEnv.clearFirestore();
});

// ============================================
// USERS COLLECTION TESTS
// ============================================

describe('Users Collection Security', () => {
  test('User can read own data', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('users').doc(alice.uid).set({
        id: alice.uid,
        email: alice.email,
      });
    });
    
    await assertSucceeds(aliceDb.collection('users').doc(alice.uid).get());
  });

  test('User cannot read other user data', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('users').doc(bob.uid).set({
        id: bob.uid,
        email: bob.email,
      });
    });
    
    await assertFails(aliceDb.collection('users').doc(bob.uid).get());
  });

  test('User can create own account', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('users').doc(alice.uid).set({
      id: alice.uid,
      email: alice.email,
      displayName: 'Alice',
    }));
  });

  test('User cannot create account for another user', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertFails(aliceDb.collection('users').doc(bob.uid).set({
      id: bob.uid,
      email: bob.email,
    }));
  });

  test('User can update own data', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('users').doc(alice.uid).set({
        id: alice.uid,
        email: alice.email,
      });
    });
    
    await assertSucceeds(aliceDb.collection('users').doc(alice.uid).update({
      displayName: 'Alice Updated',
    }));
  });

  test('User cannot change their ID', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('users').doc(alice.uid).set({
        id: alice.uid,
        email: alice.email,
      });
    });
    
    await assertFails(aliceDb.collection('users').doc(alice.uid).update({
      id: 'different-id',
    }));
  });
});

// ============================================
// HOUSEHOLDS COLLECTION TESTS
// ============================================

describe('Households Collection Security', () => {
  test('User can create household', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('households').doc('household1').set({
      id: 'household1',
      name: 'Alice Family',
      ownerId: alice.uid,
      memberIds: [alice.uid],
      inviteCode: 'ABC123',
    }));
  });

  test('User cannot create household for another user', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertFails(aliceDb.collection('households').doc('household1').set({
      id: 'household1',
      name: 'Bob Family',
      ownerId: bob.uid,
      memberIds: [bob.uid],
      inviteCode: 'ABC123',
    }));
  });

  test('Household member can read household data', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('households').doc('household1').set({
        id: 'household1',
        name: 'Shared Family',
        ownerId: alice.uid,
        memberIds: [alice.uid, bob.uid],
        inviteCode: 'ABC123',
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertSucceeds(bobDb.collection('households').doc('household1').get());
  });

  test('Non-member cannot read household data', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('households').doc('household1').set({
        id: 'household1',
        name: 'Alice Family',
        ownerId: alice.uid,
        memberIds: [alice.uid],
        inviteCode: 'ABC123',
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertFails(bobDb.collection('households').doc('household1').get());
  });

  test('Only owner can update household', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('households').doc('household1').set({
        id: 'household1',
        name: 'Shared Family',
        ownerId: alice.uid,
        memberIds: [alice.uid, bob.uid],
        inviteCode: 'ABC123',
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertFails(bobDb.collection('households').doc('household1').update({
      name: 'Updated Name',
    }));
  });

  test('Only owner can delete household', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('households').doc('household1').set({
        id: 'household1',
        name: 'Shared Family',
        ownerId: alice.uid,
        memberIds: [alice.uid, bob.uid],
        inviteCode: 'ABC123',
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertFails(bobDb.collection('households').doc('household1').delete());
  });
});

// ============================================
// GROCERY LISTS COLLECTION TESTS
// ============================================

describe('Grocery Lists Collection Security', () => {
  test('User can create own grocery list', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('groceryLists').doc('list1').set({
      id: 'list1',
      userId: alice.uid,
      name: 'My Grocery List',
      currentItems: [],
      futureItems: [],
    }));
  });

  test('User cannot create list for another user', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertFails(aliceDb.collection('groceryLists').doc('list1').set({
      id: 'list1',
      userId: bob.uid,
      name: 'Bob List',
      currentItems: [],
      futureItems: [],
    }));
  });

  test('User can read own list', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('groceryLists').doc('list1').set({
        id: 'list1',
        userId: alice.uid,
        name: 'My List',
        currentItems: [],
        futureItems: [],
      });
    });
    
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('groceryLists').doc('list1').get());
  });

  test('User cannot read other user list', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('groceryLists').doc('list1').set({
        id: 'list1',
        userId: alice.uid,
        name: 'Alice List',
        currentItems: [],
        futureItems: [],
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertFails(bobDb.collection('groceryLists').doc('list1').get());
  });

  test('Household member can read shared list', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      // Create household
      await context.firestore().collection('households').doc('household1').set({
        id: 'household1',
        name: 'Shared Family',
        ownerId: alice.uid,
        memberIds: [alice.uid, bob.uid],
        inviteCode: 'ABC123',
      });
      
      // Create shared list
      await context.firestore().collection('groceryLists').doc('list1').set({
        id: 'list1',
        userId: alice.uid,
        householdId: 'household1',
        name: 'Shared List',
        currentItems: [],
        futureItems: [],
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertSucceeds(bobDb.collection('groceryLists').doc('list1').get());
  });

  test('User can update own list', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('groceryLists').doc('list1').set({
        id: 'list1',
        userId: alice.uid,
        name: 'My List',
        currentItems: [],
        futureItems: [],
      });
    });
    
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('groceryLists').doc('list1').update({
      name: 'Updated List',
    }));
  });

  test('User cannot change list owner', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('groceryLists').doc('list1').set({
        id: 'list1',
        userId: alice.uid,
        name: 'My List',
        currentItems: [],
        futureItems: [],
      });
    });
    
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertFails(aliceDb.collection('groceryLists').doc('list1').update({
      userId: bob.uid,
    }));
  });

  test('Only owner can delete list', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('households').doc('household1').set({
        id: 'household1',
        name: 'Shared Family',
        ownerId: alice.uid,
        memberIds: [alice.uid, bob.uid],
        inviteCode: 'ABC123',
      });
      
      await context.firestore().collection('groceryLists').doc('list1').set({
        id: 'list1',
        userId: alice.uid,
        householdId: 'household1',
        name: 'Shared List',
        currentItems: [],
        futureItems: [],
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertFails(bobDb.collection('groceryLists').doc('list1').delete());
  });

  test('List name must be 1-100 characters', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    
    // Empty name should fail
    await assertFails(aliceDb.collection('groceryLists').doc('list1').set({
      id: 'list1',
      userId: alice.uid,
      name: '',
      currentItems: [],
      futureItems: [],
    }));
    
    // 101 character name should fail
    await assertFails(aliceDb.collection('groceryLists').doc('list2').set({
      id: 'list2',
      userId: alice.uid,
      name: 'a'.repeat(101),
      currentItems: [],
      futureItems: [],
    }));
  });
});

// ============================================
// STORES COLLECTION TESTS
// ============================================

describe('Stores Collection Security', () => {
  test('User can create own store', async () => {
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('stores').doc('store1').set({
      id: 'store1',
      userId: alice.uid,
      name: 'Whole Foods',
      address: '123 Main St',
      favoriteItems: [],
    }));
  });

  test('User can read own store', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('stores').doc('store1').set({
        id: 'store1',
        userId: alice.uid,
        name: 'Whole Foods',
        favoriteItems: [],
      });
    });
    
    const aliceDb = testEnv.authenticatedContext(alice.uid).firestore();
    await assertSucceeds(aliceDb.collection('stores').doc('store1').get());
  });

  test('User cannot read other user store', async () => {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().collection('stores').doc('store1').set({
        id: 'store1',
        userId: alice.uid,
        name: 'Whole Foods',
        favoriteItems: [],
      });
    });
    
    const bobDb = testEnv.authenticatedContext(bob.uid).firestore();
    await assertFails(bobDb.collection('stores').doc('store1').get());
  });
});

// ============================================
// UNAUTHENTICATED ACCESS TESTS
// ============================================

describe('Unauthenticated Access', () => {
  test('Unauthenticated user cannot read users', async () => {
    const unauthedDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(unauthedDb.collection('users').doc('alice').get());
  });

  test('Unauthenticated user cannot create list', async () => {
    const unauthedDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(unauthedDb.collection('groceryLists').doc('list1').set({
      id: 'list1',
      userId: 'alice',
      name: 'My List',
      currentItems: [],
      futureItems: [],
    }));
  });
});

console.log('✅ All security rules tests defined. Run with: npm test');
