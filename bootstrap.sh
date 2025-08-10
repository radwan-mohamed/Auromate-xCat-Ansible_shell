#!/bin/bash
set -eux

# Disable SELinux enforcement and set to permissive permanently
setenforce 0
sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config

# Disable and stop firewalld
systemctl disable --now firewalld

# Host entries
echo -e "192.168.188.140 mg.example.com mg\n192.168.188.141 c1.example.com c1\n10.0.0.10 mg-pxe\n10.0.0.11 c1-pxe" >> /etc/hosts

# Install essentials
dnf install -y chrony httpd epel-release wget nano curl
systemctl enable --now chronyd httpd

# Enable CRB & Extras
dnf install -y dnf-plugins-core
dnf config-manager --set-enabled crb || true
dnf config-manager --set-enabled extras || true
dnf config-manager --set-enabled powertools



# Install xCAT 2.17
# Add xCAT core and dependency repos
# Add xCAT core repo
curl -L -o /etc/yum.repos.d/xcat-core.repo https://xcat.org/files/xcat/repos/yum/2.17/xcat-core/xcat-core.repo

# Add xCAT dep repo manually (curl version is broken)
cat <<EOF > /etc/yum.repos.d/xcat-dep.repo
[xcat-dep]
name=xCAT 2.17 Dependencies
baseurl=https://xcat.org/files/xcat/repos/yum/2.17/xcat-dep/rh8/x86_64/
enabled=1
gpgcheck=0
EOF

# Install xCAT with all dependencies
dnf install -y xCAT xCAT-probe xCAT-genesis-scripts-x86_64 xCAT-genesis-base-x86_64


# Enable xCAT services
systemctl enable --now xcatd

# Load xCAT env
# Enable xCAT services
systemctl enable --now xcatd

# Patch the xcat.sh profile script to avoid unbound MANPATH error
sed -i 's|^MANPATH=.*|MANPATH=${MANPATH:-""}:'"$XCATROOT"'/share/man|' /etc/profile.d/xcat.sh

# Load environment
source /etc/profile.d/xcat.sh


# Setup xCAT site
chtab key=installdir site.value=/install
chtab key=master site.value=$(hostname -f)
chtab key=domain site.value=example.com

# Prepare TFTP
# Install TFTP server
dnf install -y tftp-server

# Disable xinetd to avoid port 69 conflict
systemctl disable --now xinetd || true
mv /etc/xinetd.d/tftp /etc/xinetd.d/tftp.bak 2>/dev/null || true
pkill in.tftpd || true

# Ensure TFTP directory exists
mkdir -p /var/lib/tftpboot
chmod 777 /var/lib/tftpboot

# Create systemd override for tftp.socket to bind port 69
mkdir -p /etc/systemd/system/tftp.socket.d
cat <<EOF > /etc/systemd/system/tftp.socket.d/override.conf
[Socket]
ListenDatagram=
ListenDatagram=69
EOF

# Reload systemd and start tftp.socket
systemctl daemon-reexec
systemctl daemon-reload
systemctl enable --now tftp.socket





# Create /install dirs
mkdir -p /install/postscripts /install/osimages

# Clean
dnf clean all
