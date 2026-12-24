# Autos - Clase 1 Chile

Confirmado por el dueño: motor 1.6 de 8 válvulas, computadora (ECU) original. Auto de referencia: Chevrolet Corsa 1.6 8V, el que usa su hermano. Mod en uso: carpeta `chevrolet_corsa`.

Consecuencia para la IA: poca potencia, así que perder velocidad en curva cuesta caro. Pesan más la salida de curva, el rebufo y conservar inercia.

## Tiempo de referencia real

**56,8 s**: vuelta teórica del hermano del dueño con su auto en San Antonio (dato del dueño, 24-12-2026). Una vuelta teórica suele ser la suma de los mejores sectores, así que es un techo, no el ritmo de carrera.

Metas para la IA, propuestas: mejor piloto en clasificación 57,0 a 57,5 s; ritmo de carrera 57,5 a 59 s según personalidad.

El modelo de la etapa 01 da 61,1 s. Para llegar a 56,8 s con 85 hp necesitaría un agarre de 1,43, alto para un semi-slick: el auto real tiene más potencia, usa más pista que la línea candidata, o ambas. Se ajusta con vueltas en el juego, no subiendo el agarre a ciegas.

En el juego, con `chevrolet_corsa`, la mejor vuelta del jugador es 57,608 s (24-12-2026): el mod queda a 0,8 s del tiempo real, sirve para calibrar.

## Corsa 1.6 8V de calle (fichas públicas)

| Dato | Valor |
|---|---|
| Potencia | 92 cv a 5.600 rpm (1999); una ficha chilena de 2005 indica 100 hp |
| Torque | 138 Nm a 3.200 rpm (ficha 2005) |
| Entre ejes | 2.443 mm |
| Peso | 1.035 kg (sedán 1996), sin preparar para carrera |
| Tracción | delantera |

Fuentes: https://www.fichacompleta.com.br/es/carros/chevrolet/corsa-gl-1-6-1999 , https://es.scribd.com/doc/205017799/Model , https://www.fichacompleta.com.br/es/carros/chevrolet/corsa-sedan-gls-1-6-8v-1996

## Mods de Corsa encontrados (sin descargar ni probar)

| Mod | Datos | Sirve |
|---|---|---|
| Chevrolet Corsa Turismo Pista MKS X SRV, carpeta `tp_chevrolet_corsa_mks_x_srv` | 950 kg, tracción delantera, 5 marchas; 148 o 163 bhp según el sitio | mejor candidato, pero con mucha más potencia que un 8V de serie |
| Chevrolet Corsa 1.6 | 930 kg, 195 bhp | no: demasiada potencia |

## Supuesto de trabajo
950 kg y unos 85 hp a la rueda, dentro de lo esperable para 92 a 100 hp de motor.

## Pendiente
- Potencia y peso del mod `chevrolet_corsa`; peso con piloto y neumático reales
- Otros modelos de la parrilla
