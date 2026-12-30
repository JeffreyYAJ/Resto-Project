import { createClient } from 'npm:@supabase/supabase-js@2';

const appOrigin = Deno.env.get('APP_ORIGIN') ?? '';
const corsHeaders = {
  'Access-Control-Allow-Origin': appOrigin,
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Content-Type': 'application/json; charset=utf-8'
};

function jsonResponse(status: number, body: Record<string, unknown>): Response {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders });
}

function normalizePhone(value: unknown): string | null {
  if (typeof value !== 'string') return null;
  const phone = value.trim().replace(/[()\s.-]/g, '');
  return /^\+[1-9]\d{7,14}$/.test(phone) ? phone : null;
}

async function hmacSha256(value: string, secret: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  );
  const signature = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(value));
  return Array.from(new Uint8Array(signature), (byte) => byte.toString(16).padStart(2, '0')).join('');
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (request.method !== 'POST') {
    return jsonResponse(405, { error: 'method_not_allowed' });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const rateLimitSecret = Deno.env.get('RATE_LIMIT_HMAC_SECRET');
  if (!supabaseUrl || !serviceRoleKey || !rateLimitSecret || rateLimitSecret.length < 32 || !appOrigin) {
    console.error('Customer signup configuration is incomplete.');
    return jsonResponse(503, { error: 'service_unavailable' });
  }

  let payload: Record<string, unknown>;
  try {
    payload = await request.json();
  } catch {
    return jsonResponse(400, { error: 'invalid_request' });
  }

  const firstName = typeof payload.firstName === 'string' ? payload.firstName.trim() : '';
  const lastName = typeof payload.lastName === 'string' ? payload.lastName.trim() : '';
  const phone = normalizePhone(payload.whatsappPhone);
  const password = typeof payload.password === 'string' ? payload.password : '';
  if (!firstName || !lastName || !phone || !password) {
    return jsonResponse(400, { error: 'invalid_request' });
  }

  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false }
  });

  const forwardedIp = request.headers.get('x-forwarded-for')?.split(',')[0]?.trim();
  const clientIp = forwardedIp || request.headers.get('cf-connecting-ip') || 'unknown';
  try {
    const keys = await Promise.all([
      hmacSha256(`ip:${clientIp}`, rateLimitSecret),
      hmacSha256(`phone:${phone}`, rateLimitSecret)
    ]);
    const [{ data: limitValue }, { data: windowValue }] = await Promise.all([
      supabase.from('settings').select('value').eq('key', 'customer_signup_rate_limit').maybeSingle(),
      supabase.from('settings').select('value').eq('key', 'customer_signup_rate_window_seconds').maybeSingle()
    ]);
    const attemptLimit = Number(limitValue?.value?.value ?? 5);
    const windowSeconds = Number(windowValue?.value?.value ?? 900);
    const { data: allowed, error: rateLimitError } = await supabase.rpc('consume_auth_rate_limit', {
      p_key_hashes: keys,
      p_attempt_limit: attemptLimit,
      p_window_seconds: windowSeconds
    });
    if (rateLimitError) throw rateLimitError;
    if (!allowed) return jsonResponse(429, { error: 'too_many_attempts' });
  } catch (error) {
    console.error('Customer signup rate check failed.', error);
    return jsonResponse(503, { error: 'service_unavailable' });
  }

  const { data: reservation, error: reservationError } = await supabase
    .rpc('reserve_customer_identifier')
    .single();
  if (reservationError || !reservation) {
    console.error('Customer identifier reservation failed.', reservationError);
    return jsonResponse(503, { error: 'account_creation_unavailable' });
  }

  const customerIdentifier = reservation.customer_identifier as string;
  const reservationId = reservation.reservation_id as string;
  const authEmail = `${customerIdentifier.toLowerCase()}@auth.restaurant-u.invalid`;
  const { data: createdAuthUser, error: authError } = await supabase.auth.admin.createUser({
    email: authEmail,
    password,
    email_confirm: true,
    app_metadata: { role: 'customer', customer_identifier: customerIdentifier }
  });

  if (authError || !createdAuthUser.user) {
    await supabase.rpc('release_customer_identifier', { p_reservation_id: reservationId });
    console.error('Customer Auth user creation failed.', authError);
    return jsonResponse(400, { error: 'account_creation_failed' });
  }

  const userId = createdAuthUser.user.id;
  const { error: profileError } = await supabase.from('profiles').insert({
    id: userId,
    role: 'customer',
    email: authEmail,
    is_active: true,
    is_suspended: false
  });

  const { error: customerError } = profileError
    ? { error: profileError }
    : await supabase.from('customers').insert({
        customer_id: userId,
        first_name: firstName,
        last_name: lastName,
        whatsapp_phone: phone,
        customer_identifier: customerIdentifier
      });

  if (profileError || customerError) {
    await supabase.from('customers').delete().eq('customer_id', userId);
    await supabase.from('profiles').delete().eq('id', userId);
    await supabase.auth.admin.deleteUser(userId);
    await supabase.rpc('release_customer_identifier', { p_reservation_id: reservationId });
    console.error('Customer profile creation failed.', profileError ?? customerError);
    return jsonResponse(409, { error: 'account_creation_failed' });
  }

  await supabase.rpc('release_customer_identifier', { p_reservation_id: reservationId });
  return jsonResponse(201, {
    customerIdentifier,
    message: 'account_created'
  });
});
