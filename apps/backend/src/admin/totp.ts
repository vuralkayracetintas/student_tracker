import { createHmac, randomBytes, timingSafeEqual } from 'node:crypto';

// RFC 6238 with the values that authenticator apps assume: SHA-1, 30 s, 6 digits.
const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
const period = 30_000;

/** 160 random bits in base32. */
export function totpSecret() {
  const bits = [...randomBytes(20)].map((byte) => byte.toString(2).padStart(8, '0')).join('');
  return bits.match(/.{5}/g)!.map((part) => alphabet[parseInt(part, 2)]).join('');
}

const decode = (text: string) => {
  const bits = [...text].map((char) => alphabet.indexOf(char).toString(2).padStart(5, '0')).join('');
  return Buffer.from(bits.match(/.{8}/g)!.map((part) => parseInt(part, 2)));
};

export const totpStep = (now: number) => Math.floor(now / period);

export function totpCode(secret: string, step: number) {
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(step));
  const mac = createHmac('sha1', decode(secret)).update(counter).digest();
  const number = mac.readUInt32BE(mac[19] & 15) & 0x7fffffff;
  return String(number % 1_000_000).padStart(6, '0');
}

/** The matching step. One step on either side covers a slow clock or typing. */
export function totpMatch(secret: string, code: string, now = Date.now()) {
  const step = totpStep(now);
  return [step, step - 1, step + 1].find((candidate) =>
    timingSafeEqual(Buffer.from(totpCode(secret, candidate)), Buffer.from(code)),
  );
}
