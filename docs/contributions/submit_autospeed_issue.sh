#!/usr/bin/env bash
# AutoSpeed çift sigmoid issue'sunu kendi GitHub hesabınla açar.
# Gerekenler: GitHub CLI (`brew install gh`) ve `gh auth login` ile giriş.
# Çalıştırma (repo kökünden):  bash docs/contributions/submit_autospeed_issue.sh
set -euo pipefail
cd "$(dirname "$0")"
REPO="autowarefoundation/autoware.privately-owned-vehicles"
TITLE="AutoSpeed: sigmoid applied twice to class scores in post-processing (effective threshold is 0.405, not 0.6)"

gh auth status >/dev/null 2>&1 || { echo "Önce giriş yap: gh auth login"; exit 1; }

echo "Aynı konuda açık issue var mı bakılıyor..."
gh search issues "sigmoid" --repo "$REPO" --state open --limit 10 || true
gh search issues "AutoSpeed threshold" --repo "$REPO" --state open --limit 10 || true
echo
read -r -p "Yukarıda aynı konuda bir issue yoksa göndereyim mi? [e/H] " ok
[[ "$ok" == "e" || "$ok" == "E" ]] || { echo "Gönderilmedi."; exit 0; }

url=$(gh issue create --repo "$REPO" --title "$TITLE" --body-file autospeed-issue-body.md)
echo "Gönderildi: $url"
echo "Bu linki Medium 5. yazıdaki 'proje ekibine sormayı planlıyorum' cümlesine ekle."
