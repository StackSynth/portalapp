
const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

require('dotenv').config();
delete process.env.SUPABASE_SERVICE_ROLE_KEY;

const { createClient } = require('@supabase/supabase-js');

const supabaseUrl = process.env.SUPABASE_URL;

if (!supabaseUrl) {
  throw new Error('Set SUPABASE_URL in the environment or local .env file.');
}

if (!serviceRoleKey) {
  throw new Error(
    'Set SUPABASE_SERVICE_ROLE_KEY in the process environment; do not store it in .env.'
  );
}

const supabase = createClient(supabaseUrl, serviceRoleKey);

async function makeSuperAdmin() {
  const userId = 'f939be81-805e-4c83-90ae-8c467739d217';

  const { data, error } =
    await supabase.auth.admin.getUserById(userId);

  if (error) throw error;

  const existingMetadata = data.user.app_metadata || {};

  const { data: updated, error: updateError } =
    await supabase.auth.admin.updateUserById(userId, {
      app_metadata: {
        ...existingMetadata,
        role: 'super_admin'
      }
    });

  if (updateError) throw updateError;

  console.log('Super Admin role assigned!');
  console.log('Email:', updated.user.email);
  console.log('Role:', updated.user.app_metadata.role);
}

makeSuperAdmin().catch(console.error);
