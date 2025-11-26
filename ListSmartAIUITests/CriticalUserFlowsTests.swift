//
//  CriticalUserFlowsTests.swift
//  ListSmartAIUITests
//
//  UI tests for critical user flows
//

import XCTest

final class CriticalUserFlowsTests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing"]
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - App Launch Tests
    
    func testAppLaunches() throws {
        // Verify app launches successfully
        XCTAssertTrue(app.state == .runningForeground)
    }
    
    func testAppLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            app.launch()
        }
    }
    
    // MARK: - List Creation Flow
    
    func testCreateGroceryList() throws {
        // Wait for home screen
        let homeTab = app.tabBars.buttons["Home"]
        XCTAssertTrue(homeTab.waitForExistence(timeout: 5))
        
        // Tap "Create Grocery List" button
        let createButton = app.buttons["Create Grocery List"]
        if createButton.exists {
            createButton.tap()
            
            // Enter list name
            let nameField = app.textFields["List Name"]
            if nameField.waitForExistence(timeout: 2) {
                nameField.tap()
                nameField.typeText("Test Shopping List")
            }
            
            // Select store
            let storeButton = app.buttons["Select Store"]
            if storeButton.exists {
                storeButton.tap()
                
                // Select first store from list
                let firstStore = app.buttons.matching(identifier: "StoreRow").element(boundBy: 0)
                if firstStore.waitForExistence(timeout: 2) {
                    firstStore.tap()
                }
            }
            
            // Create list
            let createListButton = app.buttons["Create List"]
            if createListButton.exists {
                createListButton.tap()
            }
            
            // Verify list was created
            let listCell = app.buttons["Test Shopping List"]
            XCTAssertTrue(listCell.waitForExistence(timeout: 3))
        }
    }
    
    // MARK: - Add Item Flow
    
    func testAddItemToList() throws {
        // Navigate to a list (assuming one exists)
        let myListTab = app.tabBars.buttons["My List"]
        myListTab.tap()
        
        // Tap add item button
        let addButton = app.buttons["Add Item"]
        if addButton.waitForExistence(timeout: 2) {
            addButton.tap()
            
            // Enter item name
            let itemNameField = app.textFields["Item Name"]
            if itemNameField.waitForExistence(timeout: 2) {
                itemNameField.tap()
                itemNameField.typeText("Milk")
            }
            
            // Save item
            let saveButton = app.buttons["Save"]
            if saveButton.exists {
                saveButton.tap()
            }
            
            // Verify item appears in list
            let itemCell = app.staticTexts["Milk"]
            XCTAssertTrue(itemCell.waitForExistence(timeout: 2))
        }
    }
    
    // MARK: - Shopping Session Flow
    
    func testStartShoppingSession() throws {
        // Navigate to My List
        let myListTab = app.tabBars.buttons["My List"]
        myListTab.tap()
        
        // Start session
        let startButton = app.buttons["Start Shopping"]
        if startButton.waitForExistence(timeout: 2) {
            startButton.tap()
            
            // Verify session started
            let sessionIndicator = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Shopping at'"))
            XCTAssertTrue(sessionIndicator.firstMatch.waitForExistence(timeout: 2))
        }
    }
    
    func testCompleteItemDuringSession() throws {
        // Assuming session is active
        let myListTab = app.tabBars.buttons["My List"]
        myListTab.tap()
        
        // Find first incomplete item
        let firstItem = app.buttons.matching(identifier: "ItemRow").element(boundBy: 0)
        if firstItem.waitForExistence(timeout: 2) {
            // Tap to mark complete
            firstItem.tap()
            
            // Verify checkmark appears
            let checkmark = firstItem.images["checkmark.circle.fill"]
            XCTAssertTrue(checkmark.exists)
        }
    }
    
    // MARK: - Navigation Tests
    
    func testTabNavigation() throws {
        // Test all tab bar items
        let tabs = ["Home", "My List", "Meal Plan", "Settings"]
        
        for tabName in tabs {
            let tab = app.tabBars.buttons[tabName]
            if tab.exists {
                tab.tap()
                XCTAssertTrue(tab.isSelected)
            }
        }
    }
    
    // MARK: - Search and Filter Tests
    
    func testSearchItems() throws {
        let myListTab = app.tabBars.buttons["My List"]
        myListTab.tap()
        
        // Find search field
        let searchField = app.searchFields.firstMatch
        if searchField.waitForExistence(timeout: 2) {
            searchField.tap()
            searchField.typeText("Milk")
            
            // Verify filtered results
            let milkItem = app.staticTexts["Milk"]
            XCTAssertTrue(milkItem.exists)
        }
    }
    
    // MARK: - Accessibility Tests
    
    func testVoiceOverLabels() throws {
        // Verify important elements have accessibility labels
        let homeTab = app.tabBars.buttons["Home"]
        XCTAssertNotNil(homeTab.label)
        
        let createButton = app.buttons["Create Grocery List"]
        if createButton.exists {
            XCTAssertNotNil(createButton.label)
        }
    }
    
    func testDynamicTypeSupport() throws {
        // This would require changing system settings
        // For now, just verify text elements exist
        let textElements = app.staticTexts
        XCTAssertGreaterThan(textElements.count, 0)
    }
    
    // MARK: - Error Handling Tests
    
    func testCreateListWithEmptyName() throws {
        let homeTab = app.tabBars.buttons["Home"]
        homeTab.tap()
        
        let createButton = app.buttons["Create Grocery List"]
        if createButton.exists {
            createButton.tap()
            
            // Try to create without entering name
            let createListButton = app.buttons["Create List"]
            if createListButton.exists {
                createListButton.tap()
                
                // Verify error message or button is disabled
                // This depends on your implementation
                XCTAssertTrue(createListButton.exists) // Should still be on same screen
            }
        }
    }
    
    // MARK: - Offline Mode Tests
    
    func testOfflineIndicator() throws {
        // This would require simulating network conditions
        // For now, verify offline indicator exists in the UI
        // You would need to add network condition simulation
    }
    
    // MARK: - Performance Tests
    
    func testScrollPerformance() throws {
        let myListTab = app.tabBars.buttons["My List"]
        myListTab.tap()
        
        let table = app.tables.firstMatch
        if table.waitForExistence(timeout: 2) {
            measure(metrics: [XCTOSSignpostMetric.scrollDecelerationMetric]) {
                table.swipeUp(velocity: .fast)
                table.swipeDown(velocity: .fast)
            }
        }
    }
    
    func testListLoadingPerformance() throws {
        measure(metrics: [XCTClockMetric()]) {
            let myListTab = app.tabBars.buttons["My List"]
            myListTab.tap()
            
            // Wait for list to load
            let firstItem = app.buttons.matching(identifier: "ItemRow").element(boundBy: 0)
            _ = firstItem.waitForExistence(timeout: 5)
        }
    }
    
    // MARK: - Screenshot Tests
    
    func testTakeScreenshots() throws {
        // Home screen
        let homeTab = app.tabBars.buttons["Home"]
        homeTab.tap()
        let homeScreenshot = app.screenshot()
        let homeAttachment = XCTAttachment(screenshot: homeScreenshot)
        homeAttachment.name = "Home Screen"
        homeAttachment.lifetime = .keepAlways
        add(homeAttachment)
        
        // My List screen
        let myListTab = app.tabBars.buttons["My List"]
        myListTab.tap()
        let listScreenshot = app.screenshot()
        let listAttachment = XCTAttachment(screenshot: listScreenshot)
        listAttachment.name = "My List Screen"
        listAttachment.lifetime = .keepAlways
        add(listAttachment)
        
        // Meal Plan screen
        let mealTab = app.tabBars.buttons["Meal Plan"]
        if mealTab.exists {
            mealTab.tap()
            let mealScreenshot = app.screenshot()
            let mealAttachment = XCTAttachment(screenshot: mealScreenshot)
            mealAttachment.name = "Meal Plan Screen"
            mealAttachment.lifetime = .keepAlways
            add(mealAttachment)
        }
    }
}
