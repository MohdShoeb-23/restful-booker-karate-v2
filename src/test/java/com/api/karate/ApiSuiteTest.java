package com.api.karate;

import io.karatelabs.core.Runner;
import io.karatelabs.core.SuiteResult;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Primary parallel test runner using native Karate v2 Runner and SuiteResult APIs.
 *
 * <p>Examples:
 * <pre>
 *   mvn test
 *   mvn test -Dkarate.tags=@smoke
 *   mvn test -Dkarate.tags=@contract
 *   mvn test -Dkarate.threads=6 -DbaseUrl=https://restful-booker.herokuapp.com
 * </pre>
 */
class ApiSuiteTest {

    @Test
    void runRestfulBookerSuite() {
        String env = System.getProperty("karate.env", "dev");
        String rawTags = System.getProperty("karate.tags", "~@ignore");
        int threads = parseThreads(System.getProperty("karate.threads", "4"));

        Runner.Builder builder = Runner.path("classpath:features")
                .karateEnv(env)
                .outputJunitXml(true)
                .outputCucumberJson(true);

        if (rawTags != null && !rawTags.isBlank()) {
            for (String tagExpr : rawTags.split("\\s+")) {
                if (!tagExpr.isBlank()) {
                    builder.tags(tagExpr.trim());
                }
            }
        }

        SuiteResult result = builder.parallel(threads);

        assertEquals(
                0,
                result.getScenarioFailedCount(),
                () -> String.join(System.lineSeparator(), result.getErrors())
        );
    }

    private static int parseThreads(String value) {
        try {
            return Math.max(1, Integer.parseInt(value.trim()));
        } catch (NumberFormatException ignored) {
            return 4;
        }
    }
}

