import { z } from 'zod';
import { operation } from '../lessons/openapi';

export const subscription = z.strictObject({
  membership: z
    .strictObject({
      plan: z.enum(['monthly', 'yearly']),
      active: z.boolean(),
      endsAt: z.iso.datetime(),
      renews: z.boolean().describe('False after a cancellation. Access still lasts until endsAt.'),
    })
    .nullable()
    .describe('The app membership of this teacher account. Independent of lesson payments.'),
});

export const subscriptionPaths = {
  '/subscription': { get: operation('subscription', [], undefined, subscription) },
};
