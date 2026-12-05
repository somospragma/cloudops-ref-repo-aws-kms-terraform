# Pruebas de politica del modulo. Usan el provider aws real con credenciales
# falsas: no se contacta AWS (command = plan + override_data).

provider "aws" {
  alias                       = "project"
  region                      = "us-east-1"
  access_key                  = "fake"
  secret_key                  = "fake"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

override_data {
  target = data.aws_caller_identity.current
  values = {
    account_id = "111122223333"
  }
}

# Sin usar las opciones nuevas, la politica debe ser identica a v1.0.0
run "default_sin_opt_in" {
  command = plan

  variables {
    client      = "pragma"
    environment = "dev"
    project     = "demo"
    kms_config = {
      s3 = {
        description         = "Clave de prueba"
        enable_key_rotation = true
        statements = [
          {
            sid         = "AllowS3Service"
            actions     = ["kms:Decrypt", "kms:GenerateDataKey*"]
            resources   = ["*"]
            effect      = "Allow"
            type        = "Service"
            identifiers = ["s3.amazonaws.com"]
            condition   = []
          }
        ]
      }
    }
  }

  assert {
    condition     = toset([for s in jsondecode(aws_kms_key.key["s3"].policy).Statement : s.Sid]) == toset(["EnableRootAccountPermissions", "AllowS3Service"])
    error_message = "Sin opt-in la politica solo debe tener root + statements declarados."
  }
}

# Deny opcional: genera el statement Deny con ArnLike y excepcion via servicio
run "deny_opt_in" {
  command = plan

  variables {
    client      = "pragma"
    environment = "dev"
    project     = "demo"
    kms_config = {
      s3 = {
        description         = "Clave de prueba"
        enable_key_rotation = true
        statements          = []
        deny_crypto_use = {
          principal_arn_patterns = ["arn:aws:iam::*:role/aws-reserved/sso.amazonaws.com/*AWSReservedSSO_*ReadOnly*"]
          except_via_services    = ["logs.us-east-1.amazonaws.com"]
        }
      }
    }
  }

  assert {
    condition = anytrue([
      for s in jsondecode(aws_kms_key.key["s3"].policy).Statement :
      s.Sid == "DenyCryptoUseByPrincipalArn" && s.Effect == "Deny" &&
      contains(keys(s.Condition), "ArnLike") && contains(keys(s.Condition), "StringNotEquals")
    ])
    error_message = "Debe existir el Deny con ArnLike (aws:PrincipalArn) y StringNotEquals (kms:ViaService)."
  }

  assert {
    condition     = contains([for s in jsondecode(aws_kms_key.key["s3"].policy).Statement : s.Sid], "EnableRootAccountPermissions")
    error_message = "El statement root del modulo debe seguir presente."
  }
}

# Un statement que replica el root del modulo dispara el check (advertencia)
run "root_duplicado_advierte" {
  command = plan

  variables {
    client      = "pragma"
    environment = "dev"
    project     = "demo"
    kms_config = {
      s3 = {
        description         = "Clave de prueba"
        enable_key_rotation = true
        statements = [
          {
            sid         = "AllowRootAccess"
            actions     = ["kms:*"]
            resources   = ["*"]
            effect      = "Allow"
            type        = "AWS"
            identifiers = ["arn:aws:iam::111122223333:root"]
          }
        ]
      }
    }
  }

  expect_failures = [check.root_statement_duplicado]
}

# Patrones vacios no se admiten: un Deny sin patrones bloquearia a todos
run "patterns_vacios_falla" {
  command = plan

  variables {
    client      = "pragma"
    environment = "dev"
    project     = "demo"
    kms_config = {
      s3 = {
        description         = "Clave de prueba"
        enable_key_rotation = true
        statements          = []
        deny_crypto_use = {
          principal_arn_patterns = []
        }
      }
    }
  }

  expect_failures = [var.kms_config]
}
