import Foundation

// Test script to verify family sharing functionality
print("Testing Family Sharing Functionality")

// Test 1: Create a household with invite code
let testHousehold = Household(
    id: "test_household_123",
    name: "Smith Family",
    ownerId: "alice_user_id",
    inviteCode: "SMITH123"
)

print("Created test household: \(testHousehold.name) with invite code: \(testHousehold.inviteCode)")

// Test 2: Simulate debug household storage
var debugHouseholds: [String: Household] = [:]
debugHouseholds[testHousehold.id] = testHousehold

print("Stored household in debug registry")

// Test 3: Simulate joining with invite code
let joinInviteCode = "SMITH123"
if let foundHousehold = debugHouseholds.values.first(where: { $0.inviteCode == joinInviteCode }) {
    print("Successfully found household '\(foundHousehold.name)' with invite code '\(joinInviteCode)'")
} else {
    print("ERROR: Could not find household with invite code '\(joinInviteCode)'")
}

print("Family sharing test completed")
