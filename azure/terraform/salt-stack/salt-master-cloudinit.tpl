#cloud-config
package_update: true
package_upgrade: true
packages:
  - curl
  - apt-transport-https
  - ca-certificates
runcmd:
  - |
    set -e
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://packages.broadcom.com/artifactory/api/security/keypair/SaltProjectKey/public -o /etc/apt/keyrings/salt-archive-keyring.pgp
    curl -fsSL https://github.com/saltstack/salt-install-guide/releases/latest/download/salt.sources -o /etc/apt/sources.list.d/salt.sources
    cat > /etc/apt/preferences.d/salt-pin <<'EOF'
    Package: salt-*
    Pin: version 3006.*
    Pin-Priority: 1001
    EOF
    apt-get update -y
    apt-get install -y salt-master=3006.16 salt-common=3006.16 || apt-get install -y salt-master salt-common
    mkdir -p /srv/salt /srv/pillar
    cat > /etc/salt/master <<'EOF'
interface: 0.0.0.0
publish_port: 4505
ret_port: 4506
file_roots:
  base:
    - /srv/salt
pillar_roots:
  base:
    - /srv/pillar
auto_accept: False
EOF
    systemctl enable --now salt-master
