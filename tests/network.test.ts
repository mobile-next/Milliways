/**
 * Milliways — answering the app's network requests from the test
 *
 * Run:
 *   npx mobilewright test network.test.ts
 */

import { test, expect } from '@mobilewright/test';
import type { Device, Screen } from '@mobilewright/core';

async function orderAmeglianMajorCow(device: Device, screen: Screen) {
  await device.openUrl('milliways://menu/ameglian-major-cow'); // ₭35.00
  await screen.getByText('Add to Order').tap();
  await screen.getByText('View Order').tap();
}

test('an unknown coupon shows an error, and works once the server knows it', async ({ device, screen }) => {
  await orderAmeglianMajorCow(device, screen);

  // the real server has no such coupon and answers 404
  await screen.getByText('Coupon code').fill('ZAPHOD');
  await screen.getByText('Apply').tap();
  await expect(screen.getByText('Invalid coupon code')).toBeVisible();
  await expect(screen.getByText('Place Order')).toBeEnabled();

  let requests = 0;
  await device.route('**/coupons/ZAPHOD.json', async (route) => {
    requests++;
    await route.fulfill({
      json: { name: 'ZAPHOD', description: 'Half price', percentOff: 50, centsOff: 0 },
    });
  });

  // the code is still in the field
  await screen.getByText('Apply').tap();
  await expect(screen.getByText('-₭17.50')).toBeVisible();
  await expect(screen.getByText('₭17.50')).toBeVisible();
  await expect(screen.getByText('Invalid coupon code')).toBeHidden();
  expect(requests).toBe(1);
});

test('a real coupon changed to 100% off makes the order free', async ({ device, screen }) => {
  await orderAmeglianMajorCow(device, screen);

  await device.route('**/coupons/MARVIN.json', async (route) => {
    // the app sends the real request, and the server answers with ₭20 off
    const response = await route.fetch();
    const coupon = await response.json();
    expect(coupon).toMatchObject({ name: 'MARVIN', percentOff: 0, centsOff: 2000 });

    await route.fulfill({ response, json: { ...coupon, percentOff: 100, centsOff: 0 } });
  });

  await screen.getByText('Coupon code').fill('MARVIN');
  await screen.getByText('Apply').tap();
  await expect(screen.getByText('-₭35.00')).toBeVisible();
  await expect(screen.getByText('₭0.00')).toBeVisible();
  await expect(screen.getByText('Your order is free!')).toBeVisible();
});
