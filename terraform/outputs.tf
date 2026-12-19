output "lb_public_ip" {
  value = module.lb.public_ip
}

output "admin_password" {
  value     = random_password.vm.result
  sensitive = true
}
