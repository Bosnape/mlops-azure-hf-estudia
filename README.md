# mlops-azure-hf: MLOps en la práctica: comparación de modelos de sentimiento con Azure y Hugging Face

Repositorio base del taller de MLOps. Cada grupo lo usa como punto de partida para construir, desplegar y comparar modelos de clasificación de sentimiento en Azure Machine Learning, con automatización en GitHub Actions y la infraestructura definida en Terraform.

> **Importante:** no hagas fork de este repositorio. Usa **Use this template > Create a new repository**. Así obtienes una copia sin historial y eliges tu propia visibilidad. Nombra tu copia `mlops-azure-hf`.

## Datos sintéticos y uso educativo

- Todos los comentarios de este repositorio son **sintéticos**, generados por el equipo del taller. No corresponden a estudiantes reales.
- El proyecto es **educativo**. No está preparado para producción ni para tomar decisiones sobre personas.
- Un sistema de este tipo, aplicado a estudiantes, puede considerarse de alto riesgo bajo el Reglamento de IA de la UE (2024/1689), en el anexo de educación. En Colombia, cualquier dato real de estudiantes está sujeto a la Ley 1581 de 2012 (habeas data). Este tema se discute en la sesión; no se resuelve en el código.

## Objetivo del taller

Al terminar, deberías poder:

1. Desplegar infraestructura de Azure con Terraform, sin pasos manuales en el portal.
2. Registrar cualquier modelo de Hugging Face con una revisión fija y trazable.
3. Evaluar un modelo con métricas, una puerta de calidad y una comparación contra la versión actual.
4. Tomar y justificar una decisión de despliegue.

## Estructura del repositorio

```
.
├── .github/workflows/
│   ├── register-model.yml     # Descarga y registra un modelo de Hugging Face
│   └── eval-model.yml         # Lanza el job de evaluación y espera el veredicto
├── infra/
│   ├── modules/
│   │   ├── 1_base/            # Grupo de recursos y presupuesto
│   │   ├── 2_storage/         # Cuenta de almacenamiento
│   │   ├── 3_security/        # Key Vault y permisos
│   │   ├── 4_monitoring/      # Log Analytics y Application Insights
│   │   ├── 5_ml-workspace/    # Workspace de Azure ML y cómputo CPU
│   │   └── 6_github/          # Aplicación de Entra ID y credencial federada para OIDC
│   └── workshop/              # Raíz de Terraform: aquí se ejecutan todos los comandos
├── scripts/
│   └── register_model.py      # Descarga desde Hugging Face y registro en Azure ML
├── evals/
│   ├── eval.py                # Métricas, gate() y generación de resultados
│   └── evals.yml              # Umbrales y categorías de evaluación
├── jobs/
│   └── evaluar.yml            # Job de evaluación en Azure ML
├── env/
│   ├── eval-conda.yml         # Dependencias de evaluación
│   └── eval.yml               # Entorno del job de evaluación
├── data/eval/
│   ├── eval.csv               # Conjunto de evaluación visible
│   └── LABELING.md            # Regla de etiquetado
├── docs/
│   ├── matriz.md              # Plantilla de la matriz de comparación
│   └── DECISION.md            # Plantilla de la decisión
├── install-just.sh             # Instala just según el sistema operativo
├── justfile                    # Atajos para ejecutar Terraform
├── LICENSE                     # Licencia Apache 2.0
└── README.md
```

La numeración de `infra/modules/` es intencional: refleja el orden didáctico
de creación. Las dependencias reales se expresan en `infra/workshop/main.tf`
con referencias entre módulos y `depends_on`.

### Qué no encontrarás aquí, y por qué

- **Pesos de modelos.** Se descargan y se registran en Azure ML. No se suben a Git.
- **Conjunto de evaluación oculto.** Lo conserva el instructor fuera del repositorio. Si estuviera aquí, el eval perdería sentido.
- **Claves, tokens e IDs de suscripción.** Los valores sensibles viven en secretos de GitHub y en Key Vault.
- **Estados de Terraform.** `terraform.tfstate` está en `.gitignore`.

## Requisitos

- Una suscripción de Azure donde puedas crear grupos de recursos, asignaciones RBAC y aplicaciones de Entra ID.
- Cuenta de GitHub y cuenta gratuita de Hugging Face
- En tu equipo: Python 3.11, Git, `curl`, Azure CLI y Terraform 1.5 o superior.
- Sesión iniciada con `az login`.
- Extensión de Azure ML instalada con `az extension add --name ml --upgrade`.

## Preparación del instructor

1. En **Settings > General**, activa **Template repository**. Sin esta opción,
   los alumnos no verán **Use this template**.
2. Verifica y publica las revisiones inmutables de Hugging Face indicadas en
   la tabla del Paso 3. Cada revisión debe exponer exactamente las etiquetas
   `negative`, `neutral` y `positive`.
3. Confirma que las cuentas de los alumnos pueden crear aplicaciones en Entra
   ID y asignaciones RBAC. En algunos tenants educativos esta operación está
   bloqueada. En ese caso, el instructor debe crear la aplicación, la
   credencial federada y la asignación de rol, y entregar al alumno los IDs
   que debe copiar como secretos; el alumno omite `just apply-github`.

## Preparación de tu copia

1. Crea tu copia con **Use this template** y nómbrala `mlops-azure-hf`.
2. Habilita los workflows en la pestaña **Actions**.
3. Clona tu copia:

```bash
git clone https://github.com/<TU_USUARIO>/mlops-azure-hf.git
cd mlops-azure-hf
```

## Paso 1: infraestructura con Terraform

Terraform se ejecuta desde `infra/workshop`, pero el `justfile` permite lanzar
todos los comandos desde la raíz del repositorio.

```bash
cp infra/workshop/terraform.tfvars.example infra/workshop/terraform.tfvars
# Mantén project = "mlops-taller" para que los comandos de esta guía coincidan.
# Edita alert_email, storage_prefix,
# security_prefix, github_owner y github_repo.
```

### Instalar `just`

El instalador detecta macOS, Linux o Windows (Git Bash/MSYS/Cygwin), instala
`just` con un gestor compatible o con el instalador oficial y ejecuta
`terraform init`:

```bash
./install-just.sh
just --list
```

### Crear los módulos uno por uno

Ejecuta las recetas desde la raíz y respeta este orden:

```bash
just plan
just apply-base
just apply-storage
just apply-security
just apply-monitoring
just apply-ml-workspace
just apply-github
```

Cada receta usa `terraform -chdir=infra/workshop apply -target=module.<nombre>`.
Terraform también incluye las dependencias necesarias.

Para aplicar toda la infraestructura en una sola operación:

```bash
just apply-all
```

Al terminar, obtén los valores para los secretos de GitHub:

```bash
terraform -chdir=infra/workshop output -raw azure_client_id
terraform -chdir=infra/workshop output -raw azure_tenant_id
terraform -chdir=infra/workshop output -raw azure_subscription_id
```

## Paso 2: secretos de GitHub Actions

Después de `just apply-github`, ve a **Settings > Secrets and variables >
Actions > New repository secret** y crea manualmente:

| Nombre | Valor |
|---|---|
| `AZURE_CLIENT_ID` | Salida de `azure_client_id` |
| `AZURE_TENANT_ID` | Salida de `azure_tenant_id` |
| `AZURE_SUBSCRIPTION_ID` | Salida de `azure_subscription_id` |

Estos valores identifican la aplicación, pero no son contraseñas. La autenticación usa OIDC: GitHub obtiene un token temporal que Azure acepta solo desde tu repositorio y rama `main`.

## Paso 3: registrar un modelo

Los modelos de la lista son los que cada grupo puede comparar:

| Modelo | Idioma |  Nota |
|---|---|---|---|
| `lxyuan/distilbert-base-multilingual-cased-sentiments-student` | Multilingüe, incluye español |   Ligero |
| `cardiffnlp/twitter-xlm-roberta-base-sentiment` | Multilingüe, incluye español |  Más grande, entrenado en tweets |
| `cardiffnlp/twitter-roberta-base-sentiment-latest` | Solo inglés | Control: sirve para observar cómo falla fuera de idioma |


Tengan en cuenta que, el registro rechaza cualquier
modelo cuyas etiquetas no sean exactamente `negative`, `neutral` y `positive`.

Ejecuta el workflow:

1. Ve a **Actions > register-model > Run workflow**.
2. Completa:
   - `repo_id`: el repositorio del modelo
   - `revision`: la revisión de la tabla
   - `model_name`: un nombre estable, por ejemplo `sentimiento-grupo-1`
   - `model_version`: `1`, o el número que corresponda
3. Revisa la salida: debe mostrar el nombre, la versión y el hash de revisión registrado.

Repite con el segundo modelo, con otra versión.

## Paso 4: evaluar y comparar

### Qué hace la evaluación

El job `eval-model` calcula, para el candidato y para la versión actual:

- **F1 macro**, la métrica principal.
- **Recall por clase**, para ver qué clase falla.
- **Matriz de confusión**, guardada como artefacto.
- **F1 por subgrupo**: `estandar`, `corto`, `mayusculas`, `ironia`, `jerga` y `mixto`.
- **Latencia p95** en el cómputo del taller.

Luego aplica la **función `gate()`** de `evals/eval.py`, que decide si el candidato aprueba.

### Qué es `gate()`

`gate()` es la única regla que decide si un candidato aprueba. Recibe las métricas del candidato, las de la versión actual y la latencia, y devuelve si aprueba y, si no, las razones.

| Regla | Condición |
|---|---|
| F1 macro | ≥ 0.70 |
| Recall por clase | ≥ 0.50 en cada clase |
| Regresión por subgrupo | No puede caer más de 0.05 frente a la versión actual |
| Latencia p95 | ≤ 300 ms |

`evals/evals.yml` es la única fuente de verdad para estos umbrales y para las
categorías evaluadas. `evals/eval.py` carga ese archivo al iniciar. Cambiar un
umbral requiere un pull request con justificación.

### Ejecutar la evaluación

1. Ve a **Actions > eval-model > Run workflow**.
2. Indica `candidate_version` (la versión que acabas de registrar) y `baseline_version` (la versión actual de referencia).
3. Espera el resultado. Si el job falla, la puerta no fue superada.
4. Descarga las salidas del job desde Azure ML (**Jobs** en el studio) y revisa `metrics.json` y `gate.json`.

También puedes consultar y descargar una ejecución desde la CLI:

```bash
az ml job show --name <JOB_NAME> \
  --resource-group rg-mlops-taller --workspace-name mlw-mlops-taller
az ml job download --name <JOB_NAME> --all \
  --download-path ./job-output \
  --resource-group rg-mlops-taller --workspace-name mlw-mlops-taller
```

### Llenar la matriz de comparación

Copia `docs/matriz.md` y completa una fila por modelo evaluado:

| Versión | Modelo | Revisión | F1 macro | Recall negative | Recall neutral | Recall positive | Peor subgrupo (caída) | Latencia p95 (ms) | Puerta | Razón si falla |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | | | | | | | | | | |
| 2 | | | | | | | | | | |
| 3 | | | | | | | | | | |

Incluye como referencia la versión actual. Un F1 macro que sube mientras un recall cae por debajo de 0.50 no debe aprobarse; la matriz deja ver ese caso.

### Escribir la decisión

Completa `docs/DECISION.md` con:

1. **Modelo elegido** y versión.
2. **Métricas que pesaron** en la decisión, con sus valores.
3. **Trade-off aceptado**, por ejemplo más precisión a costa de más latencia.
4. **Riesgo abierto**, por ejemplo subgrupos con pocos ejemplos o cambios esperados en el tipo de comentarios.

Una decisión sin justificación con números no se considera completa.

## Tareas obligatorias

- [ ] Registrar dos modelos de la lista con `register-model`.
- [ ] Evaluar ambos contra la versión actual con `eval-model`.
- [ ] Llenar la matriz de comparación con los resultados de `metrics.json` y `gate.json`.
- [ ] Escribir `DECISION.md` con modelo, métricas, trade-off y riesgo.
- [ ] Revisar un caso de la matriz de confusión y anotar una observación concreta sobre el error más frecuente.

## Reglas de trabajo

- **No subas claves, tokens ni estados de Terraform.** El repositorio es público.
- **Usa siempre la revisión fijada**, nunca una rama.
- **Usa el mismo conjunto de evaluación y el mismo cómputo** que el resto de la clase, para que las comparaciones sean justas.
- **No modifiques `gate()` para aprobar un modelo.** Si crees que un umbral es incorrecto, propón un cambio con justificación.

## Limpieza al terminar

Al final de la sesión, en este orden:

```bash
# Revisa jobs en ejecución o en cola y cancela cada uno antes de destruir:
az ml job list \
  --resource-group rg-mlops-taller --workspace-name mlw-mlops-taller \
  --query "[?status=='Running' || status=='Queued'].{name:name,status:status}" \
  --output table
az ml job cancel --name <JOB_NAME> \
  --resource-group rg-mlops-taller --workspace-name mlw-mlops-taller

# Destruye los módulos en el orden inverso de sus dependencias:
just destroy-all
```

Verifica que no quedan recursos del taller:

```bash
az group exists --name rg-mlops-taller
```

El resultado esperado es `false`.

## Solución de problemas

- **El registro falla por etiquetas:** la revisión del modelo no coincide con las etiquetas esperadas. Usa la revisión indicada en la tabla.
- **El job de evaluación falla:** revisa `gate.json` en las salidas del job. Cada razón indica qué regla no se cumplió.
- **Error de autenticación en GitHub Actions:** verifica los tres secretos y que el workflow se ejecute desde la rama `main`.
- **Error de cuota en Azure:** cambia de región o de tamaño de máquina, y avisa al instructor.

## Contacto

- Para dudas del taller, usa el canal definido por tu instructor o abre un issue en tu copia.

## Licencia

El código de este repositorio se distribuye bajo la licencia Apache 2.0.
Consulta [LICENSE](LICENSE).

Los modelos de Hugging Face tienen sus propias licencias. Revisa la model card de cada uno antes de usarlo fuera del taller.