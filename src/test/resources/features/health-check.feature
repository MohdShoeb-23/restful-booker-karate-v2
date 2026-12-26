@regression @health
Feature: Restful-Booker Health Check

  Background:
    * url baseUrl

  @smoke
  Scenario: Ping endpoint returns 201 Created within response-time SLA
    Given path endpoints.ping
    When method GET
    Then status 201
    # Health check must return plain-text Created confirmation
    And match response.trim() == 'Created'
    # Response time must stay within configured SLA threshold
    And assert responseTime < responseTimeoutMs

