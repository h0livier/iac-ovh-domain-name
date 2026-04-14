# OVH Domain Name Terraform

This project manages DNS records in an OVH DNS zone with Terraform.

## What It Does

The configuration:

- reads an existing OVH DNS zone
- creates one `ovh_domain_zone_record` resource per entry in `records`
- validates the zone name and basic record input before apply

## Project Files

- `main.tf`: reads the DNS zone and creates records
- `variables.tf`: input variables and validation rules

## Requirements

- Terraform installed
- An OVH account with access to the target DNS zone
- A valid OVH API service account with minimum role in policy for the `ovh-eu` endpoint

## Provider Configuration

The module uses the [`ovh/ovh`](https://registry.terraform.io/providers/ovh/ovh/latest/docs) provider. Configure it in a `versions.tf` or `provider.tf` file:

```hcl
terraform {
  required_providers {
    ovh = {
      source = "ovh/ovh"
    }
  }
}

provider "ovh" {
  endpoint      = "ovh-eu"           # or "ovh-ca", "ovh-us" depending on your region
  client_id     = var.ovh_client_id
  client_secret = var.ovh_client_secret
}
```

Credentials can be passed via variables or environment variables to avoid hardcoding secrets:

| Environment variable      | Description                        |
|---------------------------|------------------------------------|
| `OVH_ENDPOINT`            | API endpoint (`ovh-eu`, `ovh-ca`…) |
| `OVH_CLIENT_ID`           | OAuth2 application client ID       |
| `OVH_CLIENT_SECRET`       | OAuth2 application client secret   |

```bash
export OVH_ENDPOINT="ovh-eu"
export OVH_CLIENT_ID="<your-client-id>"
export OVH_CLIENT_SECRET="<your-client-secret>"
```

Create an API service account in the [OVHcloud control panel](https://www.ovhcloud.com/en/identity-security/service-accounts/) and assign it at minimum read/write access to the `/domain/zone/*` API path.

## Example Configuration

Example `prod.tfvars`:

```hcl
zone = "example.com"

records = [
  {
    subdomain = "app"
    fieldtype = "CNAME"
    ttl       = 3600
    target    = "target.example.com"
  },
  {
    subdomain = "www"
    fieldtype = "CNAME"
    ttl       = 3600
    target    = "app.example.com"
  }
]
```

## Commands

Initialize the project:

```bash
terraform init
```

Preview changes:

```bash
terraform plan -var-file="prod.tfvars"
```

Apply changes:

```bash
terraform apply -var-file="prod.tfvars"
```

## Record Format

Each item in `records` must contain:

- `subdomain`: DNS label to create
- `fieldtype`: one of `A`, `AAAA`, `CNAME`, `MX`, `TXT`, `SRV`, `NS`, `CAA`
- `ttl`: must be `>= 60`
- `target`: destination value

For CNAME targets, the configuration currently appends a trailing dot automatically in `main.tf`.

## Validation

The project validates:

- `zone` is a valid domain name without a trailing dot
- each record has a non-empty `subdomain`
- each record has a supported `fieldtype`
- each record has `ttl >= 60`
- each record has a non-empty `target`

## Troubleshooting

If OVH returns `This service does not exist`:

- verify the DNS zone exists in the OVH account
- verify the account/API client has access to the zone
- verify the endpoint matches the account region
- run `terraform plan -var-file="prod.tfvars"` to confirm the zone lookup succeeds