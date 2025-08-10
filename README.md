# Automate-xCat-Ansible_shell
both ways using ansible and sheel script in boot strap for the Mangment node and setting xCat 




---


# Ansible Bootstrap Project for xCAT Management Node

This project provisions a management node (e.g., `mg1`) with all required services for **xCAT** and PXE boot infrastructure.  
It uses **Ansible roles** for modular configuration.

---

## 📂 Project Structure

```

ansible/
├── inventory/
│   └── hosts.ini                 
├── playbooks/
│   ├── mainplaybook.yml           # Main playbook entry point
│   └── roles/
│       ├── system\_base/           # OS & basic system setup
│       │   ├── tasks/
│       │   │   └── main.yml
│       │   ├── files/
│       │   └── templates/
│       │
│       ├── xcat\_setup/            # xCAT installation & config
│       │   ├── tasks/
│       │   │   └── main.yml
│       │   ├── files/
│       │   └── templates/
│       │
│       └── tftp\_fix/              # TFTP socket override & service start
│           ├── tasks/
│           │   └── main.yml
│           ├── files/
│           │   └── override.conf  # systemd override for tftp.socket
│           └── templates/
└── Vagrantfile                    # VM definition (mg1)

```

---

## 🛠 Roles Overview

### **1. `system_base`**
- Set SELinux to permissive  
- Disable `firewalld`  
- Add static host entries (`/etc/hosts`)  
- Install required packages (`chrony`, `httpd`, `tftp-server`, etc.)  
- Enable repositories (`extras`, `powertools`, `crb` if available)  
- Clean DNF cache  

### **2. `xcat_setup`**
- Add xCAT repositories (core + dependencies)  
- Install xCAT and related packages  
- Start and enable `xcatd`  
- Patch environment variables  
- Configure xCAT site parameters  

### **3. `tftp_fix`**
- Disable `xinetd` and kill old TFTP processes  
- Ensure TFTP directories exist and are writable  
- Apply `override.conf` for `tftp.socket`  
- Reload systemd and start TFTP socket  
- Create `/install` directories  

---

## ▶ Running the Playbook

### 1. SSH into the VM (if using Vagrant)
```bash
vagrant ssh mg1
````

### 2. Go to the project directory (safe location, not world-writable)

```bash
cd /opt/ansible   # or /home/vagrant/ansible if mounted there
```

### 3. Run the playbook

```bash
ansible-playbook -i inventory/hosts.ini playbooks/mainplaybook.yml
```

If you want to **dry-run** (check what would happen without changes):

```bash
ansible-playbook -i inventory/hosts.ini playbooks/mainplaybook.yml --check
```

---

## 🚀 Using the `bootstrap.sh` Script

The `bootstrap.sh` script can be used to automatically:

* Install Ansible and dependencies
* Copy project files to a safe directory
* Run the playbook

**Example `bootstrap.sh`**

```bash
#!/bin/bash
set -eux

# Install Ansible and basic tools
sudo dnf install -y epel-release
sudo dnf install -y ansible git vim

# Ensure working directory exists in /home/vagrant
WORKDIR="/home/vagrant/ansible_run"
sudo rm -rf "$WORKDIR"
mkdir -p "$WORKDIR"
sudo cp -a /opt/ansible/. "$WORKDIR"
sudo chown -R vagrant:vagrant "$WORKDIR"

# Move into working directory
cd "$WORKDIR"

# Run the playbook
ansible-playbook -i inventory/hosts.ini playbooks/mainplaybook.yml
```

**Usage:**

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

---

## ✅ Verifying the Setup

### 1. Test Ansible connection

```bash
ansible -i inventory/hosts.ini mg -m ping
```

Expected:

```
localhost | SUCCESS => { "changed": false, "ping": "pong" }
```

### 2. Check services

```bash
systemctl status chronyd
systemctl status httpd
systemctl status xcatd
systemctl status tftp.socket
```

All should be `active (running)`.

### 3. Confirm TFTP is listening

```bash
ss -uap | grep :69
```

### 4. Check xCAT configuration

```bash
lsdef -v               # Lists node definitions
tabdump site           # Shows site-wide settings
```

---

## 📌 Notes

* On **Rocky 8**, the `crb` repo does not exist — only `extras` and `powertools` will be enabled.
* Avoid running from a **world-writable** directory (like `/opt/ansible` on some mounts) — Ansible will ignore `ansible.cfg` there.
* Handlers (like `Restart tftp.socket`) are stored in `handlers/main.yml` inside each role if used.

---

## 🔄 Common Commands

```bash
# Check inventory structure
ansible-inventory -i inventory/hosts.ini --graph

# Limit run to a single role
ansible-playbook -i inventory/hosts.ini playbooks/mainplaybook.yml --tags "system_base"

# Verbose output
ansible-playbook -i inventory/hosts.ini playbooks/mainplaybook.yml -vv
```

---

© 2025 — Ansible xCAT Bootstrap Project

