module.exports = function (config) {
  config.set({
    basePath: "",
    frameworks: ["jasmine"],
    files: [
      {
        pattern: "src/**/*.karma.js",
        watched: false,
      },
    ],
    preprocessors: {
      "src/**/*.karma.js": ["esbuild"],
    },
    esbuild: {
      target: "es2022",
      bundle: true,
      format: "iife",
      jsx: "automatic",
      sourcemap: "inline",
      define: {
        "process.env.NODE_ENV": '"test"',
      },
      singleBundle: true,
    },
    plugins: [
      require("karma-jasmine"),
      require("karma-chrome-launcher"),
      require("karma-esbuild"),
    ],
    reporters: ["progress"],
    browsers: ["ChromeHeadlessNoSandbox"],
    customLaunchers: {
      ChromeHeadlessNoSandbox: {
        base: "ChromeHeadless",
        flags: ["--no-sandbox", "--disable-dev-shm-usage", "--disable-gpu"],
      },
    },
    singleRun: true,
    autoWatch: false,
    browserNoActivityTimeout: 60000,
    captureTimeout: 60000,
  });
};
