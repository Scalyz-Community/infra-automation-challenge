
#Design by MBETSI KWEGNA Didier
# Infra Automation Challenge – Ansible

## 📌 Project Overview
This project automates the provisioning and deployment of a sample containerized application on fresh **Ubuntu 24.04** servers.  
It addresses the need for faster, consistent, and error-free deployments across multiple environments.

The automation flow is **idempotent** — you can run it multiple times without breaking or duplicating resources.

---

## ✨ Features
- ✅ Dedicated non-root user with sudo privileges and SSH key-based login  
- ✅ Root SSH login disabled  
- ✅ Security hardening with **fail2ban**  
- ✅ Latest stable **Docker** installed and configured  
- ✅ Deploys a sample **containerized Flask app**  
- ✅ Docker log rotation enabled (`max-size`, `max-file`)  
- ✅ Safe re-runs (idempotency ensured)  

## 📂 Repository Structure

.
├── ansible
│   ├── inventory.ini
│   ├── playbooks
│   │   └── site.yml
│   ├── roles
│   │   ├── app
│   │   │   └── tasks
│   │   │       └── main.yml
│   │   ├── docker
│   │   │   ├── handlers
│   │   │   │   └── main.yml
│   │   │   ├── tasks
│   │   │   │   └── main.yml
│   │   │   └── templates
│   │   │       └── daemon.json.j2
│   │   ├── fail2ban
│   │   │   ├── handlers
│   │   │   │   └── main.yml
│   │   │   ├── tasks
│   │   │   │   └── main.yml
│   │   │   └── templates
│   │   │       └── jail.local.j2
│   │   ├── ssh
│   │   │   ├── handlers
│   │   │   │   └── main.yml
│   │   │   ├── tasks
│   │   │   │   └── main.yml
│   │   │   └── templates
│   │   │       └── sshd_config.j2
│   │   └── users
│   │       └── tasks
│   │           └── main.yml
│   └── vars
│       └── defaults.yml
├── ansible.cfg
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── docker
│   └── app
│       ├── app.py
│       └── Dockerfile
├── docs
│   └── decision-log.md
├── LICENSE
├── README.md
├── scripts
├── SECURITY.md
└── SUPPORT.md


---

## ⚙️ Prerequisites
- Control machine:
  - Ubuntu/Debian or macOS
  - Python 3.10+
  - [Ansible](https://docs.ansible.com/) `>= 2.14`
  - Community collection for Docker:
    ```bash
    ansible-galaxy collection install community.docker
    pip install docker
    ```

- Target machines:
  - Fresh Ubuntu 24.04
  - Accessible via SSH with a user that has `sudo` privileges 

---

## 🔑 SSH Keys
1. Generate a key pair on your control machine:
   ```bash
   ssh-keygen -t rsa
2. Provide the public key when running the playbook (see below)

🚀 Usage
1. Configure inventory

Edit ansible/inventory.ini:

[webservers]
server1 ansible_host=1.2.3.4 ansible_user=ubuntu ansible_private_key_file=~/.ssh/mykey.pem

2. Run the playbook

# Load your public key dynamically to avoid hardcoding
PUBKEY=$(cat ~/.ssh/id_rsa.pub)

ansible-playbook ansible/playbooks/site.yml -i ansible/inventory.ini  --extra-vars "deploy_ssh_pubkey='${PUBKEY}'"

3. Verify deployment

Run this command:

curl http://server:port 

Expected output:

{"message":"Hello from sample-app","status":"ok"}


⚙️ Configuration Variables

All configurable variables are centralized in ansible/vars/defaults.yml.

Override at runtime with --extra-vars if needed.
