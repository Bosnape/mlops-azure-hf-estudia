set shell := ["bash", "-cu"]

workshop := "infra/workshop"

# Show available recipes
default:
    @just --list

# Initialize Terraform in the workshop root
install:
    terraform -chdir={{workshop}} init

# Preview the full workshop plan
plan:
    terraform -chdir={{workshop}} plan

# Apply every Azure module in order
apply-all:
    terraform -chdir={{workshop}} apply

# Destroy every Azure module in reverse order
destroy-all:
    terraform -chdir={{workshop}} destroy

# 1. Resource group and budget
apply-base:
    terraform -chdir={{workshop}} apply -target=module.base

# 2. Storage account
apply-storage:
    terraform -chdir={{workshop}} apply -target=module.storage

# 3. Key Vault and permissions
apply-security:
    terraform -chdir={{workshop}} apply -target=module.security

# 4. Log Analytics and Application Insights
apply-monitoring:
    terraform -chdir={{workshop}} apply -target=module.monitoring

# 5. Azure ML workspace and CPU compute
apply-ml-workspace:
    terraform -chdir={{workshop}} apply -target=module.ml_workspace

# 6. GitHub Actions federated identity and Azure role assignment
apply-github:
    terraform -chdir={{workshop}} apply -target=module.github

# Destroy a single module. Example: just destroy-module module.github
destroy-module target:
    terraform -chdir={{workshop}} destroy -target={{target}}
