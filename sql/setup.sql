-- Reference setup for the Supabase (PostgreSQL) database used by the SQL Agent.
-- Run in the Supabase SQL editor. Replace <CHANGE_ME> with your own password.

CREATE TABLE IF NOT EXISTS public.security_logs (
  "timestamp"  timestamptz NOT NULL,
  system_name  text,
  component    text,   -- CASB | PAM | Vulnerability_Scanner | IAM
  log_level    text,   -- INFO | WARN | ERROR | CRITICAL
  corr_id      text PRIMARY KEY,
  user_id      text,   -- role: SUPERUSER | ADMIN | STANDARDUSER
  message      text
);

-- Load data/security_logs.csv via Supabase: Table Editor -> Import data from CSV.

-- Read-only role used by n8n (the agent can never modify data).
CREATE ROLE n8n_readonly LOGIN PASSWORD '<CHANGE_ME>';
GRANT USAGE ON SCHEMA public TO n8n_readonly;
GRANT SELECT ON public.security_logs TO n8n_readonly;

-- Row Level Security: enabled, with an explicit read policy for the role.
ALTER TABLE public.security_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "n8n read" ON public.security_logs
  FOR SELECT TO n8n_readonly USING (true);

-- Optional safety check (permission denied expected):
--   GRANT n8n_readonly TO postgres;
--   SET ROLE n8n_readonly;
--   DELETE FROM public.security_logs;   -- ERROR 42501: permission denied
--   RESET ROLE;
