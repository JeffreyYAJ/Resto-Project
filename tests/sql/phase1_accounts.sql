BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap;

SELECT plan(12);

SELECT has_table('public', 'profiles', 'profiles existe');
SELECT has_table('public', 'customers', 'customers existe');
SELECT has_table('public', 'restaurant_admins', 'restaurant_admins existe');
SELECT has_table('public', 'drivers', 'drivers existe');
SELECT has_table('public', 'audit_log', 'audit_log existe');

SELECT has_function('public', 'current_profile_role', 'fonction de rôle courante existe');
SELECT has_function('public', 'is_admin', 'fonction de contrôle administrateur existe');
SELECT has_function('public', 'generate_customer_identifier', 'générateur d’identifiant existe');

SELECT row_security_active('public', 'profiles', 'RLS actif sur profiles');
SELECT row_security_active('public', 'customers', 'RLS actif sur customers');
SELECT row_security_active('public', 'orders', 'RLS actif sur orders');
SELECT row_security_active('public', 'ledger_entries', 'RLS actif sur ledger_entries');

SELECT * FROM finish();
ROLLBACK;
