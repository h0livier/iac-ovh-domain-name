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
- A valid OVH API service account whith minimum role in policy for the `ovh-eu` endpoint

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