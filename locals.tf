locals {
  # Generar nombres estandarizados para las claves KMS usando la clave del mapa
  # Eliminamos var.service del final para evitar redundancia
  kms_names = {
    for k, v in var.kms_config : k => "${var.client}-${var.project}-${var.environment}-kms-${k}"
  }
  
  # Generar nombres de alias para las claves KMS usando la clave del mapa
  kms_aliases = {
    for k, v in var.kms_config : k => "alias/${var.client}-${var.project}-${var.environment}-kms-${k}"
  }

  # Statements que duplican o reemplazan EnableRootAccountPermissions
  # (el modulo ya lo inyecta con kms:* para la cuenta y deploy_role_arn)
  root_duplicates = flatten([
    for k, v in var.kms_config : [
      for s in v.statements : "${k}/${s.sid}"
      if s.sid == "EnableRootAccountPermissions" || (
        s.effect == "Allow" && s.type == "AWS" && length(s.condition) == 0 &&
        length(setintersection(s.actions, ["kms:*", "*"])) > 0 &&
        anytrue([for id in s.identifiers : can(regex("^(arn:aws[a-z-]*:iam::[0-9]{12}:root|[0-9]{12})$", id))])
      )
    ]
  ])
}
