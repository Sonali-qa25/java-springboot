Feature: Report Management Functionality

Background:
  Given the API base URL is stored in environment variable "API_BASE_URL"
  And the authorization token is stored in environment variable "AUTH_TOKEN"
  And the content type is set to "application/json"
  And the user is authenticated with valid credentials
  And the request headers contain:
    | Content-Type     | application/json |
    | Authorization    | Bearer ${AUTH_TOKEN} |
    | Accept           | application/json |

Scenario: Create a new report successfully
  Given the user has access to report functionality
  When I send a POST request to "/api/reports" with body:
    """
    {
      "name": "Quarterly Analysis",
      "category": "Financial",
      "fields": {
        "date_range": "Q1 2023",
        "metrics": ["revenue", "expenses", "profit"]
      }
    }
    """
  Then the response status should be 201
  And the response should contain a report with name "Quarterly Analysis"
  And the response should contain a non-empty "id" field
  When I send a GET request to "/api/categories/Financial/reports"
  Then the response status should be 200
  And the response body should contain a report with name "Quarterly Analysis"
  And the report should be visible in the grid view and left panel

Scenario: Report owner can edit report name
  Given the user has created a report with id "report-123"
  When I send a PUT request to "/api/reports/report-123" with body:
    """
    {
      "name": "Updated Test Report"
    }
    """
  Then the response status should be 200
  And the response should contain a report with name "Updated Test Report"
  When I send a GET request to "/api/reports/report-123"
  Then the response status should be 200
  And the response body should contain "Updated Test Report"

Scenario: Non-owner cannot edit report name
  Given the report with id "report-456" is owned by another user
  When I send a PUT request to "/api/reports/report-456" with body:
    """
    {
      "name": "Unauthorized Name Change"
    }
    """
  Then the response status should be 403
  And the response body should contain an error message indicating "You do not have permission to modify this report"
  When I send a GET request to "/api/reports/report-456"
  Then the response status should be 200
  And the response body should not contain "Unauthorized Name Change"

Scenario: Save button appears for report owner on modification
  Given the user has created a report with id "report-123"
  When I send a GET request to "/api/reports/report-123/edit-status"
  Then the response status should be 200
  And the response body should contain:
    """
    {
      "canEdit": true,
      "canSave": true
    }
    """

Scenario: Save button does not appear for non-owners
  Given the report with id "report-456" is owned by another user
  When I send a GET request to "/api/reports/report-456/edit-status"
  Then the response status should be 200
  And the response body should contain:
    """
    {
      "canEdit": false,
      "canSave": false
    }
    """

Scenario: Create new report with special characters in name
  When I send a POST request to "/api/reports" with body:
    """
    {
      "name": "Test@Report#2023!",
      "category": "Financial",
      "fields": {
        "date_range": "Q2 2023",
        "metrics": ["revenue", "expenses", "profit"]
      }
    }
    """
  Then the response status should be 201
  And the response should contain a report with name "Test@Report#2023!"
  When I send a GET request to "/api/categories/Financial/reports"
  Then the response status should be 200
  And the response body should contain a report with name "Test@Report#2023!"

Scenario: Create new report with maximum name length
  Given the maximum report name length is 255 characters
  When I send a POST request to "/api/reports" with body:
    """
    {
      "name": "${255_CHARACTER_STRING}",
      "category": "HR",
      "fields": {
        "employees": ["active", "former"],
        "metrics": ["headcount", "turnover"]
      }
    }
    """
  Then the response status should be 201
  And the response should contain a report with the 255-character name
  When I send a GET request to "/api/categories/HR/reports"
  Then the response status should be 200
  And the response body should contain the report with the 255-character name

Scenario: Attempt to create report with no name
  When I send a POST request to "/api/reports" with body:
    """
    {
      "name": "",
      "category": "Financial",
      "fields": {
        "date_range": "Q3 2023",
        "metrics": ["revenue", "expenses", "profit"]
      }
    }
    """
  Then the response status should be 400
  And the response should contain an error message indicating "Report name is required"

Scenario: Create new report with duplicate name in same category
  Given a report named "Monthly Summary" already exists in category "Financial"
  When I send a POST request to "/api/reports" with body:
    """
    {
      "name": "Monthly Summary",
      "category": "Financial",
      "fields": {
        "date_range": "Q4 2023",
        "metrics": ["revenue", "expenses", "profit"]
      }
    }
    """
  Then the response status should be 409
  And the response should contain an error message indicating "A report with this name already exists in the selected category"

Scenario: Create new report with same name in different category
  Given a report named "Monthly Summary" already exists in category "Financial"
  When I send a POST request to "/api/reports" with body:
    """
    {
      "name": "Monthly Summary",
      "category": "HR",
      "fields": {
        "employees": ["active", "former"],
        "metrics": ["headcount", "turnover"]
      }
    }
    """
  Then the response status should be 201
  And the response should contain a report with name "Monthly Summary"
  When I send a GET request to "/api/categories/HR/reports"
  Then the response status should be 200
  And the response body should contain a report with name "Monthly Summary"
  When I send a GET request to "/api/categories/Financial/reports"
  Then the response status should be 200
  And the response body should contain a report with name "Monthly Summary"
