#cloud-config
package_update: true
package_upgrade: true
packages:
  - docker.io
runcmd:
  - |
    set -e
    apt-get update -y
    apt-get install -y docker.io
    systemctl enable --now docker
    MASTER_IP="${master_private_ip}"
    COUNT=${minion_count}
    BASE="/srv/salt-minions"
    mkdir -p "$${BASE}"
    for i in $(seq -w 1 $${COUNT}); do
      ID="minion-$${i}"
      DIR="$${BASE}/$${ID}"
      mkdir -p "$${DIR}"
      cat > "$${DIR}/minion" <<MINION
id: $${ID}
master:
  - ${master_private_ip}
master_type: failover
master_alive_interval: 30
MINION
      if ! docker ps --format '{{.Names}}' | grep -q "^$${ID}$"; then
        docker run -d --name "$${ID}" --network host -v "$${DIR}:/etc/salt" ubuntu:22.04 bash -c "\
          apt-get update && apt-get install -y curl apt-transport-https ca-certificates lsb-release && \
          mkdir -p /etc/apt/keyrings && curl -fsSL https://packages.broadcom.com/artifactory/api/security/keypair/SaltProjectKey/public -o /etc/apt/keyrings/salt-archive-keyring.pgp && \
          curl -fsSL https://github.com/saltstack/salt-install-guide/releases/latest/download/salt.sources -o /etc/apt/sources.list.d/salt.sources && \
          echo 'Package: salt-*\\nPin: version 3006.*\\nPin-Priority: 1001' > /etc/apt/preferences.d/salt-pin && \
          apt-get update && apt-get install -y salt-minion=3006.16 salt-common=3006.16 || apt-get install -y salt-minion salt-common && \
          salt-minion -l info" || true
      fi
    done
    echo "Started ${minion_count} minion containers."
