import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (request.method !== 'POST') return new Response('Method not allowed', { status: 405, headers: corsHeaders });

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  if (!supabaseUrl || !serviceRoleKey) return json({ error: 'Configuration indisponible.' }, 500);

  let body: Record<string, unknown>;
  try { body = await request.json(); } catch { return json({ error: 'Données invalides.' }, 400); }

  const firstName = String(body.firstName ?? '').trim();
  const lastName = String(body.lastName ?? '').trim();
  const whatsappPhone = String(body.whatsappPhone ?? '').trim();
  const password = typeof body.password === 'string' ? body.password : '';
  if (!firstName || !lastName || !whatsappPhone || password.length < 8) {
    return json({ error: 'Informations du compte invalides.' }, 400);
  }

  const admin = createClient(supabaseUrl, serviceRoleKey);
  const { data: identifierData, error: identifierError } = await admin.rpc('generate_customer_identifier');
  if (identifierError || typeof identifierData !== 'string') {
    return json({ error: 'Inscription temporairement indisponible.' }, 503);
  }
  const identifier = identifierData;
  const email = `${identifier.toLowerCase()}@resto-u.local`;

  const { data: created, error: createError } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { role: 'customer', customer_identifier: identifier }
  });
  if (createError || !created.user) return json({ error: 'Impossible de créer le compte.' }, 400);

  const { error: customerError } = await admin.from('customers').insert({
    customer_id: created.user.id,
    first_name: firstName,
    last_name: lastName,
    whatsapp_phone: whatsappPhone,
    customer_identifier: identifier,
    password_hash: 'managed-by-supabase-auth'
  });
  if (customerError) {
    await admin.auth.admin.deleteUser(created.user.id);
    return json({ error: 'Impossible d’enregistrer le compte.' }, 400);
  }

  await admin.from('audit_log').insert({
    action: 'customer.registered', actor_type: 'customer', actor_id: created.user.id,
    target_type: 'customer', target_id: created.user.id, details: { customer_identifier: identifier }
  });

  return json({ identifier, email }, 201);

  function json(payload: unknown, status = 200) {
    return new Response(JSON.stringify(payload), {
      status,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' }
    });
  }
});
