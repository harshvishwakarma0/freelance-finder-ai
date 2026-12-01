-- Initial schema migration

-- profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  user_id uuid UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name text,
  avatar_url text,
  company text,
  timezone text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- freelancers table
CREATE TABLE IF NOT EXISTS freelancers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  platform text NOT NULL,
  profile_url text UNIQUE NOT NULL,
  name text NOT NULL,
  title text,
  description text,
  hourly_rate numeric,
  rating numeric,
  reviews_count integer DEFAULT 0,
  skills text[] DEFAULT '{}',
  location text,
  avatar_url text,
  availability text DEFAULT 'available',
  raw_markdown text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- searches table
CREATE TABLE IF NOT EXISTS searches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  query text NOT NULL,
  status text DEFAULT 'pending',
  brief jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- search_results table
CREATE TABLE IF NOT EXISTS search_results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  search_id uuid NOT NULL REFERENCES searches(id) ON DELETE CASCADE,
  freelancer_id uuid NOT NULL REFERENCES freelancers(id) ON DELETE CASCADE,
  match_score integer DEFAULT 70,
  portfolio_score integer DEFAULT 60,
  sentiment_score integer DEFAULT 70,
  ai_analysis jsonb DEFAULT '{}',
  is_bookmarked boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- outreach_messages table
CREATE TABLE IF NOT EXISTS outreach_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  search_id uuid REFERENCES searches(id) ON DELETE SET NULL,
  freelancer_id uuid REFERENCES freelancers(id) ON DELETE SET NULL,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  subject text,
  body text,
  platform text,
  tone text,
  status text DEFAULT 'draft',
  created_at timestamptz DEFAULT now()
);

-- contracts table
CREATE TABLE IF NOT EXISTS contracts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  freelancer_id uuid REFERENCES freelancers(id) ON DELETE SET NULL,
  search_id uuid REFERENCES searches(id) ON DELETE SET NULL,
  title text NOT NULL,
  content text,
  milestones jsonb DEFAULT '[]',
  total_amount numeric,
  status text DEFAULT 'draft',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- smart_alerts table
CREATE TABLE IF NOT EXISTS smart_alerts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  type text NOT NULL,
  title text,
  message text,
  data jsonb DEFAULT '{}',
  is_read boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- indexes
CREATE INDEX IF NOT EXISTS searches_user_id_idx ON searches(user_id);
CREATE INDEX IF NOT EXISTS search_results_search_id_idx ON search_results(search_id);
CREATE INDEX IF NOT EXISTS search_results_freelancer_id_idx ON search_results(freelancer_id);
CREATE INDEX IF NOT EXISTS outreach_messages_search_id_idx ON outreach_messages(search_id);
CREATE INDEX IF NOT EXISTS contracts_user_id_idx ON contracts(user_id);
CREATE INDEX IF NOT EXISTS smart_alerts_user_id_idx ON smart_alerts(user_id);
