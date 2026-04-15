-- =========================================================
-- EXTENSIÓN DE ARQUITECTURA DB: WeightLoss Professional Nutrition
-- =========================================================

-- 1. Tabla: user_sessions (Control de sesiones y múltiples cuentas)
CREATE TABLE IF NOT EXISTS public.user_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    device_id TEXT NOT NULL,
    token_hash TEXT,
    last_active TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Tabla: food_logs (Registro detallado por comida con macros)
CREATE TABLE IF NOT EXISTS public.food_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    meal_type TEXT NOT NULL, -- desayuno, comida, cena, snack
    food_name TEXT NOT NULL,
    calories NUMERIC DEFAULT 0,
    protein NUMERIC DEFAULT 0,
    carbs NUMERIC DEFAULT 0,
    fat NUMERIC DEFAULT 0,
    quantity NUMERIC DEFAULT 1,
    unit TEXT DEFAULT 'portion',
    recorded_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Tabla: recipes (Recetas generadas por IA y manuales)
CREATE TABLE IF NOT EXISTS public.recipes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    instructions TEXT[],
    ingredients JSONB DEFAULT '[]', -- Lista de ingredientes con cantidades
    total_calories NUMERIC DEFAULT 0,
    total_protein NUMERIC DEFAULT 0,
    total_carbs NUMERIC DEFAULT 0,
    total_fat NUMERIC DEFAULT 0,
    meal_type TEXT, -- Tipo sugerido (desayuno, etc)
    is_ai_generated BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Tabla: recipe_variations (Alternativas de comidas)
CREATE TABLE IF NOT EXISTS public.recipe_variations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recipe_id UUID REFERENCES public.recipes(id) ON DELETE CASCADE,
    variation_name TEXT NOT NULL,
    modifications TEXT, -- Descripción de cambios (ej. "Sin gluten", "Más proteína")
    calories_delta NUMERIC DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Tabla: meal_plans (Planificación diaria/semanal)
CREATE TABLE IF NOT EXISTS public.meal_plans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    name TEXT,
    plan_data JSONB, -- Almacena el plan semanal generado por IA
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Tabla: meal_plan_items (Relación entre plan y comidas/recetas)
CREATE TABLE IF NOT EXISTS public.meal_plan_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    meal_plan_id UUID REFERENCES public.meal_plans(id) ON DELETE CASCADE,
    recipe_id UUID REFERENCES public.recipes(id) ON DELETE SET NULL,
    day_of_week INTEGER CHECK (day_of_week BETWEEN 0 AND 6), -- 0=Domingo, 6=Sábado
    meal_type TEXT NOT NULL,
    scheduled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Tabla: daily_tracking (Resumen por día consolidado)
-- Nota: Esta tabla complementa registros_diarios con mayor detalle si es necesario
CREATE TABLE IF NOT EXISTS public.daily_tracking (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    calories_limit NUMERIC,
    calories_consumed NUMERIC DEFAULT 0,
    protein_consumed NUMERIC DEFAULT 0,
    carbs_consumed NUMERIC DEFAULT 0,
    fat_consumed NUMERIC DEFAULT 0,
    water_ml INTEGER DEFAULT 0,
    exercise_minutes INTEGER DEFAULT 0,
    weight_entry NUMERIC,
    mood TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, date)
);

-- ==========================================
-- RELACIONES Y RESTRICCIONES ADICIONALES
-- ==========================================

-- Índices para optimización de consultas
CREATE INDEX IF NOT EXISTS idx_food_logs_user_date ON public.food_logs(user_id, recorded_at);
CREATE INDEX IF NOT EXISTS idx_daily_tracking_user_date ON public.daily_tracking(user_id, date);
CREATE INDEX IF NOT EXISTS idx_meal_plans_user_active ON public.meal_plans(user_id) WHERE is_active = true;

-- ==========================================
-- SEGURIDAD RLS
-- ==========================================

ALTER TABLE public.user_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.food_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recipe_variations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plan_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_tracking ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS public.app_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    level TEXT NOT NULL,
    message TEXT,
    data JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS para logs
ALTER TABLE public.app_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can only read own logs" ON public.app_logs FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert logs" ON public.app_logs FOR INSERT WITH CHECK (true);
CREATE POLICY "Manage own food logs" ON public.food_logs FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Manage own recipes" ON public.recipes FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Manage own recipe variations" ON public.recipe_variations FOR ALL USING (
    EXISTS (SELECT 1 FROM public.recipes r WHERE r.id = recipe_id AND r.user_id = auth.uid())
);
CREATE POLICY "Manage own meal plans" ON public.meal_plans FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Manage own meal plan items" ON public.meal_plan_items FOR ALL USING (
    EXISTS (SELECT 1 FROM public.meal_plans mp WHERE mp.id = meal_plan_id AND mp.user_id = auth.uid())
);
CREATE POLICY "Manage own tracking" ON public.daily_tracking FOR ALL USING (auth.uid() = user_id);

-- ==========================================
-- TRIGGERS PARA SINCRONIZACIÓN AUTOMÁTICA
-- ==========================================

-- 1. Actualizar updated_at
CREATE TRIGGER tr_update_user_sessions BEFORE UPDATE ON public.user_sessions FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER tr_update_food_logs BEFORE UPDATE ON public.food_logs FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER tr_update_recipes BEFORE UPDATE ON public.recipes FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER tr_update_recipe_variations BEFORE UPDATE ON public.recipe_variations FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER tr_update_meal_plans BEFORE UPDATE ON public.meal_plans FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER tr_update_meal_plan_items BEFORE UPDATE ON public.meal_plan_items FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER tr_update_daily_tracking BEFORE UPDATE ON public.daily_tracking FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

-- 2. Función para sincronizar food_logs -> daily_tracking
CREATE OR REPLACE FUNCTION sync_food_log_to_tracking()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.daily_tracking (user_id, date, calories_consumed, protein_consumed, carbs_consumed, fat_consumed)
    VALUES (
        NEW.user_id, 
        NEW.recorded_at::DATE, 
        NEW.calories, 
        NEW.protein, 
        NEW.carbs, 
        NEW.fat
    )
    ON CONFLICT (user_id, date) DO UPDATE SET
        calories_consumed = public.daily_tracking.calories_consumed + EXCLUDED.calories_consumed,
        protein_consumed = public.daily_tracking.protein_consumed + EXCLUDED.protein_consumed,
        carbs_consumed = public.daily_tracking.carbs_consumed + EXCLUDED.carbs_consumed,
        fat_consumed = public.daily_tracking.fat_consumed + EXCLUDED.fat_consumed,
        updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_sync_food_logs AFTER INSERT ON public.food_logs
FOR EACH ROW EXECUTE PROCEDURE sync_food_log_to_tracking();

-- 3. Validación de fechas (evitar saltos incoherentes)
CREATE OR REPLACE FUNCTION validate_date_continuity()
RETURNS TRIGGER AS $$
DECLARE
    last_date DATE;
BEGIN
    SELECT MAX(date) INTO last_date FROM public.daily_tracking WHERE user_id = NEW.user_id;
    
    IF last_date IS NOT NULL AND NEW.date > (last_date + INTERVAL '3 months') THEN
        RAISE EXCEPTION 'Salto de fecha incoherente detectado (% -> %). Por favor regularice sus registros.', last_date, NEW.date;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_validate_date BEFORE INSERT ON public.daily_tracking
FOR EACH ROW EXECUTE PROCEDURE validate_date_continuity();
