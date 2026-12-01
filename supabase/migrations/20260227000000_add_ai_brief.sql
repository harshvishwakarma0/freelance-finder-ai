-- Add ai_brief column to searches table (app uses ai_brief, schema had brief)
ALTER TABLE searches ADD COLUMN IF NOT EXISTS ai_brief jsonb;
