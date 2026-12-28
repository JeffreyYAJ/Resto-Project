import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.SUPABASE_URL ?? process.env.PUBLIC_SUPABASE_URL;
const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
const phone = process.env.BOOTSTRAP_ADMIN_PHONE?.trim();
const password = process.env.BOOTSTRAP_ADMIN_PASSWORD;

function fail(message) {
  console.error(message);
  process.exitCode = 1;
}

if (!supabaseUrl || !serviceRoleKey || !phone || !password) {
  fail('Set SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, BOOTSTRAP_ADMIN_PHONE and BOOTSTRAP_ADMIN_PASSWORD in the trusted shell environment.');
} else if (!/^\+[1-9]\d{7,14}$/.test(phone)) {
  fail('BOOTSTRAP_ADMIN_PHONE must use international E.164 format.');
} else {
  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false }
  });

  try {
    const { data: admins, error: lookupError } = await supabase
      .from('profiles')
      .select('id')
      .eq('role', 'admin')
      .limit(1);

    if (lookupError) throw lookupError;
    if (admins?.length) throw new Error('An admin account already exists; bootstrap is disabled.');

    const syntheticEmail = `${phone.replace(/\D/g, '')}@auth.restaurant-u.invalid`;
    const { data: authResult, error: authError } = await supabase.auth.admin.createUser({
      email: syntheticEmail,
      password,
      email_confirm: true,
      app_metadata: { role: 'admin', login_phone: phone }
    });
    if (authError || !authResult.user) throw authError ?? new Error('Auth user creation failed.');

    const { error: profileError } = await supabase.from('profiles').insert({
      id: authResult.user.id,
      role: 'admin',
      email: syntheticEmail,
      login_phone: phone,
      is_active: true,
      is_suspended: false
    });

    if (profileError) {
      await supabase.auth.admin.deleteUser(authResult.user.id);
      throw profileError;
    }

    console.log('Initial admin provisioned. Remove the bootstrap credentials from the shell environment.');
  } catch (error) {
    fail(error instanceof Error ? error.message : 'Admin provisioning failed.');
  } finally {
    process.env.BOOTSTRAP_ADMIN_PASSWORD = '';
  }
}
