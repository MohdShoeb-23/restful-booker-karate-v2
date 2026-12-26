@regression @negative
Feature: Negative and Authorization Security Checks

  Background:
    * url baseUrl
    * configure headers = { Accept: 'application/json' }
    * def seedPayload = testData.createDefaultBooking()
    * def seeded = callonce read('classpath:helpers/booking-factory.feature@create') { payload: '#(seedPayload)' }
    * configure afterFeature =
      """
      function() {
        if (seeded && seeded.bookingId) {
          karate.call('classpath:helpers/booking-factory.feature@delete', { bookingId: seeded.bookingId });
        }
      }
      """

  Scenario: GET for a non-existent booking ID returns 404 Not Found
    Given path endpoints.bookings, 999999999
    When method GET
    Then status 404

  @security
  Scenario: PUT without auth token is rejected with 403 Forbidden
    Given path endpoints.bookings, seeded.bookingId
    And header Content-Type = 'application/json'
    And request testData.createUpdatedBooking('NoAuth', 'User')
    When method PUT
    Then status 403

  @security
  Scenario: PATCH without auth token is rejected with 403 Forbidden
    Given path endpoints.bookings, seeded.bookingId
    And header Content-Type = 'application/json'
    And request testData.createPartialUpdate('NoAuthPatch', 111)
    When method PATCH
    Then status 403

  @security
  Scenario: DELETE without auth token is rejected with 403 Forbidden
    Given path endpoints.bookings, seeded.bookingId
    When method DELETE
    Then status 403

  @security
  Scenario: DELETE with an invalid token is rejected with 403 Forbidden
    Given path endpoints.bookings, seeded.bookingId
    And header Cookie = 'token=invalid_token_xyz'
    When method DELETE
    Then status 403

