# Decisión de despliegue

## Modelo elegido

**No se despliega ningún candidato.** Ninguna versión aprueba la puerta (`gate()`), y las reglas del
taller no permiten saltarla. La versión 2 queda como **candidato preferido**, pendiente de una nueva
evaluación.

- Modelo: `cardiffnlp/twitter-xlm-roberta-base-sentiment` (`sentimiento-grupo-1`)
- Versión: 2
- Revisión inmutable: `f2f1202b1bdeb07342385c3f807f9c07cd8f5cf8`

## Evidencia

Comparación de la versión 2 con la referencia (versión 1), según `metrics.json` y `gate.json`
(ver `docs/matriz.md`):

| Métrica | v1 (referencia) | v2 (candidato) | Umbral |
|---|---:|---:|---|
| F1 macro | 0.357 | **0.694** | ≥ 0.70 |
| Recall negative | 0.00 | **0.50** | ≥ 0.50 |
| Recall neutral | 0.50 | 0.50 | ≥ 0.50 |
| Recall positive | 0.67 | 1.00 | ≥ 0.50 |
| Peor subgrupo (caída frente a v1) | — | ninguno (0.000) | ≤ 0.05 |
| Latencia p95 | 331 ms | **412 ms** | ≤ 300 ms |

- F1 macro: 0.694, casi el doble que la referencia, pero 0.006 por debajo del umbral.
- Recall por clase: es la única versión que reconoce `negative` (0.50). La versión 1 no acierta ningún
  negativo.
- Peor subgrupo: ningún subgrupo empeora frente a la versión 1. `ironia` y `corto` siguen en 0.0, igual
  que en la versión 1.
- Latencia p95: 412 ms, 112 ms por encima del umbral y 81 ms más que la referencia.

Razones del rechazo (`gate.json`): F1 macro < 0.70 y p95 > 300 ms.

## Trade-off aceptado

Si la versión 2 llegara a aprobar, se aceptaría **más latencia a cambio de detectar los comentarios
negativos**. Para un sistema de retroalimentación de clases, no ver ningún comentario negativo (lo que
hace la versión 1) es peor que responder 80 ms más lento. La versión 3 muestra el caso contrario:
cumple la latencia (296 ms), pero predice `neutral` para todo porque no entiende español.

## Riesgo abierto

- **Muestra muy pequeña.** Con 7 ejemplos, una sola predicción mueve el F1 macro más que la distancia
  de la versión 2 al umbral (0.006). Antes de decidir hace falta el conjunto oculto del instructor o un
  conjunto visible más grande.
- **Ironía y neutrales cortos.** Los dos errores de la versión 2 son predecir `positive` para una ironía
  negativa ("…fue fantástico") y para un neutral corto ("La clase estuvo bien"). En comentarios de
  estudiantes, el sarcasmo es frecuente. Un modelo con este sesgo sobrestimaría la satisfacción.
- **Medición de la latencia.** El p95 sobre 7 inferencias probablemente refleja el calentamiento de la
  primera llamada. Ninguno de los modelos multilingües cumple 300 ms en `Standard_DS2_v2`. Se propone
  revisar, mediante un pull request justificado y sin tocar `gate()`, si la latencia debe medirse
  después de calentar el modelo o con un cómputo distinto.
- **Uso con personas.** Aplicado a estudiantes reales, el sistema sería de alto riesgo (Reglamento de IA
  de la UE, anexo de educación) y los datos estarían sujetos a la Ley 1581 de 2012.

**Monitoreo propuesto:** si la versión 2 se despliega más adelante, seguir el recall de `negative` y la
proporción de predicciones `positive` sobre una muestra etiquetada periódicamente, porque ahí está su
error principal.
