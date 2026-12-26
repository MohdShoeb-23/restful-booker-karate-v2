function fn() {
  const bookingDatesSchema = {
    checkin: '#regex ^\\d{4}-\\d{2}-\\d{2}$',
    checkout: '#regex ^\\d{4}-\\d{2}-\\d{2}$'
  };

  const bookingSchema = {
    firstname: '#string? _.length > 0',
    lastname: '#string? _.length > 0',
    totalprice: '#number? _ >= 0 && _ % 1 == 0',
    depositpaid: '#boolean',
    bookingdates: bookingDatesSchema,
    additionalneeds: '##string'
  };

  const bookingCreateResponseSchema = {
    bookingid: '#number? _ >= 1 && _ % 1 == 0',
    booking: bookingSchema
  };

  const bookingIdItemSchema = {
    bookingid: '#number? _ >= 1 && _ % 1 == 0'
  };

  const authResponseSchema = {
    token: '#string? _.length > 0'
  };

  return {
    authResponseSchema,
    bookingSchema,
    bookingCreateResponseSchema,
    bookingIdItemSchema
  };
}

