# Tech Fest Website - AWS Automation
Terraform builds the infrastructure, Ansible configures the website.

## Architecture
User -> Application Load Balancer -> 2 Nginx servers (us-east-1a, us-east-1b)

## Design decisions
- VPC 10.0.0.0/16: large enough to grow.
- 2 public subnets (10.0.1.0/24, 10.0.2.0/24) in different AZs for availability.
- No private subnets or NAT Gateway: saves cost for a small temporary site.
- Nginx: lightweight and simple for a static page.
- Files are sent with the Ansible template module so each page shows its hostname.
- AWS ALB: managed, health checks, no extra server to maintain.

## Secrets and cost
- State is in an encrypted, versioned, private S3 bucket with lock file.
- Private key stays in ~/.ssh, tfvars and state are in .gitignore.
- SSH is allowed only from my IP.
- t3.micro instances, Name tags, terraform destroy after the event.

## Extra feature
GitHub Actions runs terraform fmt and validate on every push.

## How to run
Needs: AWS CLI configured, S3 state bucket, SSH key ~/.ssh/techfest,
and terraform/terraform.tfvars containing my_ip = "x.x.x.x/32".

~~~
cd terraform && terraform init && terraform apply
cd ../ansible && bash make_inventory.sh
ansible web -m ping
ansible-playbook playbook.yml
terraform -chdir=../terraform output website_url
terraform -chdir=../terraform destroy
~~~
