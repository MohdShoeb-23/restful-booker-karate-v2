# Restful-Booker — Karate DSL v2 API Automation Framework

A clean, modern **Karate DSL v2.1.5 + JUnit 6 + Java 21 + Maven** API automation framework built against [restful-booker.herokuapp.com](https://restful-booker.herokuapp.com), created as a sibling repository to [`restful-booker-restassured-java`](../restful-booker-restassured-java).

## Why Karate DSL v2?

- **Ground-up v2 Architecture**: Powered by **Java 21 virtual threads** and Karate's native embedded **ES6+ JavaScript engine (`karate-js`)**.
- **Native v2 APIs (no deprecated v1 shims)**: Uses `io.karatelabs.core.Runner`, `SuiteResult`, and `io.karatelabs.junit6.Karate` (`Iterable<DynamicNode>`).
- **Unified v2 Logging & Secret Masking**: Declarative `configure logging` redacts `$.password` and `$..token` automatically alongside v2's default header masking (`Authorization`, `Cookie`, `Set-Cookie`, `Proxy-Authorization`).
- **Built-in Reports**: Rich HTML reports (`target/karate-reports/karate-summary.html`) with full HTTP bodies by default, plus opt-in Cucumber JSON and JUnit XML outputs.
- **Readable DSL & Strict Contracts**: Native Gherkin HTTP steps, friendly assertion failure comments, fuzzy schema matchers, thread-safe `callSingle()` auth token caching, and `afterScenario` / `afterFeature` auto-cleanup.

## Project Structure

```text
restful-booker-karate-v2/
├── .github/workflows/
│   └── api-ci.yml                       # GitHub Actions CI/CD workflow
├── src/test/
│   ├── java/com/api/karate/
│   │   ├── ApiSuiteTest.java            # Parallel Runner + SuiteResult (default)
│   │   └── KarateJUnit6Test.java        # Streaming JUnit 6 @Karate.Test runner
│   └── resources/
│       ├── karate-config.js             # Layered config, v2 logging/masking, callSingle token
│       ├── logback-test.xml             # Scoped Karate v2 SLF4J category loggers
│       ├── data/
│       │   └── test-data.js             # ES6+ dynamic booking payload factory
│       ├── schemas/
│       │   └── booking-schemas.js       # Fuzzy match schema contracts (strict)
│       ├── helpers/
│       │   ├── auth.feature             # Reusable @ignore auth token helper
│       │   └── booking-factory.feature  # Reusable @ignore create/delete helpers
│       └── features/
│           ├── health-check.feature     # GET /ping (201 + SLA)
│           ├── auth.feature             # Valid token + Scenario Outline invalid login
│           ├── booking-crud.feature     # Chained POST -> GET -> PUT -> PATCH -> DELETE -> GET 404
│           ├── booking-query.feature    # List all + filter by unique firstname/lastname
│           ├── booking-negative.feature # 404 non-existent ID + 403 auth/invalid token checks
│           └── booking-contract.feature # Strict schema contract tests
├── .env.example
├── .gitignore
├── pom.xml
└── README.md
```

## REST Assured 7 vs Karate DSL v2 (Sibling Comparison)

| Dimension | `restful-booker-restassured-java` | `restful-booker-karate-v2` |
| :--- | :--- | :--- |
| Engine / Runner | REST Assured 7 + TestNG 7.11 | Karate 2.1.5 + JUnit 6.1.3 (Java 21 virtual threads) |
| Language Style | Layered Java (POJOs, Service Objects) | Gherkin DSL + ES6+ JS (`karate-js`) |
| Schema Validation | JSON Schema Draft-07 (`json-schema-validator`) | Built-in fuzzy matchers (`#string`, `#regex`, `##string`) |
| Auth Token Caching | `BaseTest` helper cache | Thread-safe `karate.callSingle()` |
| Secret Masking | Custom filter / logging toggle | Native `configure logging = { mask: ... }` |
| Reporting | ExtentReports HTML (`target/extent-report/`) | Native Karate HTML + Cucumber JSON + JUnit XML (`target/karate-reports/`) |
| Execution Model | TestNG suite XML + groups | Tag expressions (`-Dkarate.tags=@smoke`) + parallel threads |

## Covered Test Features

| Feature File | Tags | Flows Verified |
| :--- | :--- | :--- |
| `health-check.feature` | `@smoke`, `@regression`, `@health` | `GET /ping` returns `201 Created` within SLA |
| `auth.feature` | `@smoke`, `@regression`, `@auth`, `@negative` | Valid token generation; data-driven invalid credentials return `Bad credentials` |
| `booking-crud.feature` | `@smoke`, `@regression`, `@crud` | Chained `POST` → `GET` → `PUT` → `PATCH` → `DELETE` → `GET (404)` |
| `booking-query.feature` | `@regression`, `@query` | List all bookings; filter by unique `firstname` + `lastname` |
| `booking-negative.feature` | `@regression`, `@security`, `@negative` | `GET` non-existent ID (`404`); `PUT`/`PATCH`/`DELETE` without token (`403`); `DELETE` invalid token (`403`) |
| `booking-contract.feature` | `@smoke`, `@regression`, `@contract` | Strict contract matching for auth, create booking, get booking, and booking ID list |

## Quick Start

### Prerequisites
- **Java 21+** (virtual threads required by Karate v2)
- **Maven 3.9+**

### Run full parallel suite
```bash
mvn clean test
```

### Run smoke, contract, or specific tag slices
```bash
mvn test -Dkarate.tags=@smoke
mvn test -Dkarate.tags=@contract
mvn test -Dkarate.tags="@crud,@query"
mvn test -Dkarate.threads=6 -DbaseUrl=https://restful-booker.herokuapp.com
```

### Run with JUnit 6 streaming dynamic tests
```bash
mvn test -Dtest=KarateJUnit6Test
```

### View Reports
Open `target/karate-reports/karate-summary.html` in any browser to inspect pass/fail status, timelines, and full masked HTTP request/response payloads.

