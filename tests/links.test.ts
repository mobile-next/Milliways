/**
 * Milliways — deep links, the in-app web view and the link to the browser
 *
 * Run:
 *   npx mobilewright test links.test.ts
 */

import { test, expect } from '@mobilewright/test';
import type { Device } from '@mobilewright/core';

type DeviceTarget = { platform: string | undefined; deviceType: string | undefined };

const BROWSERS = ['com.apple.mobilesafari', 'com.android.chrome'];

// the browser takes a moment to come to the front after the tap
async function waitForBrowserInForeground(device: Device) {
  await expect.poll(async () => {
    const app = await device.getForegroundApp();
    return BROWSERS.includes(app.bundleId);
  }, { timeout: 15_000 }).toBe(true);
}

test('a link opens the menu, past the welcome screen', async ({ device, screen }) => {
  await device.openUrl('milliways://menu');
  await expect(screen.getByText('MAIN DISHES')).toBeVisible();
});

test('a link opens a dish with the quantity it carries', async ({ device, screen }) => {
  await device.openUrl('milliways://menu/coffee?quantity=3');
  await expect(screen.getByText('Add to Order')).toBeVisible();
  await expect(screen.getByText('₭4.50')).toBeVisible();
  await expect(screen.getByTestId('quantity-value')).toHaveText('3');
});

test('a link opens the order and applies its coupon', async ({ device, screen }) => {
  await device.openUrl('milliways://menu/ameglian-major-cow');
  await screen.getByText('Add to Order').tap();
  await expect(screen.getByText('View Order')).toBeVisible();

  await device.openUrl('milliways://order?coupon=MARVIN');
  await expect(screen.getByText('Your Order')).toBeVisible();
  await expect(screen.getByText('-₭20.00')).toBeVisible();
  await expect(screen.getByText('₭15.00')).toBeVisible(); // 35 - 20
});

test('a link opens the order when the app is not running', async ({ device, screen, bundleId }) => {
  await device.terminateApp(bundleId!);
  await device.openUrl('milliways://order');
  await expect(screen.getByText('Your order is empty')).toBeVisible();
});

test('a link opens the account', async ({ device, screen }) => {
  await device.openUrl('milliways://account');
  await expect(screen.getByText('My Account')).toBeVisible();
  await expect(screen.getByText('Past Orders')).toBeVisible();
});

test('Visit our website opens the browser', async ({ device, screen }) => {
  await device.openUrl('milliways://account');
  await screen.getByTestId('visit-website').tap();
  await waitForBrowserInForeground(device);
});

function requireIOSSimulatorForWebView({ platform, deviceType }: DeviceTarget) {
  test.skip(platform !== 'ios' || deviceType !== 'simulator', 'These WebView examples require the iOS simulator');
}

test('the allergen guide links to the nutrition facts page', async ({ device, screen, platform, deviceType }) => {
  requireIOSSimulatorForWebView({ platform, deviceType });
  await device.openUrl('milliways://allergens');
  const page = await screen.getByWebView().page();

  await page.getByRole('link', { name: 'Nutrition facts' }).click();
  await expect(page).toHaveURL(/nutrition\.html$/);
  await expect(page.getByRole('heading', { name: 'Nutrition Facts' })).toBeVisible();
});

test('the allergen guide is a web page that filters dishes', async ({ device, screen, platform, deviceType }) => {
  requireIOSSimulatorForWebView({ platform, deviceType });
  await device.openUrl('milliways://allergens');
  const page = await screen.getByWebView().page();

  await expect(page.getByRole('heading', { name: 'Allergen Guide' })).toBeVisible();
  await expect(page.getByTestId('dish')).toHaveCount(10);

  await page.getByLabel('Gluten').click();
  await expect(page.getByLabel('Gluten')).toBeChecked();
  await expect(page.getByTestId('result-count')).toHaveText('Showing 8 of 10 dishes');

  await page.getByLabel('Search dishes').fill('float');
  await expect(page.getByTestId('dish')).toHaveCount(1);
  await expect(page.getByTestId('dish')).toContainText('Contains dairy, nuts');

  await page.getByPlaceholder('you@example.com').fill('trillian@milliways.space');
  await page.getByRole('button', { name: 'Notify me' }).click();
  await expect(page.getByTestId('notify-result')).toHaveText('We will email trillian@milliways.space when the menu changes.');
});
