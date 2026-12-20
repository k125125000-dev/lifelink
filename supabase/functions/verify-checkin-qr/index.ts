// FR-STA-008, SR-001/002/015: verify HMAC, expiry, bank scope and single use.
import {
  createUserClient,
  getCheckinSecret,
  hashToken,
  isUuid,
  noStoreJson,
  readJson,
  verifyCheckinToken,
} from '../_shared/qr.ts';

Deno.serve(async (request) => {
  if (request.method !== 'POST') return noStoreJson({ error: 'method_not_allowed' }, 405);
  try {
    const supabase = createUserClient(request);
    const { data: authData, error: authError } = await supabase.auth.getUser();
    if (authError || !authData.user) return noStoreJson({ error: 'unauthorized' }, 401);

    const body = await readJson(request);
    if (
      !body ||
      typeof body.token !== 'string' ||
      body.token.length > 4096 ||
      !isUuid(body.blood_bank_id)
    ) {
      return noStoreJson({ error: 'invalid_qr' }, 400);
    }

    const claims = await verifyCheckinToken(body.token, await getCheckinSecret());
    if (!claims) return noStoreJson({ error: 'invalid_qr' }, 400);
    const tokenHash = await hashToken(body.token);
    const { data, error } = await supabase.rpc('consume_checkin_token', {
      p_token_hash: tokenHash,
      p_blood_bank_id: body.blood_bank_id,
    });
    if (error || !data) return noStoreJson({ error: 'invalid_qr_or_not_authorized' }, 403);
    return noStoreJson(data);
  } catch {
    return noStoreJson({ error: 'qr_verification_unavailable' }, 503);
  }
});
