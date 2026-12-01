#!/usr/bin/env bash
# Runs the whole PA3 pipeline: build, deploy, configure, check.
#   ./run.sh           run everything
#   ./run.sh destroy   remove everything Terraform created
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
IMAGE="net2008-pa3:1.0"
EVIDENCE="$ROOT/evidence"
mkdir -p "$EVIDENCE"

# 1. Build the image from app/
echo "==> Building $IMAGE"
docker build -t "$IMAGE" "$ROOT/app"

# 2. Terraform: create (or remove) the stack
cd "$ROOT/infra"
terraform init -input=false -no-color

if [[ "${1:-}" == "destroy" ]]; then
  terraform destroy -auto-approve -input=false -no-color
  exit 0
fi

echo "==> Terraform apply"
terraform apply -auto-approve -input=false -no-color 2>&1 | tee "$EVIDENCE/terraform_apply.txt"

STUDENT_ID="$(terraform output -raw student_id_last4)"
REPORT_URL="$(terraform output -raw report_url)"

# The summariser runs once. Make sure it finished with exit code 0.
APP_EXIT="$(docker wait pa3-app)"
if [[ "$APP_EXIT" != "0" ]]; then
  echo "pa3-app failed with exit code $APP_EXIT" >&2
  exit 1
fi

# 3. Ansible, run twice. The second run must change nothing.
echo "==> Ansible"
ansible-galaxy collection install community.docker >/dev/null
EXTRA_VARS="{\"student_id_last4\": \"$STUDENT_ID\"}"
cd "$ROOT/ansible"
ansible-playbook -i inventory.ini site.yml -e "$EXTRA_VARS"
ANSIBLE_NOCOLOR=1 ansible-playbook -i inventory.ini site.yml -e "$EXTRA_VARS" 2>&1 | tee "$EVIDENCE/ansible_run2.txt"

if ! grep -Eq 'changed=0[[:space:]]+unreachable=0[[:space:]]+failed=0' "$EVIDENCE/ansible_run2.txt"; then
  echo "Second Ansible run was not clean (expected changed=0 failed=0)" >&2
  exit 1
fi

# 4. Check the published summaries
echo "==> Checking $REPORT_URL"
curl -fsS "$REPORT_URL/summary.json" -o "$EVIDENCE/summary.json"
python3 "$ROOT/tools/check_report.py" "$REPORT_URL" | tee "$EVIDENCE/check_report.txt"

echo "Done. Open $REPORT_URL"
