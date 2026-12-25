import { z } from 'zod';
import { operation } from '../lessons/openapi';

export const membership = z
  .strictObject({
    plan: z.enum(['monthly', 'yearly', 'gift']).describe('A gift was given without a purchase.'),
    active: z.boolean(),
    endsAt: z.iso.datetime(),
    renews: z.boolean().describe('False after a cancellation. Access still lasts until endsAt.'),
  })
  .nullable();
export const subscription = z.strictObject({
  membership: membership
    .describe('The app membership of this teacher account. Independent of lesson payments.'),
});

export const subscriptionPaths = {
  '/subscription': { get: operation('subscription', [], undefined, subscription) },
};
