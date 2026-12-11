/**
 * Milliways — Find a Restaurant: the nearest restaurant follows the device location
 *
 * Run:
 *   npx mobilewright test restaurants.test.ts
 */

import { test, expect } from '@mobilewright/test';
import type { Device, Dialog, Screen } from '@mobilewright/core';

type DeviceTarget = { platform: string | undefined; deviceType: string | undefined };

const LONDON = { latitude: 51.5074, longitude: -0.1278 };
const MANCHESTER = { latitude: 53.4808, longitude: -2.2426 };
const BOSTON = { latitude: 42.3601, longitude: -71.0589 };

// clearAppData has no real-iOS implementation yet, so tests that need a clean app skip there
function skipWhereClearAppDataIsUnsupported({ platform, deviceType }: DeviceTarget) {
  test.skip(platform === 'ios' && deviceType === 'real', 'clearAppData is not supported on real iOS devices');
}

// wipes the location permission, so the app asks for it again
async function relaunchAppWithCleanData(device: Device, bundleId: string) {
  await device.terminateApp(bundleId);
  await device.clearAppData(bundleId);
  await device.launchApp(bundleId);
}

// the account icon has no id of its own: iOS exposes the SF Symbol name as its identifier, Android has a label
function accountIcon(screen: Screen, platform: string | undefined) {
  if (platform === 'android') {
    return screen.getByLabel('Account');
  }
  return screen.getByTestId('person.circle');
}

async function openFindARestaurant(screen: Screen, platform: string | undefined) {
  await accountIcon(screen, platform).tap();
  await screen.getByTestId('find-restaurant').tap();
  await expect(screen.getByTestId('use-my-location')).toBeVisible();
}

// tapping "Use my location" asks for permission first; returns that prompt, still open
async function askForMyLocation(screen: Screen): Promise<Dialog> {
  const permissionPrompt = screen.waitForEvent('dialog');
  await screen.getByTestId('use-my-location').tap();
  return permissionPrompt;
}

async function expectNearestRestaurant(screen: Screen, name: string, distance: string) {
  await expect(screen.getByTestId('nearest-name')).toHaveText(name);
  await expect(screen.getByTestId('nearest-distance')).toHaveText(distance);
}

test.afterEach(async ({ device }) => {
  await device.setGeolocation(null);
});

test('the nearest restaurant follows the device as it moves', async ({ screen, device, bundleId, platform, deviceType }) => {
  skipWhereClearAppDataIsUnsupported({ platform, deviceType });
  await relaunchAppWithCleanData(device, bundleId!);
  await device.setGeolocation(LONDON);
  await openFindARestaurant(screen, platform);

  const permissionPrompt = await askForMyLocation(screen);
  await permissionPrompt.accept();
  await expectNearestRestaurant(screen, 'Milliways London', 'Less than 1 km away');

  await device.setGeolocation(MANCHESTER);
  await expectNearestRestaurant(screen, 'Milliways London', '262 km away');

  await device.setGeolocation(BOSTON);
  await expectNearestRestaurant(screen, 'Milliways New York', '306 km away');
});

test('without the location permission it says location is off', async ({ screen, device, bundleId, platform, deviceType }) => {
  skipWhereClearAppDataIsUnsupported({ platform, deviceType });
  await relaunchAppWithCleanData(device, bundleId!);
  await openFindARestaurant(screen, platform);

  const permissionPrompt = await askForMyLocation(screen);
  await permissionPrompt.dismiss();
  await expect(screen.getByTestId('nearest-status')).toHaveText('Location is off');
  await expect(screen.getByTestId('use-my-location')).toBeVisible();
});
