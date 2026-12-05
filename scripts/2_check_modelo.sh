az ml model list -g rg-mlops-taller -w mlw-mlops-taller -o table

az ml model show -n sentimiento-local -v 1 -g rg-mlops-taller -w mlw-mlops-taller \
  --query "{nombre:name, version:version, etiquetas:tags}" -o json