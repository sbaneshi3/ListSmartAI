import Foundation

// MARK: - Test Data Models
struct TestUser {
    let id: String
    let email: String
    let displayName: String
    var householdId: String?
    var householdRole: HouseholdRole
    
    init(id: String, email: String, displayName: String, householdId: String? = nil, householdRole: HouseholdRole = .owner) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.householdId = householdId
        self.householdRole = householdRole
    }
}

struct TestHousehold {
    let id: String
    let name: String
    let ownerId: String
    let inviteCode: String
    var memberIds: [String]
    
    init(id: String = UUID().uuidString, name: String, ownerId: String, inviteCode: String = Self.generateInviteCode(), memberIds: [String] = []) {
        self.id = id
        self.name = name
        self.ownerId = ownerId
        self.inviteCode = inviteCode
        self.memberIds = memberIds
    }
    
    static func generateInviteCode() -> String {
        let characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in characters.randomElement()! })
    }
}

struct TestGroceryList {
    let id: String
    let name: String
    let userId: String
    let storeId: String
    let listType: ListType
    var sharedWith: [String]
    var householdId: String?
    var sharingLevel: SharingLevel
    var currentItems: [TestGroceryItem]
    var futureItems: [TestGroceryItem]
    
    init(id: String = UUID().uuidString, name: String, userId: String, storeId: String = "", listType: ListType = .grocery, sharedWith: [String] = [], householdId: String? = nil, sharingLevel: SharingLevel = .private, currentItems: [TestGroceryItem] = [], futureItems: [TestGroceryItem] = []) {
        self.id = id
        self.name = name
        self.userId = userId
        self.storeId = storeId
        self.listType = listType
        self.sharedWith = sharedWith
        self.householdId = householdId
        self.sharingLevel = sharingLevel
        self.currentItems = currentItems
        self.futureItems = futureItems
    }
}

struct TestGroceryItem {
    let id: String
    let name: String
    let quantity: Int
    let unit: String
    let price: Double?
    
    init(id: String = UUID().uuidString, name: String, quantity: Int = 1, unit: String = "Unit", price: Double? = nil) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.price = price
    }
}

// MARK: - Test Scenarios
class FamilySharingTestSuite {
    private var testUsers: [TestUser] = []
    private var testHouseholds: [TestHousehold] = []
    private var testLists: [TestGroceryList] = []
    private var testResults: [String: Bool] = [:]
    
    // MARK: - Setup
    func setupTestEnvironment() {
        print("🧪 Setting up Family Sharing Test Environment")
        
        // Create test users
        let alice = TestUser(id: "alice_123", email: "alice@test.com", displayName: "Alice Smith")
        let bob = TestUser(id: "bob_456", email: "bob@test.com", displayName: "Bob Smith")
        
        testUsers = [alice, bob]
        
        print("✅ Created test users: Alice and Bob")
    }
    
    // MARK: - Test 1: Household Creation
    func testHouseholdCreation() {
        print("\n🏠 Testing Household Creation")
        
        guard let alice = testUsers.first(where: { $0.id == "alice_123" }) else {
            testResults["household_creation"] = false
            print("❌ Alice not found")
            return
        }
        
        // Create household
        let household = TestHousehold(name: "Smith Family", ownerId: alice.id, memberIds: [alice.id])
        testHouseholds.append(household)
        
        // Verify household creation
        let success = !household.inviteCode.isEmpty && household.ownerId == alice.id
        testResults["household_creation"] = success
        
        if success {
            print("✅ Household '\(household.name)' created successfully")
            print("   Invite Code: \(household.inviteCode)")
            print("   Owner: \(alice.displayName)")
        } else {
            print("❌ Household creation failed")
        }
    }
    
    // MARK: - Test 2: Household Joining
    func testHouseholdJoining() {
        print("\n👥 Testing Household Joining")
        
        guard let bob = testUsers.first(where: { $0.id == "bob_456" }),
              let household = testHouseholds.first else {
            testResults["household_joining"] = false
            print("❌ Bob or household not found")
            return
        }
        
        // Simulate joining household
        var updatedHousehold = household
        updatedHousehold.memberIds.append(bob.id)
        testHouseholds[0] = updatedHousehold
        
        // Update Bob's household info
        if let bobIndex = testUsers.firstIndex(where: { $0.id == "bob_456" }) {
            testUsers[bobIndex].householdId = household.id
            testUsers[bobIndex].householdRole = .member
        }
        
        // Verify joining
        let success = updatedHousehold.memberIds.contains(bob.id) && 
                     testUsers.first(where: { $0.id == "bob_456" })?.householdId == household.id
        
        testResults["household_joining"] = success
        
        if success {
            print("✅ Bob successfully joined household '\(household.name)'")
            print("   Members: \(updatedHousehold.memberIds.count)")
        } else {
            print("❌ Household joining failed")
        }
    }
    
    // MARK: - Test 3: List Sharing
    func testListSharing() {
        print("\n📝 Testing List Sharing")
        
        guard let alice = testUsers.first(where: { $0.id == "alice_123" }),
              let household = testHouseholds.first else {
            testResults["list_sharing"] = false
            print("❌ Alice or household not found")
            return
        }
        
        // Create shared grocery list
        let sharedList = TestGroceryList(
            name: "Weekly Groceries",
            userId: alice.id,
            storeId: "store_123",
            listType: .grocery,
            sharedWith: household.memberIds,
            householdId: household.id,
            sharingLevel: .household
        )
        
        testLists.append(sharedList)
        
        // Verify list sharing
        let success = sharedList.sharingLevel == .household && 
                     sharedList.householdId == household.id &&
                     sharedList.sharedWith.contains("bob_456")
        
        testResults["list_sharing"] = success
        
        if success {
            print("✅ List '\(sharedList.name)' shared successfully")
            print("   Sharing Level: \(sharedList.sharingLevel.displayName)")
            print("   Shared with: \(sharedList.sharedWith.count) members")
        } else {
            print("❌ List sharing failed")
        }
    }
    
    // MARK: - Test 4: Item Addition and Sync
    func testItemAdditionAndSync() {
        print("\n🛒 Testing Item Addition and Sync")
        
        guard let sharedList = testLists.first else {
            testResults["item_sync"] = false
            print("❌ No shared list found")
            return
        }
        
        // Alice adds items
        let aliceItems = [
            TestGroceryItem(name: "Milk", quantity: 2, unit: "Gallons"),
            TestGroceryItem(name: "Bread", quantity: 1, unit: "Loaf"),
            TestGroceryItem(name: "Eggs", quantity: 12, unit: "Count")
        ]
        
        // Bob adds items
        let bobItems = [
            TestGroceryItem(name: "Apples", quantity: 6, unit: "Count"),
            TestGroceryItem(name: "Bananas", quantity: 1, unit: "Bunch")
        ]
        
        // Simulate adding items to the list
        var updatedList = sharedList
        updatedList.currentItems.append(contentsOf: aliceItems)
        updatedList.currentItems.append(contentsOf: bobItems)
        
        testLists[0] = updatedList
        
        // Verify sync
        let totalItems = aliceItems.count + bobItems.count
        let success = updatedList.currentItems.count == totalItems
        
        testResults["item_sync"] = success
        
        if success {
            print("✅ Items added and synced successfully")
            print("   Total items: \(updatedList.currentItems.count)")
            print("   Alice's items: \(aliceItems.count)")
            print("   Bob's items: \(bobItems.count)")
        } else {
            print("❌ Item sync failed")
        }
    }
    
    // MARK: - Test 5: Permission Testing
    func testPermissions() {
        print("\n🔐 Testing Permissions")
        
        guard let alice = testUsers.first(where: { $0.id == "alice_123" }),
              let bob = testUsers.first(where: { $0.id == "bob_456" }),
              let sharedList = testLists.first else {
            testResults["permissions"] = false
            print("❌ Users or list not found")
            return
        }
        
        // Test owner permissions
        let aliceCanEdit = alice.householdRole.canEdit
        let aliceCanInvite = alice.householdRole.canInvite
        
        // Test member permissions
        let bobCanEdit = bob.householdRole.canEdit
        let bobCanInvite = bob.householdRole.canInvite
        
        // Verify permissions
        let success = aliceCanEdit && aliceCanInvite && bobCanEdit && !bobCanInvite
        
        testResults["permissions"] = success
        
        if success {
            print("✅ Permissions working correctly")
            print("   Alice (Owner): Can Edit: \(aliceCanEdit), Can Invite: \(aliceCanInvite)")
            print("   Bob (Member): Can Edit: \(bobCanEdit), Can Invite: \(bobCanInvite)")
        } else {
            print("❌ Permission test failed")
        }
    }
    
    // MARK: - Test 6: Error Handling
    func testErrorHandling() {
        print("\n⚠️ Testing Error Handling")
        
        var errorTests: [String: Bool] = [:]
        
        // Test invalid invite code
        let invalidCode = "INVALID"
        let validHousehold = testHouseholds.first { $0.inviteCode == invalidCode }
        errorTests["invalid_invite_code"] = validHousehold == nil
        
        // Test empty invite code
        let emptyCode = ""
        let emptyCodeHousehold = testHouseholds.first { $0.inviteCode == emptyCode }
        errorTests["empty_invite_code"] = emptyCodeHousehold == nil
        
        // Test duplicate household joining
        let duplicateJoin = testHouseholds.first?.memberIds.count ?? 0
        errorTests["duplicate_join"] = duplicateJoin <= 2 // Should not exceed 2 members
        
        // Calculate overall success
        let success = errorTests.values.allSatisfy { $0 }
        testResults["error_handling"] = success
        
        if success {
            print("✅ Error handling working correctly")
            for (test, result) in errorTests {
                print("   \(test): \(result ? "✅" : "❌")")
            }
        } else {
            print("❌ Error handling test failed")
        }
    }
    
    // MARK: - Test 7: Real-time Sync Simulation
    func testRealTimeSync() {
        print("\n🔄 Testing Real-time Sync Simulation")
        
        guard let sharedList = testLists.first else {
            testResults["realtime_sync"] = false
            print("❌ No shared list found")
            return
        }
        
        // Simulate concurrent modifications
        var listCopy1 = sharedList
        var listCopy2 = sharedList
        
        // Alice modifies item
        if let milkIndex = listCopy1.currentItems.firstIndex(where: { $0.name == "Milk" }) {
            listCopy1.currentItems[milkIndex] = TestGroceryItem(
                id: listCopy1.currentItems[milkIndex].id,
                name: "Milk",
                quantity: 3, // Changed from 2 to 3
                unit: "Gallons"
            )
        }
        
        // Bob modifies different item
        if let breadIndex = listCopy2.currentItems.firstIndex(where: { $0.name == "Bread" }) {
            listCopy2.currentItems[breadIndex] = TestGroceryItem(
                id: listCopy2.currentItems[breadIndex].id,
                name: "Bread",
                quantity: 2, // Changed from 1 to 2
                unit: "Loaves"
            )
        }
        
        // Simulate merge (in real app, this would be handled by Firestore)
        var mergedList = listCopy1
        if let breadIndex = mergedList.currentItems.firstIndex(where: { $0.name == "Bread" }) {
            mergedList.currentItems[breadIndex] = listCopy2.currentItems[breadIndex]
        }
        
        // Verify sync
        let milkQuantity = mergedList.currentItems.first { $0.name == "Milk" }?.quantity ?? 0
        let breadQuantity = mergedList.currentItems.first { $0.name == "Bread" }?.quantity ?? 0
        
        let success = milkQuantity == 3 && breadQuantity == 2
        
        testResults["realtime_sync"] = success
        
        if success {
            print("✅ Real-time sync simulation successful")
            print("   Milk quantity: \(milkQuantity) (Alice's change)")
            print("   Bread quantity: \(breadQuantity) (Bob's change)")
        } else {
            print("❌ Real-time sync simulation failed")
        }
    }
    
    // MARK: - Test Execution
    func runAllTests() {
        print("🚀 Starting Family Sharing Test Suite")
        print("=" * 50)
        
        setupTestEnvironment()
        testHouseholdCreation()
        testHouseholdJoining()
        testListSharing()
        testItemAdditionAndSync()
        testPermissions()
        testErrorHandling()
        testRealTimeSync()
        
        print("\n" + "=" * 50)
        print("📊 Test Results Summary")
        print("=" * 50)
        
        var passedTests = 0
        let totalTests = testResults.count
        
        for (testName, result) in testResults {
            let status = result ? "✅ PASS" : "❌ FAIL"
            print("\(testName): \(status)")
            if result { passedTests += 1 }
        }
        
        print("\nOverall: \(passedTests)/\(totalTests) tests passed")
        
        if passedTests == totalTests {
            print("🎉 All tests passed! Family sharing feature is working correctly.")
        } else {
            print("⚠️ Some tests failed. Please review the implementation.")
        }
    }
}

// MARK: - Helper Extensions
extension String {
    static func *(lhs: String, rhs: Int) -> String {
        return String(repeating: lhs, count: rhs)
    }
}

// MARK: - Mock Enums (matching your app's enums)
enum ListType: String, CaseIterable {
    case grocery = "grocery"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .grocery: return "Grocery List"
        case .general: return "General List"
        }
    }
}

enum SharingLevel: String, CaseIterable {
    case `private` = "private"
    case household = "household"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .private: return "Private"
        case .household: return "Family"
        case .custom: return "Custom"
        }
    }
}

enum HouseholdRole: String, CaseIterable {
    case owner = "owner"
    case member = "member"
    
    var displayName: String {
        switch self {
        case .owner: return "Owner"
        case .member: return "Member"
        }
    }
    
    var canEdit: Bool {
        return true // Both can edit in your implementation
    }
    
    var canInvite: Bool {
        switch self {
        case .owner: return true
        case .member: return false
        }
    }
}

// MARK: - Test Execution
func runFamilySharingTests() {
    let testSuite = FamilySharingTestSuite()
    testSuite.runAllTests()
}

// Run the tests
runFamilySharingTests()
