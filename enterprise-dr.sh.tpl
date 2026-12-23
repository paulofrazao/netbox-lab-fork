#!/bin/bash

set -xeuo pipefail

cd /root

# use a cached installer from s3 if there is one -- the direct download can crawl on some
# cloudflare edges. set installer_bucket to keep the cache across destroys. the bundle embeds the
# license and a release, so to pick up a new one delete s3://<bucket>/netbox-enterprise.tgz first
if ! aws s3 cp "s3://${installer_bucket}/netbox-enterprise.tgz" netbox-enterprise.tgz --only-show-errors; then
  # note: the channel segment in the url is ignored, only the server-side setting matters
  curl -f "https://app.enterprise.netboxlabs.com/embedded/netbox-enterprise/ignored" -H "Authorization: ${enterprise_license_id}" -o netbox-enterprise.tgz -s
  # cache it for the next build; best effort
  aws s3 cp netbox-enterprise.tgz "s3://${installer_bucket}/netbox-enterprise.tgz" --only-show-errors || true
fi

tar zxvf netbox-enterprise.tgz

# hidden --s3-* flags skip the store prompts; the backup-pick and add-nodes prompts
# ignore --yes and can't be piped, so restore stays a hands-on run
cat << 'EOF' > restore.sh
#!/bin/bash
set -euo pipefail
cd /root
./netbox-enterprise restore \
  --s3-endpoint https://s3.${region}.amazonaws.com \
  --s3-region ${region} \
  --s3-bucket ${bucket} \
  --s3-prefix nbe-backups \
  --s3-access-key-id ${access_key_id} \
  --s3-secret-access-key ${secret_access_key} \
  --yes
EOF

chmod +x restore.sh

echo 'echo "run /root/restore.sh to restore the latest backup"' >> /root/.bash_profile
