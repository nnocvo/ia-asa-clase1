-- SPDX-License-Identifier: GPL-3.0-only
-- Personalidades (0 a 1). Se asignan por orden de auto; no son personas reales.
-- agresividad: acepta riesgo | paciencia: espera la zona buena | defensa: cierra la puerta
-- consistencia: comete menos errores | ritmo: velocidad pura
return {
  { nombre = 'Cazador',      agresividad = .85, paciencia = .35, defensa = .55, consistencia = .70, ritmo = .96 },
  { nombre = 'Estratega',    agresividad = .55, paciencia = .90, defensa = .65, consistencia = .92, ritmo = .98 },
  { nombre = 'Muralla',      agresividad = .45, paciencia = .70, defensa = .95, consistencia = .85, ritmo = .94 },
  { nombre = 'Rápido',       agresividad = .65, paciencia = .55, defensa = .50, consistencia = .78, ritmo = 1.0 },
  { nombre = 'Impulsivo',    agresividad = .95, paciencia = .20, defensa = .75, consistencia = .55, ritmo = .97 },
  { nombre = 'Metrónomo',    agresividad = .40, paciencia = .80, defensa = .55, consistencia = .98, ritmo = .95 },
}
