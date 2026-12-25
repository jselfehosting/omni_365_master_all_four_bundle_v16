output "network_name" {
  value = var.network_name
}

output "network_cidr" {
  value = var.network_cidr
}

output "windows_endpoint" {
  value = "${var.windows_host_ip}:${var.wp_port}"
}

output "android_endpoint" {
  value = "${var.android_host_ip}:${var.termux_port}"
}

output "proxy_endpoint" {
  value = "${var.proxy_host_ip}:${var.proxy_port}"
}

output "manifest_path" {
  value = local_file.network_topology_manifest.filename
}

output "inventory_csv_path" {
  value = local_file.hosts_inventory_csv.filename
}

output "bulldoze_mode" {
  value = var.bulldoze_clean_slate
}

output "superuser_enforced" {
  value = var.force_superuser
}
