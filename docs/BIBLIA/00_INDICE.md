# BIBLIA DE DISEÑO — MISTBORN

Documento rector del juego. Si una decisión contradice esta biblia, gana la biblia
(salvo que el director la cambie aquí primero, o que la contradiga la investigación de
`docs/INVESTIGACION/`, fila INV). Se escribe desde cero: **no hereda
nada de la implementación actual**. Lo único innegociable es Mistborn (la Era 1 de
Brandon Sanderson: Luthadel, la bruma, la Alomancia).

## Nomenclatura

| Código | Qué es | Dónde |
|---|---|---|
| **P01–P12** | Pilares: reglas de diseño que todo sistema debe cumplir | `02_PILARES.md` |
| **R01–R44** | Referencias: juegos que hacen bien (o mal) algo que queremos | `03_REFERENCIAS.md` |
| **S-AC / S-HI** | Especificación de Acero y Hierro | `04_ACERO_HIERRO.md` |
| **S-CAM** | Especificación de cámara | `05_CAMARA.md` |
| **S-PE / S-ES** | Peltre y Estaño | `06_PELTRE_ESTANO.md` |
| **S-ZI / S-LA** | Zinc y Latón | `07_ZINC_LATON.md` |
| **S-UI** | Lectura, HUD, tutorial | `08_LECTURA_HUD_TUTORIAL.md` |
| **S-JU** | Encargos: por qué seguir jugando tras el robo | `11_ENCARGOS.md` |
| **S-CO** | Combate: avisos de color, abrir y rematar, monedas y objetos | `12_COMBATE.md` |
| **S-RO** | El robo: focos, Lanzamonedas que derriban, Cámara de Roble, entradas | `13_ROBO.md` |
| **S-LU** | Luthadel: plano, barrios, Kredik Shaw, río, mapa, minimapa y partida guardada | `14_LUTHADEL.md` |
| **V-xx** | Problemas detectados en vídeo de juego | `01_ANALISIS_VIDEO_2026-12-07.md` |
| **Q-xx** | Checklist de validación de cada build | `09_CHECKLIST.md` |
| **S-SI** | Sigilo: luz, sombra y cómo te ven | `15_SIGILO.md` |
| **S-ART** | Arte conceptual de referencia (Souls & Forge) y propuestas: modelo único, aterrizaje con moneda | `10_ARTE_CONCEPTUAL.md` |
| **INV** | Investigación por metal y controles. Manda sobre esta biblia donde difiera, hasta que se integre aquí | `docs/INVESTIGACION/` |

## Cómo se usa

1. Antes de diseñar o programar una mecánica, localiza los pilares que toca y las
   referencias que la inspiran. Cita sus códigos en el documento del pase.
2. Toda referencia se usa como **fuente de una regla concreta**, nunca como algo a
   copiar: el resultado debe ser inconfundiblemente Mistborn (P12).
3. Cada build se valida con `09_CHECKLIST.md`, grabando vídeo. Si falla un Q-xx de
   prioridad A, no se avanza a contenido nuevo.

## Nota sobre las fuentes

Las referencias se han documentado con análisis, entrevistas, GDC y reseñas (enlaces
en `03_REFERENCIAS.md`). No se han visionado vídeos de gameplay de esos juegos en esta
sesión: donde una regla venga solo de reseñas o guías se indica. Antes de implementar
cada sistema conviene que el director vea 2–3 minutos del gameplay citado.

El paquete externo de investigación `Mistborn_P04_Entrega_v1.26` (P-06 percepción,
P-07 Peltre, P-09 rueda) no está en el repositorio; esta biblia no lo sustituye, lo
amplía. Si se recupera, sus P-xx se integran como anexos.
