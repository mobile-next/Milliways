/**
 * Milliways — answering the app's network requests from the test
 *
 * Run:
 *   npx mobilewright test network.test.ts
 */

import { test, expect } from '@mobilewright/test';

test('an unknown coupon shows an error, and works once the server knows it', async ({ device, screen, platform }) => {
  await device.openUrl('milliways://menu/ameglian-major-cow'); // ₭35.00
  await screen.getByText('Add to Order').tap();
  await screen.getByText('View Order').tap();

  // the real server has no such coupon and answers 404
  const couponCode = platform === 'android' ? screen.getByText('Coupon code') : screen.getByLabel('Coupon code');
  await couponCode.fill('ZAPHOD');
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
