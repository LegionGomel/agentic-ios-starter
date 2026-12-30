import XCTest

final class SpecBoardUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAddTaskAndAdvanceOneStage() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest-reset"]
        app.launch()

        let addButton = app.buttons["addTaskButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 15), "Add button should be visible")
        addButton.tap()

        let titleField = app.textFields["titleField"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5), "Title field should appear in the sheet")
        titleField.tap()
        titleField.typeText("UITest Task")

        let criterionField = app.textFields["acceptanceField"]
        criterionField.tap()
        criterionField.typeText("Task appears in Spec and advances to Build")

        let saveButton = app.buttons["saveTaskButton"]
        XCTAssertTrue(saveButton.isEnabled, "Save should be enabled after filling both fields")
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["UITest Task"].waitForExistence(timeout: 5), "New task should appear in the list")

        let stageLabel = app.staticTexts["stage-UITest Task"]
        XCTAssertTrue(stageLabel.waitForExistence(timeout: 5), "Stage badge should exist for the new task")
        XCTAssertEqual(stageLabel.label, "Spec")

        let advanceButton = app.buttons["advance-UITest Task"]
        XCTAssertTrue(advanceButton.waitForExistence(timeout: 5), "Advance button should exist for a non-done task")
        advanceButton.tap()

        let buildPredicate = NSPredicate(format: "label == %@", "Build")
        let buildExpectation = expectation(for: buildPredicate, evaluatedWith: stageLabel)
        wait(for: [buildExpectation], timeout: 5)
    }

    @MainActor
    func testBlankTaskCannotBeSaved() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest-reset"]
        app.launch()

        let addButton = app.buttons["addTaskButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 15))
        addButton.tap()

        let saveButton = app.buttons["saveTaskButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        XCTAssertFalse(saveButton.isEnabled, "Save must stay disabled while required fields are blank")

        let titleField = app.textFields["titleField"]
        titleField.tap()
        titleField.typeText("Only a title")
        XCTAssertFalse(saveButton.isEnabled, "Save must stay disabled without an acceptance criterion")
    }

    @MainActor
    func testFilterByStageAndFilteredEmptyState() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uitest-reset"]
        app.launch()

        let doneFilter = app.buttons["filter-Done"]
        XCTAssertTrue(doneFilter.waitForExistence(timeout: 15), "Filter bar should be visible")
        doneFilter.tap()

        XCTAssertTrue(
            app.staticTexts["Add a task with title and acceptance criterion"].waitForExistence(timeout: 5),
            "Done task should be visible under the Done filter"
        )
        XCTAssertFalse(
            app.staticTexts["Persist tasks across app launches"].exists,
            "Review task should be hidden under the Done filter"
        )

        let specFilter = app.buttons["filter-Spec"]
        specFilter.tap()

        XCTAssertTrue(
            app.staticTexts["Add an empty state with a clear call to action"].waitForExistence(timeout: 5),
            "The Spec task should be visible under the Spec filter"
        )
        XCTAssertFalse(
            app.staticTexts["Add a task with title and acceptance criterion"].exists,
            "Done task should be hidden under the Spec filter"
        )

        let advanceButton = app.buttons["advance-Add an empty state with a clear call to action"]
        XCTAssertTrue(advanceButton.waitForExistence(timeout: 5))
        advanceButton.tap()

        let filteredEmpty = app.staticTexts["filteredEmptyState"]
        XCTAssertTrue(
            filteredEmpty.waitForExistence(timeout: 5),
            "Advancing the last Spec task should show the filtered empty state"
        )
        XCTAssertEqual(filteredEmpty.label, "No tasks in Spec")

        let showAllButton = app.buttons["showAllTasksButton"]
        XCTAssertTrue(showAllButton.waitForExistence(timeout: 5))
        showAllButton.tap()

        XCTAssertTrue(
            app.staticTexts["Add a task with title and acceptance criterion"].waitForExistence(timeout: 5),
            "Show all tasks should return to the unfiltered list"
        )
    }
}
