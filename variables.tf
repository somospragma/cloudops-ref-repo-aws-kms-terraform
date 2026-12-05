# La variable service ya no es necesaria ya que usamos la clave del mapa para identificar el servicio

variable "client" {
  description = "Nombre del cliente o empresa"
  type        = string
  
  validation {
    condition     = length(var.client) > 2 && length(var.client) <= 10
    error_message = "El nombre del cliente debe tener entre 3 y 10 caracteres."
  }
}

variable "environment" {
  description = "Entorno en el que se desplegarán los recursos (dev, qa, pdn, prod)"
  type        = string
  
  validation {
    condition     = contains(["dev", "qa", "pdn", "prod"], var.environment)
    error_message = "El entorno debe ser uno de: dev, qa, pdn, prod."
  }
}

variable "project" {
  description = "Nombre del proyecto"
  type        = string
  
  validation {
    condition     = length(var.project) > 2 && length(var.project) <= 15
    error_message = "El nombre del proyecto debe tener entre 3 y 15 caracteres."
  }
}

variable "deploy_role_arn" {
  description = "ARN del rol de deployment para operaciones de KMS (requerido para pipelines OIDC/cross-account)"
  type        = string
  default     = null
  
  validation {
    condition     = var.deploy_role_arn == null || can(regex("^arn:aws:iam::[0-9]{12}:role/.+", var.deploy_role_arn))
    error_message = "deploy_role_arn debe ser un ARN válido de rol IAM o null."
  }
}
variable "kms_config" {
  description = "Configuración de claves KMS a crear"
  type = map(object({
    description         = string
    enable_key_rotation = bool
    statements = list(object({
      sid         = string
      actions     = list(string)
      resources   = list(string)
      effect      = string
      type        = string
      identifiers = list(string)
      condition = optional(list(object({
        test     = string
        variable = string
        values   = list(string)
      })), [])
    }))
    additional_tags = optional(map(string), {})
    deny_crypto_use = optional(object({
      sid                    = optional(string, "DenyCryptoUseByPrincipalArn")
      principal_arn_patterns = list(string)
      except_via_services    = optional(list(string), [])
    }), null)
  }))
  
  validation {
    condition = alltrue([
      for k, v in var.kms_config : 
      length(v.description) > 0
    ])
    error_message = "Todas las claves KMS deben tener una descripción."
  }
  
  validation {
    condition = alltrue([
      for k, v in var.kms_config : 
      v.enable_key_rotation == true
    ])
    error_message = "La rotación de claves debe estar habilitada para todas las claves KMS por motivos de seguridad."
  }

  validation {
    condition = alltrue([
      for k, v in var.kms_config :
      v.deny_crypto_use == null ? true : (
        length(v.deny_crypto_use.principal_arn_patterns) > 0 &&
        alltrue([for p in v.deny_crypto_use.principal_arn_patterns : startswith(p, "arn:aws")])
      )
    ])
    error_message = "deny_crypto_use.principal_arn_patterns no puede estar vacio y solo admite ARNs (arn:aws...)."
  }
}
