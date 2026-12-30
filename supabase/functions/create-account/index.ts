import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (request.method !== 'POST') return new Response('Method not allowed', { status: 405, headers: corsHeaders });

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? '';
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    return json({ error: 'Configuration indisponible.' }, 500);
  }

  const authorization = request.headers.get('Authorization') ?? '';
  const accessToken = authorization.replace(/^Bearer\s+/i, '');
  const requester = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: `Bearer ${accessToken}` } }
  });
  const { data: authData, error: authError } = await requester.auth.getUser(accessToken);
  if (authError || !authData.user) return json({ error: 'Session invalide.' }, 401);

  const admin = createClient(supabaseUrl, serviceRoleKey);
  const { data: profile } = await admin.from('profiles').select('role').eq('id', authData.user.id).maybeSingle();
  if (profile?.role !== 'admin') return json({ error: 'Accès refusé.' }, 403);

  let body: Record<string, unknown>;
  try { body = await request.json(); } catch { return json({ error: 'Données invalides.' }, 400); }

  const accountType = body.accountType;
  const password = typeof body.password === 'string' ? body.password : '';
  if (!['restaurant', 'restaurant_admin', 'driver'].includes(String(accountType)) || password.length < 8) {
    return json({ error: 'Informations du compte invalides.' }, 400);
  }

  if (accountType === 'restaurant') {
    const name = String(body.name ?? '').trim();
    const slug = String(body.slug ?? '').trim();
    if (!name || !slug) return json({ error: 'Nom et identifiant requis.' }, 400);
    const { data, error } = await admin.from('restaurants').insert({
      name,
      slug,
      contact_phone: body.phone ? String(body.phone) : null
    }).select('id').single();
    if (error) return json({ error: 'Impossible de créer le restaurant.' }, 400);
    return json({ id: data.id }, 201);
  }

  const email = String(body.email ?? '').trim().toLowerCase();
  if (!email || !email.includes('@')) return json({ error: 'Adresse électronique requise.' }, 400);
  const role = accountType === 'restaurant_admin' ? 'restaurant_admin' : 'driver';

  const { data: created, error: createError } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { role }
  });
  if (createError || !created.user) return json({ error: 'Impossible de créer le compte.' }, 400);

  if (accountType === 'restaurant_admin') {
    const restaurantId = String(body.restaurantId ?? '');
    if (!restaurantId) {
      await admin.auth.admin.deleteUser(created.user.id);
      return json({ error: 'Restaurant requis.' }, 400);
    }
    const { error } = await admin.from('restaurant_admins').insert({
      profile_id: created.user.id,
      restaurant_id: restaurantId
    });
    if (error) {
      await admin.auth.admin.deleteUser(created.user.id);
      return json({ error: 'Impossible d’associer le compte au restaurant.' }, 400);
    }
  } else {
    const firstName = String(body.firstName ?? '').trim();
    const lastName = String(body.lastName ?? '').trim();
    const phone = String(body.phone ?? '').trim();
    if (!firstName || !lastName || !phone) {
      await admin.auth.admin.deleteUser(created.user.id);
      return json({ error: 'Informations du livreur requises.' }, 400);
    }
    const { error } = await admin.from('drivers').insert({
      driver_id: created.user.id,
      first_name: firstName,
      last_name: lastName,
      phone
    });
    if (error) {
      await admin.auth.admin.deleteUser(created.user.id);
      return json({ error: 'Impossible de créer le profil du livreur.' }, 400);
    }
  }

  await admin.from('audit_log').insert({
    action: 'account.created',
    actor_type: 'admin',
    actor_id: authData.user.id,
    target_type: role,
    target_id: created.user.id,
    details: { accountType }
  });

  return json({ id: created.user.id }, 201);

  function json(payload: unknown, status = 200) {
    return new Response(JSON.stringify(payload), {
      status,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' }
    });
  }
});
