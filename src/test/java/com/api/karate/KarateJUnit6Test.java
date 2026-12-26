package com.api.karate;

import io.karatelabs.junit6.Karate;
import org.junit.jupiter.api.DynamicNode;

/**
 * Optional native JUnit 6 streaming dynamic-test runner.
 * Run explicitly with: {@code mvn test -Dtest=KarateJUnit6Test}
 */
class KarateJUnit6Test {

    @Karate.Test
    Iterable<DynamicNode> runAllFeaturesStreaming() {
        String env = System.getProperty("karate.env", "dev");
        String rawTags = System.getProperty("karate.tags", "~@ignore");
        int threads = parseThreads(System.getProperty("karate.threads", "4"));

        Karate runner = Karate.run("classpath:features")
                .karateEnv(env)
                .threads(threads)
                .outputJunitXml(true)
                .outputCucumberJson(true);

        if (rawTags != null && !rawTags.isBlank()) {
            for (String tagExpr : rawTags.split("\\s+")) {
                if (!tagExpr.isBlank()) {
                    runner.tags(tagExpr.trim());
                }
            }
        }

        return runner;
    }

    private static int parseThreads(String value) {
        try {
            return Math.max(1, Integer.parseInt(value.trim()));
        } catch (NumberFormatException ignored) {
            return 4;
        }
    }
}

