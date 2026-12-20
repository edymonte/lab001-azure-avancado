# outputs.tf - values shown at the end of apply (and readable with `terraform output`).

# Public IP of the LB: the address to test in the browser (http://<ip>).
output "lb_public_ip" {
  value = module.lb.public_ip
}

# sensitive = true: Terraform hides the value in the console. Read it with `terraform output admin_password`.
output "admin_password" {
  value     = random_password.vm.result
  sensitive = true
}
