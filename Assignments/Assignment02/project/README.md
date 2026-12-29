# Assignment 02: Multi-Tier Web Stack (Terraform + Nginx)

## Architecture
```mermaid
flowchart TD
  C[Client] -->|HTTPS 443| I[Internet Gateway] --> N[Nginx proxy]
  N -->|HTTP 80| W1[web-1 primary]
  N -->|HTTP 80| W2[web-2 primary]
  N -->|HTTP 80| W3[web-3 backup]
```

## Prerequisites
Ubuntu server, Terraform, AWS CLI, AWS lab account (ap-southeast-1), SSH key ~/.ssh/id_ed25519.

## Deploy
`cp terraform.tfvars.example terraform.tfvars`, then `terraform init`, `plan -out=assignment02.tfplan`, `apply assignment02.tfplan`.

## Networking
The VPC is in root main.tf. Its ID and default route table ID go to the networking module, which creates the public subnet and Internet Gateway and adds 0.0.0.0/0 to the VPC main route table. The subnet uses that table.

## Modules
| Module | Inputs | Outputs |
|---|---|---|
| networking | vpc_id, default_route_table_id, subnet CIDR, AZ, env_prefix | vpc_id, subnet_id, igw_id, route_table_id |
| security | vpc_id, env_prefix, my_ip | nginx_sg_id, backend_sg_id |
| webserver | name, type, AMI, AZ, subnet, SG, key path, script, suffix, tags | instance_id, public_ip, private_ip |

## Security groups
- Nginx: 22 from my IP; 80 and 443 from anywhere.
- Backends: 22 from my IP; 80 from the Nginx SG only.

## Backend configuration
Put the three private IPs in the upstream block of /etc/nginx/nginx.conf (web-3 marked backup), then `sudo nginx -t && sudo systemctl restart nginx`.

## Tests
Load balancing (/backend-check), cache MISS/HIT, failover, TLS, redirect, error pages, HTTP 429, scripts/health-check.sh.

## Logs
/var/log/nginx/access.log, /var/log/nginx/error.log, /var/log/cloud-init-output.log, ~/backend-health.log

## Troubleshooting
- 502: check upstream IPs, backend security group and httpd.
- No cache HIT: repeat the exact same URL.

## Limitations
The backup test shows web-3 serves traffic when both primaries are down. One proxy in one AZ is still a single point of failure.
