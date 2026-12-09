##############################################################################
# Outputs
##############################################################################

output "ci_toolchain_url" {
  description = "CI Toolchain URL:"
  value       = try(module.terraform_devsecops_alm.compliance_ci_toolchain_url, "")
}

output "cd_toolchain_url" {
  description = "CD Toolchain URL:"
  value       = try(module.terraform_devsecops_alm.compliance_cd_toolchain_url, "")
}

output "cc_toolchain_url" {
  description = "CC Toolchain URL:"
  value       = try(module.terraform_devsecops_alm.compliance_cc_toolchain_url, "")
}

#############################################################################
