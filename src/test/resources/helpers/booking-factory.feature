@ignore
Feature: Reusable booking lifecycle helpers

  @create
  Scenario: Create a booking
    Given url baseUrl
    And path endpoints.bookings
    And header Content-Type = 'application/json'
    And header Accept = 'application/json'
    And request payload
    When method POST
    Then status 200
    * def bookingId = response.bookingid
    * def booking = response.booking

  @delete
  Scenario: Delete a booking by ID (best-effort cleanup)
    Given url baseUrl
    And path endpoints.bookings, bookingId
    And header Cookie = 'token=' + authToken
    When method DELETE
    # Accept 201 (deleted) or 405 (already deleted in Restful-Booker sandbox)
    * match [201, 405] contains responseStatus

