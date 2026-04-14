data "ovh_domain_zone" "domain" {
  name = var.zone
}

resource "ovh_domain_zone_record" "records" {
  for_each = { for idx, record in var.records : idx => record }
  zone      = data.ovh_domain_zone.domain.name

  subdomain = each.value.subdomain
  fieldtype = each.value.fieldtype
  ttl       = each.value.ttl
  target    = "${each.value.target}${!endswith(each.value.target, ".") ? "." : ""}"
}