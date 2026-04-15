-- =========================================================
-- ARQUITECTURA DB COMPLETA: WeightLoss Professional Nutrition
-- =========================================================

-- 1. Habilitar extensiones
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==========================================
-- TABLAS PRINCIPALES
-- ==========================================

-- Tabla: users (Sincronizada con Auth)
CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT,
  email TEXT UNIQUE NOT NULL,
  avatar_url TEXT,
  provider TEXT DEFAULT 'email',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla: cuestionarios (Valida si el usuario ya llenó sus datos)
CREATE TABLE IF NOT EXISTS public.cuestionarios (
  id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  gender TEXT,
  age INTEGER,
  weight NUMERIC,
  height NUMERIC,
  activity_level TEXT,
  target_calories INTEGER,
  preferences JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla: dietas (Configuración y objetivos)
CREATE TABLE IF NOT EXISTS public.dietas (
  id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  diet_type TEXT DEFAULT 'standard',
  restrictions JSONB DEFAULT '[]',
  goals JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla: registros_diarios (Control de Macronutrientes por día)
CREATE TABLE IF NOT EXISTS public.registros_diarios (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  total_calories NUMERIC DEFAULT 0,
  protein NUMERIC DEFAULT 0,
  carbs NUMERIC DEFAULT 0,
  fat NUMERIC DEFAULT 0,
  water_glasses INTEGER DEFAULT 0,
  is_day_completed BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, date)
);

-- Tabla: comidas (Detalle de alimentos por comida)
CREATE TABLE IF NOT EXISTS public.comidas (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  registro_id UUID REFERENCES public.registros_diarios(id) ON DELETE CASCADE,
  meal_type TEXT NOT NULL, -- Desayuno, Almuerzo, Cena
  food_items JSONB DEFAULT '[]',
  is_completed BOOLEAN DEFAULT false,
  recorded_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(registro_id, meal_type)
);

-- Tabla: rachas (Control de actividad consecutiva)
CREATE TABLE IF NOT EXISTS public.rachas (
  id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  current_streak INTEGER DEFAULT 1,
  highest_streak INTEGER DEFAULT 1,
  last_activity_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla: productos (Catálogo Premium)
CREATE TABLE IF NOT EXISTS public.productos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  price NUMERIC DEFAULT 0.0,
  image_url TEXT,
  category TEXT,
  is_premium BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla: settings (Preferencias de App)
CREATE TABLE IF NOT EXISTS public.settings (
  id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  theme_mode TEXT DEFAULT 'system',
  language TEXT DEFAULT 'es',
  notifications_enabled BOOLEAN DEFAULT true,
  is_premium BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==========================================
-- SEGURIDAD RLS (Políticas a medida)
-- ==========================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cuestionarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dietas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registros_diarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.comidas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rachas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

-- Políticas para que el usuario solo vea SU información
DROP POLICY IF EXISTS "Manage own user" ON public.users;
CREATE POLICY "Manage own user" ON public.users FOR ALL USING (auth.uid() = id);

DROP POLICY IF EXISTS "Manage own cuestionario" ON public.cuestionarios;
CREATE POLICY "Manage own cuestionario" ON public.cuestionarios FOR ALL USING (auth.uid() = id);

DROP POLICY IF EXISTS "Manage own dietas" ON public.dietas;
CREATE POLICY "Manage own dietas" ON public.dietas FOR ALL USING (auth.uid() = id);

DROP POLICY IF EXISTS "Manage own registros" ON public.registros_diarios;
CREATE POLICY "Manage own registros" ON public.registros_diarios FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Manage own comidas" ON public.comidas;
CREATE POLICY "Manage own comidas" ON public.comidas FOR ALL USING (
  EXISTS (SELECT 1 FROM public.registros_diarios rd WHERE rd.id = registro_id AND rd.user_id = auth.uid())
);

DROP POLICY IF EXISTS "Manage own rachas" ON public.rachas;
CREATE POLICY "Manage own rachas" ON public.rachas FOR ALL USING (auth.uid() = id);

DROP POLICY IF EXISTS "Manage own settings" ON public.settings;
CREATE POLICY "Manage own settings" ON public.settings FOR ALL USING (auth.uid() = id);

DROP POLICY IF EXISTS "Public products access" ON public.productos;
CREATE POLICY "Public products access" ON public.productos FOR SELECT USING (true);

-- ==========================================
-- TRIGGERS AUTOMÁTICOS (El motor de la app)
-- ==========================================

-- 1. Actualizar 'updated_at' automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$ BEGIN NEW.updated_at = NOW(); RETURN NEW; END; $$ language 'plpgsql';

DROP TRIGGER IF EXISTS tr_update_users ON public.users;
CREATE TRIGGER tr_update_users BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

DROP TRIGGER IF EXISTS tr_update_cuestionarios ON public.cuestionarios;
CREATE TRIGGER tr_update_cuestionarios BEFORE UPDATE ON public.cuestionarios FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

DROP TRIGGER IF EXISTS tr_update_dietas ON public.dietas;
CREATE TRIGGER tr_update_dietas BEFORE UPDATE ON public.dietas FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

DROP TRIGGER IF EXISTS tr_update_registros ON public.registros_diarios;
CREATE TRIGGER tr_update_registros BEFORE UPDATE ON public.registros_diarios FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

DROP TRIGGER IF EXISTS tr_update_rachas ON public.rachas;
CREATE TRIGGER tr_update_rachas BEFORE UPDATE ON public.rachas FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

DROP TRIGGER IF EXISTS tr_update_settings ON public.settings;
CREATE TRIGGER tr_update_settings BEFORE UPDATE ON public.settings FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

-- 2. FUNCIÓN CLAVE: Crear perfil al registrarse (Trigger Sync Auth)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.users (id, email, name, avatar_url, provider)
  VALUES (
    new.id, 
    new.email, 
    COALESCE(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', 'Usuario'),
    new.raw_user_meta_data->>'avatar_url',
    COALESCE(new.raw_user_meta_data->>'provider', 'email')
  ) ON CONFLICT (id) DO NOTHING;
  
  -- Inicializar tablas secundarias para evitar errores de null
  INSERT INTO public.settings (id) VALUES (new.id) ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.cuestionarios (id) VALUES (new.id) ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.dietas (id) VALUES (new.id) ON CONFLICT (id) DO NOTHING;
  INSERT INTO public.rachas (id, last_activity_date) VALUES (new.id, current_date) ON CONFLICT (id) DO NOTHING;
  
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger que se dispara cuando alguien se loguea por primera vez
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- ==========================================
-- DATA INICIAL (Productos Premium)
-- ==========================================
INSERT INTO public.productos (name, description, price, category, is_premium)
VALUES 
('Pastalfredo', 'Pasta libre de culpas, baja en carbohidratos', 9.99, 'Alimentos', false),
('Whey Protein Pro', 'Proteína de máxima pureza para desarrollo muscular', 29.99, 'Suplementos', true),
('Energy Mix', 'Snack energético para media mañana', 5.50, 'Snacks', false),
('Premium Nutrition Plan', 'Acceso a nutriólogos 24/7', 49.99, 'Servicios', true)
ON CONFLICT DO NOTHING;
