CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS recipe (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL DEFAULT '',
  description TEXT DEFAULT NULL,
  image_url TEXT DEFAULT NULL,
  prep_time_minutes INTEGER DEFAULT NULL,
  cook_time_minutes INTEGER DEFAULT NULL,
  servings INTEGER DEFAULT NULL,
  difficulty TEXT DEFAULT NULL,
  cuisine TEXT DEFAULT NULL,
  tags JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipe_updated_at BEFORE UPDATE ON recipe FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS recipe_ingredient (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  recipe_id UUID NOT NULL REFERENCES recipe(id) ON DELETE CASCADE,
  position INTEGER NOT NULL DEFAULT 0,
  ingredient TEXT NOT NULL DEFAULT '',
  quantity NUMERIC DEFAULT NULL,
  unit TEXT DEFAULT NULL,
  note TEXT DEFAULT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_ingredient_recipe_id ON recipe_ingredient (recipe_id);

CREATE TRIGGER trg_recipe_ingredient_updated_at BEFORE UPDATE ON recipe_ingredient FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS recipe_step (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  recipe_id UUID NOT NULL REFERENCES recipe(id) ON DELETE CASCADE,
  position INTEGER NOT NULL DEFAULT 0,
  instruction TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_step_recipe_id ON recipe_step (recipe_id);

CREATE TRIGGER trg_recipe_step_updated_at BEFORE UPDATE ON recipe_step FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS recipe_favorite (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  session_id TEXT NOT NULL DEFAULT '',
  recipe_id UUID NOT NULL REFERENCES recipe(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recipe_favorite_recipe_id ON recipe_favorite (recipe_id);

CREATE TRIGGER trg_recipe_favorite_updated_at BEFORE UPDATE ON recipe_favorite FOR EACH ROW EXECUTE FUNCTION update_updated_at();