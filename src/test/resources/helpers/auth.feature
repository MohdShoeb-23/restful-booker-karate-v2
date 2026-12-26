@ignore
Feature: Reusable authentication helper

  Scenario: Create auth token
    Given url baseUrl
    And path '/auth'
    And header Content-Type = 'application/json'
    And header Accept = 'application/json'
    And request { username: '#(username)', password: '#(password)' }
    When method POST
    Then status 200
    # Valid credentials must return a non-empty token string
    And match response.token == '#string? _.length > 0'
    * def token = response.token

