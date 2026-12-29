import { defineConfig, type MobilewrightConfig } from 'mobilewright';
import { MobileNextDriver } from '@mobilewright/driver-mobilenext';
import { MobilecliDriver } from '@mobilewright/driver-mobilecli';
// @browserstack/mobilewright supports mobilewright <0.1.0 only; restore when it supports 1.x
// import { browserStackDriver } from '@browserstack/mobilewright';
import { resolve } from 'node:path';

function requireEnv(names: Array<string>) {
  for (const name of names) {
    if (!(name in process.env)) {
      throw new Error(`Environment variable ${name} must be set before running tests`);
    }
  }
}

// if environmet exists, we'll use another driver and allocate a device on the cloud otherwise we run it on a device locally with mobilecli
const provider = process.env['PROVIDER'] || "mobilecli";

const config: MobilewrightConfig = {
  // tests are in the current directory
  testDir: '.',

  // conformance suite is opt-in, run it with `npm run test:conformance`
  // only the mobilecli and mobilenext drivers support network interception
  ...(process.env['CONFORMANCE']
    ? { testMatch: 'conformance.test.ts' }
    : { testIgnore: ['mobilecli', 'mobilenext'].includes(provider) ? 'conformance.test.ts' : ['conformance.test.ts', 'network.test.ts'] }),

  // if a test fails, don't try it again
  retries: 0,

  // extra headroom for fixture teardown
  timeout: 120_000,

  // bundle identifier of our app under test
  bundleId: 'com.mobilenext.Milliways',

  // terminate and relaunch the app before each test, so every test starts fresh
  autoAppLaunch: true,

  // enable paralllelism on all tests, not just their files
  fullyParallel: true,

  // how many workers (devices) at the same time?
  workers: 1,

  projects: [
    {
      name: "ios-simulator",
      use: {
        platform: "ios",
        deviceType: "simulator",
        installApps: ["../ios/build/Milliways-simulator.zip"],
      },
    },
    {
      name: "ios",
      use: {
        platform: "ios",
        deviceType: "real",
        // the cloud has iPads too, where the welcome screen does not fit yet
        deviceName: /iPhone/,
        osVersion: ">=18",
        installApps: ["../ios/build/Milliways-unsigned.ipa"],
      }
    },
    {
      // only this test runs on Android so far
      name: "android-emulator",
      testMatch: "network.test.ts",
      use: {
        platform: "android",
        deviceType: "emulator",
        installApps: ["../android/build/Milliways.apk"],
      },
    },
  ],

  // we want both list on screen, and an html directory
  reporter: [
    ['list'],
    ['html', { outputFolder: 'mobilewright-report' }],
  ],
};

switch (provider) {
  case 'mobilenext':
  requireEnv(['MOBILENEXT_API_KEY']);
  config.driver = new MobileNextDriver({});
  break;

  // case 'browserstack':
  // requireEnv(['BROWSERSTACK_USERNAME', 'BROWSERSTACK_ACCESS_KEY']);
  // config.driver = new browserStackDriver({});
  // break;

  case 'mobilecli':
  // default driver, local only. MOBILECLI_PATH points at a custom mobilecli binary (e.g. a dev build)
  if (process.env['MOBILECLI_PATH']) {
    config.driver = new MobilecliDriver({ mobilecliPath: process.env['MOBILECLI_PATH'] });
  }
  break;

  default:
  throw new Error(`Unknown provider ${provider}`);
}

export default defineConfig(config);

