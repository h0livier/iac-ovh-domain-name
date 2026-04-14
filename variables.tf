variable "zone" {
  description = "OVH DNS zone name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?(?:\\.[a-z0-9](?:[a-z0-9-]*[a-z0-9])?)+$", lower(var.zone)))
    error_message = "zone must be a valid domain name like example.com (without trailing dot)."
  }
}

variable "records" {
  description = "List of subdomains to create"
  type        = list(object({
    subdomain = string
    fieldtype = string
    ttl       = number
    target    = string
  }))

  default = []

  validation {
    condition = alltrue([
      for record in var.records :
      length(trimspace(record.subdomain)) > 0 &&
      contains(["A", "AAAA", "CNAME", "MX", "TXT", "SRV", "NS", "CAA"], upper(record.fieldtype)) &&
      record.ttl >= 60 &&
      length(trimspace(record.target)) > 0
    ])
    error_message = "Each record must have a non-empty subdomain/target, TTL >= 60, and a supported fieldtype (A, AAAA, CNAME, MX, TXT, SRV, NS, CAA)."
  }
}
