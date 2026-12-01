# net2008-pa3

Turns an access log into a JSON and XML summary, published on a web page.

Docker builds and runs the summariser (app/). Terraform creates the network, volume and containers (infra/).
Ansible configures nginx in the report container (ansible/). tools/check_report.py verifies the result.

## Install
Docker, Terraform 1.5+, Ansible, Python 3, curl, git.

## Run
    ./run.sh           # build, deploy, configure, check
    ./run.sh destroy   # remove everything

Open http://localhost:8800 (student ID digits are set in infra/terraform.tfvars).
