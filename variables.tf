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
      condition = list(object({
        test     = string
        variable = string
        values   = list(string)
      }))
    }))
    additional_tags = optional(map(string), {})
    # Por defecto la llave es simétrica de cifrado (comportamiento de v1.0.0).
    # Una llave de firma usa key_usage = "SIGN_VERIFY" y un tipo asimétrico.
    key_usage                = optional(string, "ENCRYPT_DECRYPT")
    customer_master_key_spec = optional(string, "SYMMETRIC_DEFAULT")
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
      contains(["ENCRYPT_DECRYPT", "SIGN_VERIFY"], v.key_usage)
    ])
    error_message = "key_usage debe ser ENCRYPT_DECRYPT o SIGN_VERIFY."
  }
  validation {
    condition = alltrue([
      for k, v in var.kms_config :
      v.key_usage == "ENCRYPT_DECRYPT" ? v.customer_master_key_spec == "SYMMETRIC_DEFAULT" : v.customer_master_key_spec != "SYMMETRIC_DEFAULT"
    ])
    error_message = "ENCRYPT_DECRYPT requiere SYMMETRIC_DEFAULT; SIGN_VERIFY requiere un tipo asimétrico (por ejemplo ECC_NIST_P256 o RSA_2048)."
  }
  validation {
    condition = alltrue([
      for k, v in var.kms_config :
      v.customer_master_key_spec == "SYMMETRIC_DEFAULT" ? v.enable_key_rotation == true : v.enable_key_rotation == false
    ])
    error_message = "Las llaves simétricas deben tener la rotación habilitada por motivos de seguridad; las asimétricas no admiten rotación automática y deben declararla en false."
  }
}
