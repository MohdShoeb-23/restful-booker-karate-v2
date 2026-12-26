@regression @auth
Feature: Authentication Token Management

  Background:
    * url baseUrl
    * header Content-Type = 'application/json'
    * header Accept = 'application/json'

  @smoke
  Scenario: Issue auth token for valid credentials
    Given path endpoints.auth
    And request { username: '#(username)', password: '#(password)' }
    When method POST
    Then status 200
    # Valid credentials must return a non-empty token string
    And match response.token == '#string? _.length > 0'
    # Valid login response must not include an error reason
    And match response.reason == '#notpresent'

  @negative
  Scenario Outline: Reject invalid credentials (<caseName>)
    Given path endpoints.auth
    And request { username: '<user>', password: '<pass>' }
    When method POST
    # Restful-Booker returns HTTP 200 with a failure reason on invalid login
    Then status 200
    # Token must be omitted when authentication fails
    And match response.token == '#notpresent'
    And match response.reason == 'Bad credentials'

    Examples:
      | caseName         | user        | pass             |
      | wrong password   | admin       | wrongPassword123 |
      | unknown username | unknownUser | password123      |
      | empty both       |             |                  |
      | empty password   | admin       |                  |

