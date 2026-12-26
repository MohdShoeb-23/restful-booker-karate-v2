function fn() {
  const env = karate.env || 'dev';

  const getSetting = (sysProp, envVar, fallback) => {
    const fromProp = karate.properties[sysProp];
    if (fromProp && fromProp.trim().length > 0) {
      return fromProp.trim();
    }
    const fromEnv = java.lang.System.getenv(envVar);
    if (fromEnv && fromEnv.trim().length > 0) {
      return fromEnv.trim();
    }
    return fallback;
  };

  const stripTrailingSlash = (url) => (url.endsWith('/') ? url.slice(0, -1) : url);

  const envDefaults = {
    dev: 'https://restful-booker.herokuapp.com',
    staging: 'https://restful-booker.herokuapp.com'
  };

  const rawBaseUrl = getSetting(
    'baseUrl',
    'API_BASE_URL',
    envDefaults[env] || envDefaults.dev
  );
  const baseUrl = stripTrailingSlash(rawBaseUrl);
  const username = getSetting('apiUsername', 'API_USERNAME', 'admin');
  const password = getSetting('apiPassword', 'API_PASSWORD', 'password123');
  const responseTimeoutMs = parseInt(
    getSetting('responseTimeoutMs', 'API_RESPONSE_TIMEOUT_MS', '10000'),
    10
  );
  const consoleLogging = getSetting('consoleLogging', 'ENABLE_CONSOLE_LOGGING', 'false') === 'true';

  // Karate v2 unified logging & declarative secret masking
  // Note: Authorization, Cookie, Set-Cookie, and Proxy-Authorization headers are masked by default.
  karate.configure('connectTimeout', 10000);
  karate.configure('readTimeout', responseTimeoutMs);
  karate.configure('logging', {
    report: 'debug',
    console: consoleLogging ? 'debug' : 'info',
    pretty: true,
    mask: {
      jsonPaths: ['$.password', '$..token']
    }
  });

  // Centralized endpoint paths
  const endpoints = {
    ping: '/ping',
    auth: '/auth',
    bookings: '/booking'
  };

  // Load ES6+ test data builders and contract schemas
  const testData = karate.call('classpath:data/test-data.js');
  const schemas = karate.call('classpath:schemas/booking-schemas.js');

  // Cache one auth token per suite run across parallel virtual threads
  const authResult = karate.callSingle('classpath:helpers/auth.feature', {
    baseUrl: baseUrl,
    username: username,
    password: password
  });

  return {
    env,
    baseUrl,
    username,
    password,
    responseTimeoutMs,
    endpoints,
    testData,
    schemas,
    authToken: authResult.token
  };
}
