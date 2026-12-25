variable "network_name" {
  type        = string
  default     = "omni-365-genesis-net"
  description = "Unified Omni 365 / GenesisAI local network identifier"
}

variable "network_cidr" {
  type        = string
  default     = "127.0.0.0/8"
  description = "Localhost or LAN CIDR for multi-node provisioning (e.g. 192.168.1.0/24)"
}

variable "windows_host_ip" {
  type        = string
  default     = "127.0.0.1"
  description = "Windows USBWebserver WordPress host IP (override for LAN, e.g. 192.168.1.10)"
}

variable "android_host_ip" {
  type        = string
  default     = "127.0.0.143"
  description = "Android Termux / Kotlin host IP (override for LAN, e.g. 192.168.1.143)"
}

variable "proxy_host_ip" {
  type        = string
  default     = "127.0.0.1"
  description = "GenesisAi Gemini Proxy host IP (override for LAN)"
}

variable "wp_port" {
  type        = number
  default     = 8080
  description = "USBWebserver WordPress HTTP port"
}

variable "termux_port" {
  type        = number
  default     = 8089
  description = "Android Termux HTTP loopback/LAN port"
}

variable "proxy_port" {
  type        = number
  default     = 8787
  description = "Gemini AI local HTTPS-tunnel proxy port"
}

variable "bulldoze_clean_slate" {
  type        = bool
  default     = true
  description = "Force clean-slate teardown/reprovision of stale state and lockfiles"
}

variable "force_superuser" {
  type        = bool
  default     = true
  description = "Require elevated Administrator (Windows) or root/sudo/tsu (Linux/Termux)"
}

variable "generative_ai_main_dir" {
  type        = string
  default     = "../generative-ai-main"
  description = "Path to local generative-ai-main / generate-ai-main tree"
}
