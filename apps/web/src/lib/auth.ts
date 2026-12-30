import { supabase } from './supabase';

const AUTH_EMAIL_SUFFIX = '@auth.restaurant-u.invalid';

export type CustomerRegistration = {
  firstName: string;
  lastName: string;
  whatsappPhone: string;
  password: string;
};

export type CustomerRegistrationResult = {
  customerIdentifier: string;
  message: string;
};

function normalizeCustomerIdentifier(identifier: string): string {
  return identifier.trim().toUpperCase();
}

export async function registerCustomer(
  registration: CustomerRegistration
): Promise<CustomerRegistrationResult> {
  const { data, error } = await supabase.functions.invoke<CustomerRegistrationResult>('create-customer', {
    body: registration
  });

  if (error || !data?.customerIdentifier) {
    throw new Error('account_creation_failed');
  }

  return data;
}

export async function signInCustomer(identifier: string, password: string) {
  const normalizedIdentifier = normalizeCustomerIdentifier(identifier);
  if (!/^\d[A-Z]\d{2}$/.test(normalizedIdentifier)) {
    throw new Error('invalid_credentials');
  }

  const { data, error } = await supabase.auth.signInWithPassword({
    email: `${normalizedIdentifier.toLowerCase()}${AUTH_EMAIL_SUFFIX}`,
    password
  });

  if (error) throw new Error('invalid_credentials');
  return data;
}

export async function signOut() {
  const { error } = await supabase.auth.signOut();
  if (error) throw new Error('sign_out_failed');
}
