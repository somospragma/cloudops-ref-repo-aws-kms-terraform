mock_provider "aws" {
  alias = "project"
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
}

variables {
  client      = "pragma"
  project     = "kratos"
  environment = "dev"
}

run "symmetric_default_is_unchanged" {
  command = plan
  providers = { aws.project = aws.project }
  variables {
    kms_config = {
      s3 = { description = "s3", enable_key_rotation = true, statements = [] }
    }
  }
  assert {
    condition     = aws_kms_key.key["s3"].key_usage == "ENCRYPT_DECRYPT" && aws_kms_key.key["s3"].customer_master_key_spec == "SYMMETRIC_DEFAULT"
    error_message = "default keys must stay symmetric"
  }
}

run "signing_key" {
  command = plan
  providers = { aws.project = aws.project }
  variables {
    kms_config = {
      sign = { description = "sign", enable_key_rotation = false, key_usage = "SIGN_VERIFY", customer_master_key_spec = "ECC_NIST_P256", statements = [] }
    }
  }
  assert {
    condition     = aws_kms_key.key["sign"].key_usage == "SIGN_VERIFY" && aws_kms_key.key["sign"].customer_master_key_spec == "ECC_NIST_P256"
    error_message = "signing key must be asymmetric"
  }
}

run "symmetric_without_rotation_is_refused" {
  command = plan
  providers = { aws.project = aws.project }
  variables {
    kms_config = {
      s3 = { description = "s3", enable_key_rotation = false, statements = [] }
    }
  }
  expect_failures = [var.kms_config]
}

run "asymmetric_with_rotation_is_refused" {
  command = plan
  providers = { aws.project = aws.project }
  variables {
    kms_config = {
      sign = { description = "sign", enable_key_rotation = true, key_usage = "SIGN_VERIFY", customer_master_key_spec = "ECC_NIST_P256", statements = [] }
    }
  }
  expect_failures = [var.kms_config]
}

run "sign_verify_with_symmetric_spec_is_refused" {
  command = plan
  providers = { aws.project = aws.project }
  variables {
    kms_config = {
      sign = { description = "sign", enable_key_rotation = true, key_usage = "SIGN_VERIFY", statements = [] }
    }
  }
  expect_failures = [var.kms_config]
}
