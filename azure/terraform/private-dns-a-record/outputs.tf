output "fqdn" {
  value = (
    length(var.record_name) == 0 || var.record_name == "@" ?
      var.zone_name :
      "${var.record_name}.${var.zone_name}"
  )
  description = "Fully qualified domain name created/managed by this configuration."
}

output "record_type" {
  value = var.lb_ip != "" ? "A" : (var.lb_hostname != "" ? "CNAME" : "none")
}

output "lb_ip_used" {
  value = var.lb_ip
  description = "LB IP used for A record (if provided)."
}

output "lb_hostname_used" {
  value = var.lb_hostname
  description = "LB hostname used for CNAME (if provided)."
}
