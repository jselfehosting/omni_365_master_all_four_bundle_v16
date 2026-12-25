locals {
  namespace_18bit_mask = "0x3FFFF"
  namespace_28bit_mask = "0x0FFFFFFF"
  fulcrum_111_sq       = 12321
  tiers                = [365, 173, 117, 81]
  niv_roll_pages       = 4

  network_nodes = {
    node_0_windows_usbweb = {
      role      = "WordPress + USBWebserver v8.6.5"
      host      = var.windows_host_ip
      port      = var.wp_port
      theme     = "omni-365-core"
      stock     = ["twentytwentythree", "twentytwentyfour", "twentytwentyfive"]
      tier      = 365
    }
    node_1_android_termux = {
      role      = "Android Termux Loopback + Kotlin"
      host      = var.android_host_ip
      port      = var.termux_port
      namespace = "com.genesisai"
      tier      = 173
    }
    node_2_gemini_proxy = {
      role      = "GenesisAi Gemini Proxy"
      host      = var.proxy_host_ip
      port      = var.proxy_port
      tier      = 117
    }
    node_3_generative_ai_main = {
      role      = "generative-ai-main / GenesisAi + WWW-Language-Sphere-Tree"
      path      = var.generative_ai_main_dir
      buckets   = ["GenesisAi", "WWW-Language-Sphere-Tree", "scripts", "docs", "dist", "upstream-samples"]
      tier      = 81
    }
  }
}

resource "local_file" "network_topology_manifest" {
  filename = "${path.module}/../out/network_topology_manifest.json"
  content = jsonencode({
    network_name         = var.network_name
    network_cidr         = var.network_cidr
    bulldoze_clean_slate = var.bulldoze_clean_slate
    force_superuser      = var.force_superuser
    namespace_masks = {
      bit18 = local.namespace_18bit_mask
      bit28 = local.namespace_28bit_mask
    }
    fulcrum_111_sq = local.fulcrum_111_sq
    tiers          = local.tiers
    niv_roll_pages = local.niv_roll_pages
    nodes          = local.network_nodes
  })
}

resource "local_file" "hosts_inventory_csv" {
  filename = "${path.module}/../out/terraform_hosts_inventory.csv"
  content = join("\n", [
    "node_id,role,host_or_path,port,tier,bulldoze,force_superuser",
    "node_0_windows_usbweb,WordPress+USBWebserver,${var.windows_host_ip},${var.wp_port},365,${var.bulldoze_clean_slate},${var.force_superuser}",
    "node_1_android_termux,Android_Termux_Kotlin,${var.android_host_ip},${var.termux_port},173,${var.bulldoze_clean_slate},${var.force_superuser}",
    "node_2_gemini_proxy,GenesisAi_Gemini_Proxy,${var.proxy_host_ip},${var.proxy_port},117,${var.bulldoze_clean_slate},${var.force_superuser}",
    "node_3_generative_ai_main,generative-ai-main,${var.generative_ai_main_dir},0,81,${var.bulldoze_clean_slate},${var.force_superuser}"
  ])
}

resource "null_resource" "bulldoze_reprovision_hook" {
  triggers = {
    bulldoze_flag   = tostring(var.bulldoze_clean_slate)
    force_superuser = tostring(var.force_superuser)
    manifest_sha    = sha256(local_file.network_topology_manifest.content)
  }
}
