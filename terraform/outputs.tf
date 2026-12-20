# outputs.tf - valores exibidos ao final do apply (e consultáveis com `terraform output`).

# IP público do LB: é o endereço para testar no navegador (http://<ip>).
output "lb_public_ip" {
  value = module.lb.public_ip
}

# sensitive = true: o Terraform oculta o valor no console. Ver com `terraform output admin_password`.
output "admin_password" {
  value     = random_password.vm.result
  sensitive = true
}
