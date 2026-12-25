import {
  hashToken,
  signCheckinToken,
  verifyCheckinToken,
  type CheckinClaims,
} from './qr.ts';

const claims: CheckinClaims = {
  v: 1,
  id: '16161616-1616-4616-8616-161616161616',
  response_id: '15151515-1515-4515-8515-151515151515',
  exp: Math.floor(Date.now() / 1000) + 60,
};

Deno.test('signed QR token round-trips, hashes, and rejects tampering', async () => {
  const secret = new TextEncoder().encode('test-only-secret-with-at-least-32-bytes');
  const key = await crypto.subtle.importKey(
    'raw', secret, { name: 'HMAC', hash: 'SHA-256' }, false, ['sign', 'verify'],
  );
  const token = await signCheckinToken(claims, key);
  const verified = await verifyCheckinToken(token, key);
  if (JSON.stringify(verified) !== JSON.stringify(claims)) {
    throw new Error('valid signed token did not round-trip');
  }
  const hash = await hashToken(token);
  if (!/^[0-9a-f]{64}$/.test(hash)) throw new Error('token hash is not SHA-256 hex');
  const [payload, signature] = token.split('.');
  const alteredSignature = `${signature[0] === 'a' ? 'b' : 'a'}${signature.slice(1)}`;
  const tampered = `${payload}.${alteredSignature}`;
  if (await verifyCheckinToken(tampered, key) !== null) {
    throw new Error('tampered token was accepted');
  }
});

Deno.test('expired QR claims are rejected even with a valid signature', async () => {
  const secret = new TextEncoder().encode('test-only-secret-with-at-least-32-bytes');
  const key = await crypto.subtle.importKey(
    'raw', secret, { name: 'HMAC', hash: 'SHA-256' }, false, ['sign', 'verify'],
  );
  const expired = await signCheckinToken({ ...claims, exp: 1 }, key);
  if (await verifyCheckinToken(expired, key) !== null) {
    throw new Error('expired token was accepted');
  }
});
