// lib/app_constants.dart
const String kSupabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://YOUR_PROJECT_ID.supabase.co',
);

const String kSupabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'YOUR_SUPABASE_ANON_KEY',
);

const String kProjectId = String.fromEnvironment(
  'SUPABASE_PROJECT_ID',
  defaultValue: 'YOUR_PROJECT_ID',
);
