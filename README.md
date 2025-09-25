# Design by MBETSI KWEGNA Didier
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
- ✅ Automated deployment script to simplify SSH configuration and playbook execution

---

## 📂 Repository Structure

.
├── ansible
│   ├── inventory.ini
│   ├── playbooks
│   │   └── site.yml
│   ├── roles
│   │   ├── app
│   │   │   └── tasks
│   │   │       └── main.yml
│   │   ├── docker
│   │   │   ├── handlers
│   │   │   │   └── main.yml
│   │   │   ├── tasks
│   │   │   │   └── main.yml
│   │   │   └── templates
│   │   │       └── daemon.json.j2
│   │   ├── fail2ban
│   │   │   ├── handlers
│   │   │   │   └── main.yml
│   │   │   ├── tasks
│   │   │   │   └── main.yml
│   │   │   └── templates
│   │   │       └── jail.local.j2
│   │   ├── ssh
│   │   │   ├── handlers
│   │   │   │   └── main.yml
│   │   │   ├── tasks
│   │   │   │   └── main.yml
│   │   │   └── templates
│   │   │       └── sshd_config.j2
│   │   └── users
│   │       └── tasks
│   │           └── main.yml
│   └── vars
│       └── defaults.yml
├── ansible.cfg
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── docker
│   └── app
│       ├── app.py
│       └── Dockerfile
├── docs
│   └── decision-log.md
├── LICENSE
├── README.md
├── scripts
│   └── deploy_ansible.sh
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
  - `sshpass` (required for first-time password-based SSH)

- Target machines:
  - Fresh Ubuntu 24.04
  - Accessible via SSH with a user that has `sudo` privileges

---

## 🔑 SSH Keys
1. Generate a key pair on your control machine:
   ```bash
   ssh-keygen -t rsa

    Use the public key file path as input to the deployment script.

🚀 Usage
New Automated Script

A helper script has been added to simplify deployment:
scripts/deploy_ansible.sh

    Run the script with one argument: the path to your public key (to be configured on the remote server).

    Example:

    ./scripts/deploy_ansible.sh ~/.ssh/id_rsa.pub

Script Behavior

    The script first tries to run the playbook using the credentials in ansible/inventory.ini.

    If the connection fails:

        It will ask for:

            The password of the first connection user (defined in ansible/vars/defaults.yml as first_user)

            The private key corresponding to the given public key (for the deploy_user)

        It rewrites ansible/inventory.ini accordingly.

        Then re-runs the playbook automatically.

    The public key content is passed dynamically to Ansible via the variable deploy_ssh_pubkey.

This avoids manual edits to the inventory and ensures a smooth first deployment.
⚙️ Configuration Variables

All configurable variables are centralized in ansible/vars/defaults.yml.

Important variables include:

    IP_server: target server IP address

    first_user: first connection user (initial login)

    deploy_user: dedicated non-root deployment user

    deploy_ssh_pubkey: automatically set at runtime by the script (no need to edit manually)
