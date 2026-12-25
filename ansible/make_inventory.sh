#!/bin/bash
cd "$(dirname "$0")"
{
  echo "[web]"
  i=1
  for ip in $(terraform -chdir=../terraform output -json server_public_ips | python3 -c 'import json,sys; print(*json.load(sys.stdin))'); do
    echo "web$i ansible_host=$ip"
    i=$((i+1))
  done
  echo
  echo "[web:vars]"
  echo "ansible_user=ubuntu"
  echo "ansible_ssh_private_key_file=~/.ssh/techfest"
} > inventory.ini
cat inventory.ini
