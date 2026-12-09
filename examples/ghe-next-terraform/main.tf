locals {
  ghe_next_compliance_pipeline_urls = {
    ibm_ghe    = "https://ibm.ghe.com/one-pipeline/compliance-pipelines"
    sandbox    = "https://sandbox.github.ibm.com/one-pipeline/compliance-pipelines"
    integrated = "https://github.ibm.com/one-pipeline/compliance-pipelines"
  }

  ghe_next_compliance_pipeline_url = lookup(local.ghe_next_compliance_pipeline_urls, var.ghe_next_git_id, "")

  minimal_properties = [
    {
      "name" : "ibmcloud-api-key",
      "type" : "secure",
      "value" : var.ibmcloud_api_key_secret_crn
    },
    {
      "name" : "cos-api-key",
      "type" : "secure",
      "value" : var.cos_api_key_secret_crn
    },
    {
      "name" : "cos-bucket-name",
      "type" : "text",
      "value" : var.cos_bucket_name
    },
    {
      "name" : "cos-endpoint",
      "type" : "text",
      "value" : var.cos_endpoint
    },
    {
      "name" : "pipeline-config-branch",
      "type" : "text",
      "value" : var.app_repo_branch
    },
    {
      "name" : "pipeline-config",
      "type" : "text",
      "value" : ".na-pipeline-config.yaml"
    },
    {
      "name" : "registry-region",
      "type" : "text",
      "value" : var.registry_region
    },
    {
      "name" : "registry-namespace",
      "type" : "text",
      "value" : var.registry_namespace
    },
    {
      "name" : "signing-key",
      "type" : "secure",
      "value" : var.signing_key_secret_crn
    },
    {
      "name" : "deploy-ibmcloud-api-key",
      "type" : "secure",
      "value" : var.deploy_ibmcloud_api_key_secret_crn
    },
    {
      "name" : "cluster-name",
      "type" : "text",
      "value" : var.cluster_name
    },
    {
      "name" : "cluster-namespace",
      "type" : "text",
      "value" : var.cluster_namespace
    },
    {
      "name" : "skip-inventory-update-on-failure",
      "type" : "text",
      "value" : "0"
    }
  ]

  ci_pipeline_properties = jsonencode(
    [
      {
        "pipeline_id" : "ci",
        "properties" : local.minimal_properties
      },
      {
        "pipeline_id" : "pr",
        "properties" : local.minimal_properties
      }
    ]
  )

  cd_pipeline_properties = jsonencode(
    [
      {
        "pipeline_id" : "cd",
        "properties" : local.minimal_properties
      }
    ]
  )
  cc_pipeline_properties = jsonencode([
    {
      "pipeline_id" : "cc",
      "properties" : local.minimal_properties
    }
    ]
  )

}

module "terraform_devsecops_alm" {
  source                                        = "./../.."
  ibmcloud_api_key                              = var.ibmcloud_api_key
  create_ci_toolchain                           = true
  create_cd_toolchain                           = true
  create_cc_toolchain                           = true
  toolchain_name                                = var.toolchain_name
  toolchain_region                              = var.toolchain_region
  toolchain_resource_group                      = var.toolchain_resource_group
  sm_instance_crn                               = var.sm_instance_crn
  repo_git_provider                             = "githubconsolidated"
  repo_git_id                                   = var.ghe_next_git_id
  repo_auth_type                                = var.ghe_next_auth_type
  repo_github_app_auth_method                   = var.ghe_next_github_app_auth_method
  repo_github_app_credential_app_id             = var.ghe_next_github_app_credential_app_id
  repo_github_app_credential_private_key_crn    = var.ghe_next_github_app_credential_private_key_secret_crn
  repo_apply_settings_to_compliance_repos       = true
  repo_git_token_secret_crn                     = var.repo_git_token_secret_crn
  compliance_pipeline_repo_use_group_settings   = false
  compliance_pipeline_repo_git_provider         = "githubconsolidated"
  compliance_pipeline_repo_git_id               = var.ghe_next_git_id
  compliance_pipeline_repo_auth_type            = var.ghe_next_auth_type
  compliance_pipeline_repo_git_token_secret_crn = var.repo_git_token_secret_crn
  compliance_pipeline_existing_repo_url         = local.ghe_next_compliance_pipeline_url
  compliance_pipeline_branch                    = "v10"
  pipeline_config_repo_existing_url             = var.app_repo_existing_url
  pipeline_config_repo_branch                   = var.app_repo_branch
  inventory_repo_existing_url                   = var.inventory_repo_existing_url
  issues_repo_existing_url                      = var.issues_repo_existing_url
  ci_app_repo_existing_url                      = var.app_repo_existing_url
  ci_app_repo_branch                            = var.app_repo_branch
  ci_pipeline_properties                        = local.ci_pipeline_properties
  cd_enable_change_management_repo              = true
  change_management_existing_url                = var.change_management_existing_url
  cd_deployment_repo_existing_url               = var.app_repo_existing_url
  cd_pipeline_properties                        = local.cd_pipeline_properties
  cc_app_repo_url                               = var.app_repo_existing_url
  cc_app_repo_branch                            = var.app_repo_branch
  cc_pipeline_properties                        = local.cc_pipeline_properties
  enable_cos                                    = true
  cos_endpoint                                  = var.cos_endpoint
  cos_instance_crn                              = var.cos_instance_crn
  cos_bucket_name                               = var.cos_bucket_name
  cos_api_key_secret_crn                        = var.cos_api_key_secret_crn
  worker_id                                     = var.worker_id
}

resource "ibm_cd_toolchain_tool_githubconsolidated" "repository" {
  toolchain_id = module.terraform_devsecops_alm.compliance_ci_toolchain_id
  name         = "global-config"
  initialization {
    type     = "link"
    repo_url = "https://github.ibm.com/one-pipeline/global-compliance-config"
    git_id   = "integrated"
  }
  parameters {
    auth_type = "oauth"
  }
}
