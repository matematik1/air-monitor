import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    include: ["test/**/*.test.ts"],
    // The first request waits for the local Workers runtime to start.
    testTimeout: 30_000,
    hookTimeout: 60_000,
  },
});
