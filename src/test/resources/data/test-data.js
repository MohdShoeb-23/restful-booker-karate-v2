function fn() {
  const LocalDate = Java.type('java.time.LocalDate');
  const DateTimeFormatter = Java.type('java.time.format.DateTimeFormatter');
  const ThreadLocalRandom = Java.type('java.util.concurrent.ThreadLocalRandom');
  const ISO_DATE = DateTimeFormatter.ISO_LOCAL_DATE;

  const isoDatePlusDays = (days) => LocalDate.now().plusDays(days).format(ISO_DATE);

  const createDefaultBooking = () => {
    const suffix = ThreadLocalRandom.current().nextInt(1000, 9999);
    return {
      firstname: `QA${suffix}`,
      lastname: 'Automation',
      totalprice: 250,
      depositpaid: true,
      bookingdates: {
        checkin: isoDatePlusDays(7),
        checkout: isoDatePlusDays(11)
      },
      additionalneeds: 'Breakfast'
    };
  };

  const createUpdatedBooking = (firstname, lastname) => ({
    firstname: firstname,
    lastname: lastname,
    totalprice: 420,
    depositpaid: false,
    bookingdates: {
      checkin: isoDatePlusDays(14),
      checkout: isoDatePlusDays(19)
    },
    additionalneeds: 'Late Checkout & Dinner'
  });

  const createPartialUpdate = (firstname, totalprice) => ({
    firstname: firstname,
    totalprice: totalprice
  });

  return {
    createDefaultBooking,
    createUpdatedBooking,
    createPartialUpdate
  };
}

