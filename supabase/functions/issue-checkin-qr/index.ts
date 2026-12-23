// FR-DON-011, SR-015: issue signed, expiring tokens without persisting plaintext.
import {
  createUserClient,
  getCheckinSecret,
  hashToken,
  isUuid,
  noStoreJson,
  readJson,
  signCheckinToken,
} from '../_shared/qr.ts';

Deno.serve(async (request) => {
  if (request.method !== 'POST') return noStoreJson({ error: 'method_not_allowed' }, 405);
  try {
    const supabase = createUserClient(request);
    const { data: authData, error: authError } = await supabase.auth.getUser();
    if (authError || !authData.user) return noStoreJson({ error: 'unauthorized' }, 401);

    const body = await readJson(request);
    if (!body || !isUuid(body.response_id)) return noStoreJson({ error: 'invalid_request' }, 400);

    const { data: expiry, error: expiryError } = await supabase.rpc('get_checkin_qr_expiry');
    if (expiryError || typeof expiry !== 'string' || !Number.isFinite(Date.parse(expiry))) {
      return noStoreJson({ error: 'qr_temporarily_unavailable' }, 503);
    }
    const expiresAt = new Date(expiry);
    if (expiresAt.getTime() <= Date.now()) {
      return noStoreJson({ error: 'qr_temporarily_unavailable' }, 503);
    }
    const key = await getCheckinSecret();
    const tokenId = crypto.randomUUID();
    const token = await signCheckinToken({
      v: 1,
      id: tokenId,
      response_id: body.response_id,
      exp: Math.floor(expiresAt.getTime() / 1000),
    }, key);
    const tokenHash = await hashToken(token);
    const { error: issueError } = await supabase.rpc('issue_checkin_token', {
      p_response_id: body.response_id,
      p_token_id: tokenId,
      p_token_hash: tokenHash,
      p_expires_at: expiresAt.toISOString(),
    });
    if (issueError) return noStoreJson({ error: 'qr_not_available_for_response' }, 409);

    return noStoreJson({ token, expires_at: expiresAt.toISOString() });
  } catch {
    return noStoreJson({ error: 'qr_temporarily_unavailable' }, 503);
  }
});
