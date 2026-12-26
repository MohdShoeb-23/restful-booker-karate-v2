@regression @crud
Feature: End-to-End Booking CRUD Lifecycle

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
  Scenario: Complete booking lifecycle (POST -> GET -> PUT -> PATCH -> DELETE -> GET 404)
    # 1. CREATE
    * def createPayload = testData.createDefaultBooking()
    Given path endpoints.bookings
    And header Content-Type = 'application/json'
    And request createPayload
    When method POST
    Then status 200
    # Created booking ID must be a positive integer
    And match response.bookingid == '#number? _ > 0 && _ % 1 == 0'
    # Echoed booking object must match the request payload
    And match response.booking == createPayload
    * def bookingId = response.bookingid
    * def createdBookingId = bookingId

    # 2. READ
    Given path endpoints.bookings, bookingId
    When method GET
    Then status 200
    # Fetched booking must match the originally created payload
    And match response == createPayload

    # 3. FULL UPDATE (PUT)
    * def updatePayload = testData.createUpdatedBooking(createPayload.firstname + 'Upd', 'UpdatedLN')
    Given path endpoints.bookings, bookingId
    And header Content-Type = 'application/json'
    And header Cookie = 'token=' + authToken
    And request updatePayload
    When method PUT
    Then status 200
    # PUT response must reflect the full replacement payload
    And match response == updatePayload

    # 4. PARTIAL UPDATE (PATCH)
    * def patchPayload = testData.createPartialUpdate('PatchedName', 599)
    Given path endpoints.bookings, bookingId
    And header Content-Type = 'application/json'
    And header Cookie = 'token=' + authToken
    And request patchPayload
    When method PATCH
    Then status 200
    # Patched fields must update while unpatched fields stay intact
    And match response.firstname == 'PatchedName'
    And match response.totalprice == 599
    And match response.lastname == updatePayload.lastname
    And match response.additionalneeds == updatePayload.additionalneeds

    # 5. DELETE
    Given path endpoints.bookings, bookingId
    And header Cookie = 'token=' + authToken
    When method DELETE
    Then status 201
    * def createdBookingId = null

    # 6. VERIFY DELETION (GET -> 404)
    Given path endpoints.bookings, bookingId
    When method GET
    Then status 404

