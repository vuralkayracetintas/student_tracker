import { createCipheriv, createDecipheriv, randomBytes } from 'node:crypto';

/** The key that protects the setup keys of the administrators, if configured. */
export function adminKey(value = process.env.DD_ADMIN_KEY) {
  if (!value) return undefined;
  const key = Buffer.from(value, 'base64');
  if (key.length !== 32 || key.toString('base64') !== value)
    throw new Error('DD_ADMIN_KEY must be 32 bytes in base64');
  return key;
}

/** AES-256-GCM as iv, tag and ciphertext. A sealed text opens only for its owner. */
export function seal(key: Buffer, owner: string, text: string) {
  const iv = randomBytes(12);
  const cipher = createCipheriv('aes-256-gcm', key, iv).setAAD(Buffer.from(owner));
  const sealed = Buffer.concat([cipher.update(text, 'utf8'), cipher.final()]);
  return Buffer.concat([iv, cipher.getAuthTag(), sealed]).toString('base64');
}

/** Undefined for another key, another owner or a text that was never sealed. */
export function unseal(key: Buffer, owner: string, sealed: string) {
  const bytes = Buffer.from(sealed, 'base64');
  if (bytes.length <= 28) return undefined;
  try {
    const decipher = createDecipheriv('aes-256-gcm', key, bytes.subarray(0, 12), { authTagLength: 16 })
      .setAAD(Buffer.from(owner))
      .setAuthTag(bytes.subarray(12, 28));
    return Buffer.concat([decipher.update(bytes.subarray(28)), decipher.final()]).toString('utf8');
  } catch {
    return undefined;
  }
}
