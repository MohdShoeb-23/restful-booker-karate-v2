@regression @query
Feature: Booking Listing and Filtering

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

  Scenario: List all bookings returns a non-empty array of booking IDs
    Given path endpoints.bookings
    When method GET
    Then status 200
    # Sandbox must contain at least one booking record
    And assert response.length > 0
    And match response[0].bookingid == '#number? _ > 0'

  Scenario: Filter bookings by unique firstname and lastname locates the created booking
    * def payload = testData.createDefaultBooking()
    * def created = call read('classpath:helpers/booking-factory.feature@create') { payload: '#(payload)' }
    * def createdBookingId = created.bookingId

    Given path endpoints.bookings
    And params { firstname: '#(payload.firstname)', lastname: '#(payload.lastname)' }
    When method GET
    Then status 200
    * def matchedIds = karate.map(response, x => x.bookingid)
    # Query results must contain the newly created booking ID
    And match matchedIds contains createdBookingId

