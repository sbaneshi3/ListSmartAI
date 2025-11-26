//
//  GroceryListModelTests.swift
//  ListSmartAITests
//
//  Unit tests for GroceryList and GroceryItem models
//

import XCTest
@testable import ListSmartAI

final class GroceryListModelTests: XCTestCase {
    
    // MARK: - GroceryItem Tests
    
    func testGroceryItem_Initialization() {
        let item = GroceryItem(
            name: "Milk",
            quantity: 2,
            unit: "gallon",
            price: 3.99
        )
        
        XCTAssertFalse(item.id.isEmpty)
        XCTAssertEqual(item.name, "Milk")
        XCTAssertEqual(item.quantity, 2)
        XCTAssertEqual(item.unit, "gallon")
        XCTAssertEqual(item.price, 3.99)
        XCTAssertFalse(item.isCompleted)
        XCTAssertNil(item.completedAt)
    }
    
    func testGroceryItem_AutoCategorization() {
        let milkItem = GroceryItem(name: "Milk")
        XCTAssertEqual(milkItem.category, .dairyEggsCheese)
        
        let appleItem = GroceryItem(name: "Apple")
        XCTAssertEqual(appleItem.category, .produce)
        
        let breadItem = GroceryItem(name: "Bread")
        XCTAssertEqual(breadItem.category, .bakery)
        
        let unknownItem = GroceryItem(name: "Unknown Item")
        XCTAssertEqual(unknownItem.category, .other)
    }
    
    func testGroceryItem_Codable() throws {
        let item = GroceryItem(
            name: "Eggs",
            quantity: 1,
            unit: "dozen",
            price: 4.99,
            notes: "Free range"
        )
        
        // Encode
        let encoder = JSONEncoder()
        let data = try encoder.encode(item)
        
        // Decode
        let decoder = JSONDecoder()
        let decodedItem = try decoder.decode(GroceryItem.self, from: data)
        
        XCTAssertEqual(decodedItem.id, item.id)
        XCTAssertEqual(decodedItem.name, item.name)
        XCTAssertEqual(decodedItem.quantity, item.quantity)
        XCTAssertEqual(decodedItem.price, item.price)
        XCTAssertEqual(decodedItem.notes, item.notes)
    }
    
    func testGroceryItem_LegacyDataWithoutCategory() throws {
        // Simulate legacy data without category field
        let json = """
        {
            "id": "123",
            "name": "Milk",
            "quantity": 1,
            "unit": "gallon",
            "isCompleted": false,
            "createdAt": 1697500000,
            "updatedAt": 1697500000
        }
        """
        
        let data = json.data(using: .utf8)!
        let decoder = JSONDecoder()
        
        // Should not crash and should auto-categorize
        let item = try decoder.decode(GroceryItem.self, from: data)
        XCTAssertEqual(item.name, "Milk")
        XCTAssertEqual(item.category, .dairyEggsCheese) // Auto-categorized
    }
    
    // MARK: - GroceryList Tests
    
    func testGroceryList_Initialization() {
        let list = GroceryList(
            name: "Weekly Shopping",
            storeId: "store123",
            userId: "user123"
        )
        
        XCTAssertFalse(list.id.isEmpty)
        XCTAssertEqual(list.name, "Weekly Shopping")
        XCTAssertEqual(list.storeId, "store123")
        XCTAssertEqual(list.userId, "user123")
        XCTAssertTrue(list.currentItems.isEmpty)
        XCTAssertTrue(list.futureItems.isEmpty)
        XCTAssertTrue(list.isActive)
    }
    
    func testGroceryList_AddItem() {
        var list = GroceryList(
            name: "Test List",
            storeId: "store123",
            userId: "user123"
        )
        
        let item = GroceryItem(name: "Milk")
        list.currentItems.append(item)
        
        XCTAssertEqual(list.currentItems.count, 1)
        XCTAssertEqual(list.currentItems[0].name, "Milk")
    }
    
    func testGroceryList_Codable() throws {
        var list = GroceryList(
            name: "Test List",
            storeId: "store123",
            userId: "user123"
        )
        
        let item1 = GroceryItem(name: "Milk")
        let item2 = GroceryItem(name: "Bread")
        list.currentItems = [item1, item2]
        
        // Encode
        let encoder = JSONEncoder()
        let data = try encoder.encode(list)
        
        // Decode
        let decoder = JSONDecoder()
        let decodedList = try decoder.decode(GroceryList.self, from: data)
        
        XCTAssertEqual(decodedList.id, list.id)
        XCTAssertEqual(decodedList.name, list.name)
        XCTAssertEqual(decodedList.currentItems.count, 2)
        XCTAssertEqual(decodedList.currentItems[0].name, "Milk")
        XCTAssertEqual(decodedList.currentItems[1].name, "Bread")
    }
    
    // MARK: - GroceryCategory Tests
    
    func testGroceryCategory_Categorization() {
        // Dairy
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Milk"), .dairyEggsCheese)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Cheese"), .dairyEggsCheese)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Eggs"), .dairyEggsCheese)
        
        // Produce
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Apple"), .produce)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Banana"), .produce)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Spinach"), .produce)
        
        // Bakery
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Bread"), .bakery)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Bagel"), .bakery)
        
        // Pantry
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Rice"), .pantryStaples)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Pasta"), .pantryStaples)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Oil"), .pantryStaples)
        
        // Beverages
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Water"), .beverages)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Coffee"), .beverages)
        
        // Other
        XCTAssertEqual(GroceryCategory.categorize(itemName: "Unknown"), .other)
    }
    
    func testGroceryCategory_CaseInsensitive() {
        XCTAssertEqual(GroceryCategory.categorize(itemName: "MILK"), .dairyEggsCheese)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "milk"), .dairyEggsCheese)
        XCTAssertEqual(GroceryCategory.categorize(itemName: "MiLk"), .dairyEggsCheese)
    }
    
    func testGroceryCategory_DisplayName() {
        XCTAssertEqual(GroceryCategory.dairyEggsCheese.displayName, "Dairy, Eggs & Cheese")
        XCTAssertEqual(GroceryCategory.produce.displayName, "Produce")
        XCTAssertEqual(GroceryCategory.bakery.displayName, "Bakery")
    }
    
    func testGroceryCategory_Icon() {
        XCTAssertEqual(GroceryCategory.dairyEggsCheese.icon, "🥛")
        XCTAssertEqual(GroceryCategory.produce.icon, "🥕")
        XCTAssertEqual(GroceryCategory.bakery.icon, "🍞")
        XCTAssertEqual(GroceryCategory.other.icon, "📦")
    }
    
    // MARK: - Edge Cases
    
    func testGroceryItem_EmptyName() {
        let item = GroceryItem(name: "")
        XCTAssertEqual(item.name, "")
        XCTAssertEqual(item.category, .other) // Should default to other
    }
    
    func testGroceryItem_VeryLongName() {
        let longName = String(repeating: "a", count: 200)
        let item = GroceryItem(name: longName)
        XCTAssertEqual(item.name.count, 200)
    }
    
    func testGroceryItem_SpecialCharacters() {
        let item = GroceryItem(name: "Jalapeño Peppers 🌶️")
        XCTAssertEqual(item.name, "Jalapeño Peppers 🌶️")
    }
    
    func testGroceryItem_NegativeQuantity() {
        let item = GroceryItem(name: "Test", quantity: -1)
        XCTAssertEqual(item.quantity, -1) // Model allows it, validation should catch
    }
    
    func testGroceryItem_NegativePrice() {
        let item = GroceryItem(name: "Test", price: -5.0)
        XCTAssertEqual(item.price, -5.0) // Model allows it, validation should catch
    }
    
    // MARK: - Performance Tests
    
    func testGroceryItem_CreationPerformance() {
        measure {
            for i in 0..<1000 {
                _ = GroceryItem(name: "Item \(i)", quantity: i, price: Double(i))
            }
        }
    }
    
    func testGroceryCategory_CategorizationPerformance() {
        let items = ["Milk", "Apple", "Bread", "Chicken", "Rice", "Water", "Chips", "Soap", "Eggs", "Banana"]
        
        measure {
            for _ in 0..<1000 {
                for item in items {
                    _ = GroceryCategory.categorize(itemName: item)
                }
            }
        }
    }
}
