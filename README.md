# Clínica Ocupacional · Gestión de Equipos I-3
**Wari San Román · Juliaca, Puno**

Mini-aplicación web para gestionar el inventario de equipos e insumos necesarios para implementar un centro de salud nivel I-3 con enfoque en salud ocupacional.

---

## Funcionalidades

- Listado completo de equipos por ambiente (triaje, laboratorio, espirometría, audiometría, EKG, prueba de esfuerzo, rayos X, medicina, psicología, áreas comunes)
- Marcar equipos como **incluidos/excluidos** en el proyecto
- Marcar equipos como **adquiridos**
- **Barra de progreso** por ambiente y global
- Agregar, editar y eliminar equipos con campos: nombre, nota, cantidad, prioridad, costo estimado (S/), proveedor, observaciones
- Filtros por ambiente, estado de adquisición, prioridad
- Buscador en tiempo real
- Exportar a **CSV** (con BOM para Excel en español)
- Datos persistidos en **Supabase** (acceso desde cualquier dispositivo)

---

## Instalación

### 1. Crear proyecto en Supabase

1. Ve a [supabase.com](https://supabase.com) y crea un proyecto gratuito.
2. En el dashboard, abre **SQL Editor**.
3. Copia y pega el contenido de `supabase_schema.sql` y ejecútalo.
4. Copia tu **Project URL** y **anon public key** desde *Settings → API*.

### 2. Publicar en GitHub Pages

```bash
# Clona o crea un repositorio
git init
git add index.html supabase_schema.sql README.md
git commit -m "init: clinica equipos I-3"
git remote add origin https://github.com/TU_USUARIO/clinica-equipos.git
git push -u origin main
```

Luego en GitHub:
- Settings → Pages → Source: **Deploy from branch → main → / (root)**
- La app estará en: `https://TU_USUARIO.github.io/clinica-equipos/`

### 3. Configurar la app

Al abrir la app por primera vez, ingresa:
- **Supabase URL**: `https://XXXXXXXX.supabase.co`
- **Supabase Anon Key**: `eyJhbGci...`

Las credenciales se guardan en `localStorage` del navegador. No se suben a ningún servidor externo.

---

## Estructura de la base de datos

```
ambientes
  id (TEXT PK) | label | color | orden

equipos
  id (UUID PK)
  ambiente_id → ambientes.id
  nombre, nota, cantidad
  incluido (BOOLEAN)   ← checkbox en triaje
  adquirido (BOOLEAN)  ← control de compras
  prioridad (alta/media/baja)
  costo_estimado_soles (NUMERIC)
  proveedor (TEXT)
  observaciones (TEXT)
  creado_en, actualizado_en
```

---

## Ambientes incluidos

| Ambiente | Ítems base |
|----------|-----------|
| Triaje | 9 |
| Laboratorio clínico | 14 |
| Espirometría | 7 |
| Audiometría | 6 |
| Consultorio EKG | 7 |
| Prueba de esfuerzo | 9 |
| Sala de rayos X | 10 |
| Consultorio medicina ocupacional | 15 |
| Consultorio de psicología | 7 |
| Áreas comunes y otros | 14 |

**Total: 98 ítems de referencia**

---

## Notas normativas

- Rayos X: requiere informe de **físico radiológico IPEN** y blindaje calculado.
- Audiometría: cabina debe cumplir **ISO 8253-1** (< 35 dB NPS).
- Prueba de esfuerzo: DEA obligatorio.
- Residuos: gestión bajo **NTS 096-MINSA/DGSP**.
- Habilitación: registro ante **DIRIS/DIRESA** y verificación **SUSALUD**.

---

*Desarrollado para Wari San Román · Médico Ocupacional Alan Herencia Rojas*
