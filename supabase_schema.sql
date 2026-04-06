-- ============================================================
-- CLÍNICA OCUPACIONAL I-3 — Equipos e Insumos
-- Supabase Schema
-- ============================================================

-- Tabla de ambientes / secciones
CREATE TABLE IF NOT EXISTS ambientes (
  id TEXT PRIMARY KEY,
  label TEXT NOT NULL,
  color TEXT NOT NULL,
  orden INTEGER NOT NULL DEFAULT 0
);

-- Tabla de equipos e insumos
CREATE TABLE IF NOT EXISTS equipos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ambiente_id TEXT NOT NULL REFERENCES ambientes(id) ON DELETE CASCADE,
  nombre TEXT NOT NULL,
  nota TEXT,
  cantidad INTEGER NOT NULL DEFAULT 1,
  incluido BOOLEAN NOT NULL DEFAULT true,
  adquirido BOOLEAN NOT NULL DEFAULT false,
  prioridad TEXT CHECK (prioridad IN ('alta','media','baja')) DEFAULT 'media',
  costo_estimado_soles NUMERIC(10,2),
  proveedor TEXT,
  observaciones TEXT,
  creado_en TIMESTAMPTZ DEFAULT NOW(),
  actualizado_en TIMESTAMPTZ DEFAULT NOW()
);

-- Trigger para actualizar actualizado_en
CREATE OR REPLACE FUNCTION update_actualizado_en()
RETURNS TRIGGER AS $$
BEGIN
  NEW.actualizado_en = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_equipos_updated
  BEFORE UPDATE ON equipos
  FOR EACH ROW EXECUTE FUNCTION update_actualizado_en();

-- RLS (Row Level Security) - habilitar para producción
ALTER TABLE ambientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE equipos ENABLE ROW LEVEL SECURITY;

-- Política pública de lectura (ajustar según necesidad)
CREATE POLICY "Lectura pública ambientes" ON ambientes FOR SELECT USING (true);
CREATE POLICY "Lectura pública equipos" ON equipos FOR SELECT USING (true);
CREATE POLICY "Escritura pública equipos" ON equipos FOR ALL USING (true);
CREATE POLICY "Escritura pública ambientes" ON ambientes FOR ALL USING (true);

-- ============================================================
-- DATOS INICIALES
-- ============================================================

INSERT INTO ambientes (id, label, color, orden) VALUES
  ('triaje',       'Triaje',                          '#1D9E75', 1),
  ('laboratorio',  'Laboratorio clínico',              '#378ADD', 2),
  ('espirometria', 'Espirometría',                     '#BA7517', 3),
  ('audiometria',  'Audiometría',                      '#7F77DD', 4),
  ('ekg',          'Consultorio EKG',                  '#D4537E', 5),
  ('esfuerzo',     'Prueba de esfuerzo',               '#D85A30', 6),
  ('rayosx',       'Sala de rayos X',                  '#888780', 7),
  ('medicina',     'Consultorio medicina ocupacional', '#639922', 8),
  ('psicologia',   'Consultorio de psicología',        '#3B6D11', 9),
  ('otros',        'Áreas comunes y otros',            '#5F5E5A', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO equipos (ambiente_id, nombre, nota, cantidad, prioridad) VALUES
-- TRIAJE
('triaje','Balanza de pie con tallímetro','Capacidad ≥ 150 kg, precisión 100g',1,'alta'),
('triaje','Tensiómetro aneroide o digital','Con manguitos adulto/obeso',2,'alta'),
('triaje','Estetoscopio clínico','Doble campana',2,'alta'),
('triaje','Oxímetro de pulso','Lectura SpO2 y FC',2,'alta'),
('triaje','Termómetro digital','Axilar/infrarrojo',2,'media'),
('triaje','Glucómetro con tiras reactivas','Incluir lancetas y alcohol',1,'media'),
('triaje','Escritorio y silla ergonómica','Para personal de triaje',1,'media'),
('triaje','Camilla de examen','Con escalón, papel camilla',1,'alta'),
('triaje','Computadora / tablet con HIS','Sistema de información hospitalaria',1,'alta'),
-- LABORATORIO
('laboratorio','Analizador hematológico (hemograma)','5-part diff, ≥ 40 parámetros',1,'alta'),
('laboratorio','Analizador bioquímico semiautomático','Glucosa, urea, creatinina, TGO, TGP, etc.',1,'alta'),
('laboratorio','Centrífuga de tubos','Para suero/plasma, ≥ 6 posiciones',1,'alta'),
('laboratorio','Microscopio binocular','Óptica acromática, 40x–100x',1,'alta'),
('laboratorio','Baño maría digital','Para reactivos y muestras',1,'media'),
('laboratorio','Refrigeradora de laboratorio 2–8°C','Para reactivos y muestras',1,'alta'),
('laboratorio','Contador diferencial manual','5 teclas mínimo',1,'baja'),
('laboratorio','Espectrofotómetro','Para bioquímica manual',1,'media'),
('laboratorio','Camilla/silla de venopunción','Con apoyabrazos articulado',2,'alta'),
('laboratorio','Torniquetes, agujas Vacutainer, tubos','Stock mensual inicial',1,'alta'),
('laboratorio','Reactivos básicos (hemograma, bioquímica)','Stock para 3 meses',1,'alta'),
('laboratorio','Descartadores de punzocortantes','Norma NTS 096',10,'alta'),
('laboratorio','Cabina de bioseguridad clase II','Si manejo de muestras infecciosas',1,'media'),
('laboratorio','Impresora de tickets/resultados','Formato A5 o térmica',1,'media'),
-- ESPIROMETRÍA
('espirometria','Espirómetro diagnóstico con software ATS/ERS','Pantalla, impresión, calibración integrada',1,'alta'),
('espirometria','Jeringa de calibración 3 L','Obligatoria ATS',1,'alta'),
('espirometria','Boquillas desechables (pack x 100)','Filtros antibacterianos',5,'alta'),
('espirometria','Pinzas nasales','Reutilizables o desechables',10,'alta'),
('espirometria','Impresora para espirometrías','O conexión a impresora central',1,'media'),
('espirometria','Silla sin ruedas sin brazos','Para posición estándar del paciente',1,'media'),
('espirometria','Tablas de referencia NHANES III / GLI 2012','Impresas o en software',1,'baja'),
-- AUDIOMETRÍA
('audiometria','Audiómetro diagnóstico clínico (IA o IIA)','Tonos puros aire y hueso, logoaudiometría',1,'alta'),
('audiometria','Cabina audiométrica insonorizada','Ruido ambiente < 35 dB NPS conforme ISO 8253',1,'alta'),
('audiometria','Auriculares TDH-39 y vibrador óseo B-71','Calibrados, con calibración anual',1,'alta'),
('audiometria','Otoscopio diagnóstico','Con set de espéculos',1,'alta'),
('audiometria','Impedanciómetro / timpanómetro','Para descartar patología de oído medio',1,'media'),
('audiometria','Software de audiometría con base de datos','Exportación PDF, seguimiento longitudinal',1,'alta'),
-- EKG
('ekg','Electrocardiógrafo de 12 derivaciones','Interpretación automática, impresión',1,'alta'),
('ekg','Camilla de examen con sábanas desechables','Regulable en altura',1,'alta'),
('ekg','Electrodos de succión y de extremidades','Reutilizables, con gel conductor',2,'alta'),
('ekg','Gel conductor para EKG','Por frascos 250 ml',10,'alta'),
('ekg','Papel térmico para EKG','Compatible con equipo seleccionado',20,'media'),
('ekg','Alcohol y gasas para limpieza de piel','Stock mensual',1,'media'),
('ekg','Negatoscopio (opcional)','Para visualizar RX si consultorio compartido',1,'baja'),
-- ESFUERZO
('esfuerzo','Treadmill médico (ergómetro de cinta)','Protocolo Bruce, velocidad y pendiente programables',1,'alta'),
('esfuerzo','Electrocardiógrafo de esfuerzo 12 derivaciones','Software con protocolos Bruce, Naughton, etc.',1,'alta'),
('esfuerzo','Tensiómetro automático para esfuerzo','Medición en movimiento',1,'alta'),
('esfuerzo','Oxímetro de esfuerzo','Resistente al movimiento',1,'alta'),
('esfuerzo','Desfibrilador DEA / semiautomático','OBLIGATORIO para seguridad del paciente',1,'alta'),
('esfuerzo','Carro de emergencia básico','Con medicamentos ACLS básicos',1,'alta'),
('esfuerzo','Oxígeno medicinal + flujómetro','Balón portátil como mínimo',1,'alta'),
('esfuerzo','Electrodos desechables para esfuerzo','Pack x 50 unidades',10,'alta'),
('esfuerzo','Bata y toallas desechables','Para el paciente durante la prueba',1,'media'),
-- RAYOS X
('rayosx','Equipo de rayos X fijo o portátil','Con certificación IPEN, ≥ 300 mA',1,'alta'),
('rayosx','Chasis y pantallas reforzadoras o CR','O sistema digital (DR/CR) si digitalizado',1,'alta'),
('rayosx','Reveladora automática o sistema CR/DR','Para procesamiento de placas',1,'alta'),
('rayosx','Negatoscopio LED doble','Para lectura de placas',1,'alta'),
('rayosx','Delantales plomados (0.5 mm Pb)','Para personal y acompañante',3,'alta'),
('rayosx','Protector tiroideo plomado','Para personal y paciente',3,'alta'),
('rayosx','Dosímetros personales TLD','Para cada trabajador expuesto, monitoreo IPEN',4,'alta'),
('rayosx','Blindaje de paredes (cálculo físico previo)','Plomo o barita, según informe radiofísico',1,'alta'),
('rayosx','Señalización de área restringida + semáforo','Normativa IPEN/RM',1,'alta'),
('rayosx','Cassette de posicionamiento','Lumbar, tórax, etc.',1,'media'),
-- MEDICINA
('medicina','Mesa de examen / camilla articulada','Con papel camilla desechable',1,'alta'),
('medicina','Escritorio + silla médico y silla paciente','Espacio para entrevista',1,'alta'),
('medicina','Computadora con HIS y conexión RENIEC','Para historia clínica electrónica',1,'alta'),
('medicina','Estetoscopio','Doble campana o electrónico',1,'alta'),
('medicina','Tensiómetro + estetoscopio (juego)','De mesa o digital',1,'alta'),
('medicina','Oftalmoscopio + otoscopio (set)','Diagnóstico, pilas o recargable',1,'alta'),
('medicina','Martillo de reflejos','Neurológico tipo Taylor',1,'media'),
('medicina','Linterna clínica','Para exploración oral/pupilar',1,'media'),
('medicina','Tabla de Snellen / optotipo','Para agudeza visual',1,'alta'),
('medicina','Test de Ishihara (visión cromática)','Edición actualizada',1,'alta'),
('medicina','Dinamómetro de mano','Para evaluación musculoesquelética',1,'media'),
('medicina','Goniómetro','Para rangos articulares',2,'media'),
('medicina','Cinta métrica flexible','Medición antropométrica',2,'baja'),
('medicina','Glucómetro (si no se cubre en triaje)','Con tiras y lancetas',1,'media'),
('medicina','Negatoscopio para radiografías','LED, simple o doble',1,'media'),
-- PSICOLOGÍA
('psicologia','Escritorio + silla psicólogo y paciente','Ambiente privado, insonorizado',1,'alta'),
('psicologia','Sofá o sillones para entrevista','Ambiente acogedor, no clínico',1,'alta'),
('psicologia','Computadora con software de tests','MMPI-2, SCL-90, BDI, según EMO',1,'alta'),
('psicologia','Baterías psicológicas impresas','Wartegg, Bender, HTP, etc.',1,'alta'),
('psicologia','Test de atención y concentración','D2, PASAT, según perfil de puesto',1,'media'),
('psicologia','Cronómetro digital','Para timed tests',1,'media'),
('psicologia','Impresora para reportes','O conexión a impresora central',1,'media'),
-- OTROS
('otros','Sala de espera con sillas','Mínimo 6 asientos, bien ventilada',1,'alta'),
('otros','Recepción / admisión con computadora','Software de agendamiento',1,'alta'),
('otros','Impresora multifuncional central','Laser, A4, con red',1,'alta'),
('otros','Sistema de gestión HIS/EMR','Módulo EMO, historia clínica, reportes',1,'alta'),
('otros','UPS para equipos críticos','Mínimo 1 hora de autonomía',3,'alta'),
('otros','Extintor PQS 6 kg','Por ambiente, conforme INDECI',5,'alta'),
('otros','Botiquín de primeros auxilios','Normativo DIGESA',2,'alta'),
('otros','Autoclave / esterilizador','Para instrumental reutilizable',1,'alta'),
('otros','Contenedores de residuos biocontaminados','Rojo, amarillo, negro — NTS 096',10,'alta'),
('otros','Dispensadores de alcohol gel','En cada ambiente',10,'alta'),
('otros','Insumos de bioseguridad (EPP)','Guantes, mascarillas, mandilones',1,'alta'),
('otros','Aire acondicionado split','Por consultorio sensible (lab, audiometría)',4,'media'),
('otros','Cámara de vigilancia','Para seguridad del establecimiento',4,'media'),
('otros','Mobiliario de archivo clínico','Archivadores, estantes metálicos',1,'media');
