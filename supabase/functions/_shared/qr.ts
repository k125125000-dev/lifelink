import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2';

export type CheckinClaims = { v: 1; id: string; response_id: string; exp: number };
const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export function isUuid(value: unknown): value is string {
  return typeof value === 'string' && uuidPattern.test(value);
}

export function createUserClient(request: Request): SupabaseClient {
  const url = Deno.env.get('SUPABASE_URL');
  const key = Deno.env.get('SUPABASE_ANON_KEY') ?? Deno.env.get('SUPABASE_PUBLISHABLE_KEY');
  const authorization = request.headers.get('Authorization');
  if (!url || !key || !authorization) throw new Error('missing_public_auth_configuration');
  return createClient(url, key, {
    global: { headers: { Authorization: authorization } },
    auth: { autoRefreshToken: false, persistSession: false },
  });
}

export async function getCheckinSecret(): Promise<CryptoKey> {
  const secret = Deno.env.get('QR_SIGNING_SECRET');
  if (!secret || new TextEncoder().encode(secret).length < 32) {
    throw new Error('qr_signing_not_configured');
  }
  return crypto.subtle.importKey('raw', new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign', 'verify']);
}

export function base64UrlEncode(bytes: Uint8Array): string {
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/u, '');
}

export function base64UrlDecode(value: string): Uint8Array {
  const normalized = value.replaceAll('-', '+').replaceAll('_', '/');
  const binary = atob(normalized.padEnd(Math.ceil(normalized.length / 4) * 4, '='));
  return Uint8Array.from(binary, (char) => char.charCodeAt(0));
}

export async function signCheckinToken(claims: CheckinClaims, key: CryptoKey): Promise<string> {
  const encoded = base64UrlEncode(new TextEncoder().encode(JSON.stringify(claims)));
  const signature = new Uint8Array(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(encoded)));
  return `${encoded}.${base64UrlEncode(signature)}`;
}

export async function verifyCheckinToken(token: string, key: CryptoKey): Promise<CheckinClaims | null> {
  if (token.length > 4096) return null;
  const parts = token.split('.');
  if (parts.length !== 2 || !parts[0] || !parts[1]) return null;
  let signature: Uint8Array;
  let claims: unknown;
  try {
    signature = base64UrlDecode(parts[1]);
    claims = JSON.parse(new TextDecoder().decode(base64UrlDecode(parts[0])));
  } catch {
    return null;
  }
  if (signature.byteLength !== 32) return null;
  const valid = await crypto.subtle.verify('HMAC', key, signature, new TextEncoder().encode(parts[0]));
  if (!valid || typeof claims !== 'object' || claims === null) return null;
  const candidate = claims as Partial<CheckinClaims>;
  if (
    candidate.v !== 1 || !isUuid(candidate.id) || !isUuid(candidate.response_id) ||
    !Number.isSafeInteger(candidate.exp) || (candidate.exp ?? 0) * 1000 <= Date.now()
  ) return null;
  return candidate as CheckinClaims;
}

export async function hashToken(token: string): Promise<string> {
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(token)));
  return [...digest].map((byte) => byte.toString(16).padStart(2, '0')).join('');
}

export function noStoreJson(body: unknown, status = 200): Response {
  return Response.json(body, {
    status,
    headers: { 'cache-control': 'no-store', 'content-type': 'application/json' },
  });
}

export async function readJson(request: Request): Promise<Record<string, unknown> | null> {
  const reader = request.body?.getReader();
  if (!reader) return null;
  const chunks: Uint8Array[] = [];
  let total = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      total += value.byteLength;
      if (total > 8192) {
        await reader.cancel();
        return null;
      }
      chunks.push(value);
    }
    const bytes = new Uint8Array(total);
    let offset = 0;
    for (const chunk of chunks) {
      bytes.set(chunk, offset);
      offset += chunk.byteLength;
    }
    const value: unknown = JSON.parse(new TextDecoder().decode(bytes));
    return typeof value === 'object' && value !== null && !Array.isArray(value)
      ? value as Record<string, unknown> : null;
  } catch {
    return null;
  } finally {
    reader.releaseLock();
  }
}
