//
//  DataValidatorTests.swift
//  ListSmartAITests
//
//  Unit tests for DataValidator utility
//

import XCTest
@testable import ListSmartAI

final class DataValidatorTests: XCTestCase {
    
    // MARK: - String Validation Tests
    
    func testValidateString_ValidInput() {
        let result = DataValidator.validateString("Valid Name", minLength: 1, maxLength: 50)
        XCTAssertNotNil(result)
        XCTAssertEqual(result, "Valid Name")
    }
    
    func testValidateString_TooShort() {
        let result = DataValidator.validateString("", minLength: 1, maxLength: 50)
        XCTAssertNil(result)
    }
    
    func testValidateString_TooLong() {
        let longString = String(repeating: "a", count: 201)
        let result = DataValidator.validateString(longString, minLength: 1, maxLength: 200)
        XCTAssertNil(result)
    }
    
    func testValidateString_WhitespaceOnly() {
        let result = DataValidator.validateString("   ", minLength: 1, maxLength: 50)
        XCTAssertNil(result)
    }
    
    func testValidateString_TrimsWhitespace() {
        let result = DataValidator.validateString("  Valid  ", minLength: 1, maxLength: 50)
        XCTAssertNotNil(result)
        XCTAssertEqual(result, "Valid")
    }
    
    func testValidateString_RemovesControlCharacters() {
        let result = DataValidator.validateString("Valid\nName", minLength: 1, maxLength: 50)
        XCTAssertNotNil(result)
        XCTAssertFalse(result!.contains("\n"))
    }
    
    // MARK: - Email Validation Tests
    
    func testIsValidEmail_ValidEmail() {
        XCTAssertTrue(DataValidator.isValidEmail("test@example.com"))
        XCTAssertTrue(DataValidator.isValidEmail("user.name@domain.co.uk"))
        XCTAssertTrue(DataValidator.isValidEmail("user+tag@example.com"))
    }
    
    func testIsValidEmail_InvalidEmail() {
        XCTAssertFalse(DataValidator.isValidEmail("invalid"))
        XCTAssertFalse(DataValidator.isValidEmail("@example.com"))
        XCTAssertFalse(DataValidator.isValidEmail("user@"))
        XCTAssertFalse(DataValidator.isValidEmail("user @example.com"))
        XCTAssertFalse(DataValidator.isValidEmail(""))
        XCTAssertFalse(DataValidator.isValidEmail(nil))
    }
    
    // MARK: - Price Validation Tests
    
    func testValidatePrice_ValidPrice() {
        XCTAssertEqual(DataValidator.validatePrice(10.99), 10.99)
        XCTAssertEqual(DataValidator.validatePrice(0.01), 0.01)
        XCTAssertEqual(DataValidator.validatePrice(999.99), 999.99)
    }
    
    func testValidatePrice_RoundsToTwoDecimals() {
        XCTAssertEqual(DataValidator.validatePrice(10.999), 11.00)
        XCTAssertEqual(DataValidator.validatePrice(10.994), 10.99)
    }
    
    func testValidatePrice_InvalidPrice() {
        XCTAssertNil(DataValidator.validatePrice(-1.0))
        XCTAssertNil(DataValidator.validatePrice(1000000.0))
        XCTAssertNil(DataValidator.validatePrice(nil))
    }
    
    func testValidatePrice_ZeroIsValid() {
        XCTAssertEqual(DataValidator.validatePrice(0.0), 0.0)
    }
    
    // MARK: - Quantity Validation Tests
    
    func testValidateQuantity_ValidQuantity() {
        XCTAssertEqual(DataValidator.validateQuantity(1), 1)
        XCTAssertEqual(DataValidator.validateQuantity(100), 100)
        XCTAssertEqual(DataValidator.validateQuantity(9999), 9999)
    }
    
    func testValidateQuantity_InvalidQuantity() {
        XCTAssertNil(DataValidator.validateQuantity(0))
        XCTAssertNil(DataValidator.validateQuantity(-1))
        XCTAssertNil(DataValidator.validateQuantity(10000))
        XCTAssertNil(DataValidator.validateQuantity(nil))
    }
    
    // MARK: - List Name Validation Tests
    
    func testValidateListName_ValidName() {
        XCTAssertNotNil(DataValidator.validateListName("Grocery List"))
        XCTAssertNotNil(DataValidator.validateListName("Weekly Shopping 🛒"))
    }
    
    func testValidateListName_InvalidName() {
        XCTAssertNil(DataValidator.validateListName(""))
        XCTAssertNil(DataValidator.validateListName("   "))
        XCTAssertNil(DataValidator.validateListName(String(repeating: "a", count: 101)))
        XCTAssertNil(DataValidator.validateListName(nil))
    }
    
    // MARK: - Item Name Validation Tests
    
    func testValidateItemName_ValidName() {
        XCTAssertNotNil(DataValidator.validateItemName("Milk"))
        XCTAssertNotNil(DataValidator.validateItemName("Organic Whole Milk"))
    }
    
    func testValidateItemName_InvalidName() {
        XCTAssertNil(DataValidator.validateItemName(""))
        XCTAssertNil(DataValidator.validateItemName(String(repeating: "a", count: 101)))
    }
    
    // MARK: - Store Name Validation Tests
    
    func testValidateStoreName_ValidName() {
        XCTAssertNotNil(DataValidator.validateStoreName("Whole Foods"))
        XCTAssertNotNil(DataValidator.validateStoreName("Trader Joe's"))
    }
    
    func testValidateStoreName_InvalidName() {
        XCTAssertNil(DataValidator.validateStoreName(""))
        XCTAssertNil(DataValidator.validateStoreName(String(repeating: "a", count: 101)))
    }
    
    // MARK: - Notes Validation Tests
    
    func testValidateNotes_ValidNotes() {
        XCTAssertNotNil(DataValidator.validateNotes("Buy the organic version"))
        XCTAssertNil(DataValidator.validateNotes("")) // Empty notes should return nil
    }
    
    func testValidateNotes_TooLong() {
        let longNotes = String(repeating: "a", count: 501)
        XCTAssertNil(DataValidator.validateNotes(longNotes))
    }
    
    // MARK: - URL Validation Tests
    
    func testIsValidURL_ValidURL() {
        XCTAssertTrue(DataValidator.isValidURL("https://example.com"))
        XCTAssertTrue(DataValidator.isValidURL("https://api.example.com/path"))
    }
    
    func testIsValidURL_InvalidURL() {
        XCTAssertFalse(DataValidator.isValidURL("http://example.com")) // HTTP not allowed
        XCTAssertFalse(DataValidator.isValidURL("not-a-url"))
        XCTAssertFalse(DataValidator.isValidURL(""))
        XCTAssertFalse(DataValidator.isValidURL(nil))
    }
    
    // MARK: - Invite Code Validation Tests
    
    func testValidateInviteCode_ValidCode() {
        XCTAssertEqual(DataValidator.validateInviteCode("ABC123"), "ABC123")
        XCTAssertEqual(DataValidator.validateInviteCode("abc123"), "ABC123") // Should uppercase
        XCTAssertEqual(DataValidator.validateInviteCode("  XYZ789  "), "XYZ789") // Should trim
    }
    
    func testValidateInviteCode_InvalidCode() {
        XCTAssertNil(DataValidator.validateInviteCode("ABC12")) // Too short
        XCTAssertNil(DataValidator.validateInviteCode("ABC1234")) // Too long
        XCTAssertNil(DataValidator.validateInviteCode("ABC-12")) // Special chars
        XCTAssertNil(DataValidator.validateInviteCode(""))
        XCTAssertNil(DataValidator.validateInviteCode(nil))
    }
    
    // MARK: - SQL Injection Prevention Tests
    
    func testSanitizeForDatabase_RemovesDangerousPatterns() {
        let dangerous = "'; DROP TABLE users; --"
        let result = DataValidator.sanitizeForDatabase(dangerous)
        XCTAssertNotNil(result)
        XCTAssertFalse(result!.contains("DROP"))
        XCTAssertFalse(result!.contains("--"))
    }
    
    func testSanitizeForDatabase_SafeInput() {
        let safe = "Regular grocery list name"
        let result = DataValidator.sanitizeForDatabase(safe)
        XCTAssertEqual(result, safe)
    }
    
    // MARK: - XSS Prevention Tests
    
    func testSanitizeForDisplay_RemovesScriptTags() {
        let malicious = "<script>alert('xss')</script>Hello"
        let result = DataValidator.sanitizeForDisplay(malicious)
        XCTAssertNotNil(result)
        XCTAssertFalse(result!.contains("<script>"))
    }
    
    func testSanitizeForDisplay_EncodesSpecialCharacters() {
        let input = "Test & <tag> \"quoted\""
        let result = DataValidator.sanitizeForDisplay(input)
        XCTAssertNotNil(result)
        XCTAssertTrue(result!.contains("&amp;"))
        XCTAssertTrue(result!.contains("&lt;"))
        XCTAssertTrue(result!.contains("&gt;"))
        XCTAssertTrue(result!.contains("&quot;"))
    }
    
    // MARK: - Performance Tests
    
    func testValidationPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = DataValidator.validateListName("Test List")
                _ = DataValidator.validatePrice(10.99)
                _ = DataValidator.isValidEmail("test@example.com")
            }
        }
    }
}
