# Matriz de comparación

Modelo registrado: `sentimiento-grupo-1`. Referencia (versión actual): versión 1.
Conjunto de evaluación: `data/eval/eval.csv` (7 ejemplos). Cómputo: `cpu-taller` (Standard_DS2_v2).

| Versión | Modelo | Revisión | F1 macro | Recall negative | Recall neutral | Recall positive | Peor subgrupo (caída) | Latencia p95 (ms) | Puerta | Razón si falla |
|---|---|---|---:|---:|---:|---:|---|---:|---|---|
| 1 (referencia) | `lxyuan/distilbert-base-multilingual-cased-sentiments-student` | `cf991100` | 0.357 | 0.00 | 0.50 | 0.67 | — (es la referencia) | 331 | No aprueba | F1 macro < 0.70; recall `negative` < 0.50; p95 > 300 ms |
| 2 | `cardiffnlp/twitter-xlm-roberta-base-sentiment` | `f2f1202b` | 0.694 | 0.50 | 0.50 | 1.00 | Ninguno cae (máx. 0.000) | 412 | No aprueba | F1 macro < 0.70 (por 0.006); p95 > 300 ms |
| 3 (control) | `cardiffnlp/twitter-roberta-base-sentiment-latest` | `3216a57f` | 0.148 | 0.00 | 1.00 | 0.00 | `estandar` y `mayusculas` (0.333) | 296 | No aprueba | F1 macro < 0.70; recall `negative` y `positive` < 0.50; regresión en 2 subgrupos |

Jobs de Azure ML: versión 1 `lemon_octopus_jfql5dhh42`, versión 2 `honest_brain_4gbzd8sk94` (contra la 1),
versión 3 `plum_gyro_qbl767n9d8` (contra la 1).

## Predicciones por ejemplo

`eval.py` no guarda las predicciones ni la matriz de confusión. Las predicciones de esta tabla se
reconstruyeron probando las 3⁷ combinaciones posibles: para cada versión, solo una combinación
reproduce exactamente su F1 macro, sus recalls y sus F1 por subgrupo.

| Texto | Subgrupo | Real | v1 | v2 | v3 |
|---|---|---|---|---|---|
| La explicación fue clara y útil. | estandar | positive | ✓ positive | ✓ positive | ✗ neutral |
| No entendí nada de la sesión. | estandar | negative | ✗ neutral | ✓ negative | ✗ neutral |
| La clase estuvo bien. | corto | neutral | ✗ positive | ✗ positive | ✓ neutral |
| EXCELENTE EXPLICACIÓN | mayusculas | positive | ✓ positive | ✓ positive | ✗ neutral |
| Claro, porque perder dos horas fue fantástico. | ironia | negative | ✗ positive | ✗ positive | ✗ neutral |
| La actividad estuvo chévere. | jerga | positive | ✗ negative | ✓ positive | ✗ neutral |
| The class estuvo normal. | mixto | neutral | ✓ neutral | ✓ neutral | ✓ neutral |

Matrices de confusión (filas = real, columnas = predicción, en orden negative / neutral / positive):

| | v1 | v2 | v3 |
|---|---|---|---|
| negative | 0 / 1 / 1 | 1 / 0 / 1 | 0 / 2 / 0 |
| neutral | 0 / 1 / 1 | 0 / 1 / 1 | 0 / 2 / 0 |
| positive | 1 / 0 / 2 | 0 / 0 / 3 | 0 / 3 / 0 |

## Observación sobre la matriz de confusión

El error más frecuente de la versión 2 es **predecir `positive` cuando no lo es**. Sus dos errores
van a esa columna:

- **Ironía:** *"Claro, porque perder dos horas fue fantástico."* (real `negative`). El modelo se queda
  con la palabra literal "fantástico" y no capta el sarcasmo. La versión 1 comete el mismo error. Ningún
  modelo acierta el subgrupo `ironia`.
- **Neutral corto:** *"La clase estuvo bien."* (real `neutral`). "Bien" se lee como aprobación. La
  frontera entre `neutral` y `positive` es discutible incluso para quien etiqueta; según `LABELING.md`,
  ese desacuerdo debería registrarse.

La versión 3 muestra otro patrón: predice `neutral` para los 7 ejemplos. Como no entiende español, cae
en la clase "sin polaridad". Su latencia baja (296 ms) no compensa eso.

## Notas para leer las métricas

- **F1 por subgrupo con un solo ejemplo.** `eval.py` calcula F1 macro sobre las tres etiquetas aunque
  el subgrupo tenga un solo ejemplo. Por eso un acierto vale 0.333 y no 1.0, y un fallo vale 0.0. En
  `estandar`, con dos ejemplos, el máximo es 0.667.
- **Tamaño de la muestra.** Con 7 ejemplos, cada predicción mueve el F1 macro varias centésimas. La
  versión 2 queda a 0.006 del umbral, menos que el efecto de cambiar una sola predicción.
- **Latencia.** El p95 sobre 7 mediciones queda muy cerca del valor máximo, y la primera inferencia
  suele ser más lenta porque incluye el calentamiento del modelo. Es probable que el p95 refleje sobre
  todo ese arranque más que la latencia en régimen normal.
