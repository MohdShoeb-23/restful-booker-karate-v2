@regression @contract
Feature: API Response Contract & Schema Validation

  Background:
    * url baseUrl
    * configure headers = { Accept: 'application/json' }
    * def createdBookingId = null
    * configure afterScenario =
      """
      function() {
        if (createdBookingId) {
          karate.call('classpath:helpers/booking-factory.feature@delete', { bookingId: createdBookingId });
        }
      }
      """

  @smoke
  Scenario: POST /auth response matches auth response contract
    Given path endpoints.auth
    And header Content-Type = 'application/json'
    And request { username: '#(username)', password: '#(password)' }
    When method POST
    Then status 200
    # Strict match enforces required fields, types, and no unexpected properties
    And match response == schemas.authResponseSchema

  @smoke
  Scenario: POST /booking and GET /booking/{id} responses match booking contracts
    * def payload = testData.createDefaultBooking()
    Given path endpoints.bookings
    And header Content-Type = 'application/json'
    And request payload
    When method POST
    Then status 200
    And match response == schemas.bookingCreateResponseSchema
    * def createdBookingId = response.bookingid

    Given path endpoints.bookings, createdBookingId
    When method GET
    Then status 200
    And match response == schemas.bookingSchema

  Scenario: GET /booking list response matches booking ID list contract
    Given path endpoints.bookings
    When method GET
    Then status 200
    And match response == '#[]'
    And assert response.length > 0
    And match each response == schemas.bookingIdItemSchema

