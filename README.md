# 🧩 Automated Server Bootstrap & App Deployment

This repository contains an automated infrastructure-as-code solution to bootstrap, secure, and deploy a containerized application to a fresh Ubuntu 24.04 server.

## 🎯 Key Features

- **Automated Provisioning:** Creates a dedicated `sudo` user with SSH key-based authentication.
- **Security Hardening:** Disables root SSH login and installs/configures `fail2ban`.
- **Infrastructure:** Installs the latest stable Docker Engine.
- **Containerized Deployment:** Deploys a Flask-based "Sample Demo App" with automated log rotation.
- **Idempotency:** Designed with Ansible to be run multiple times safely.

---

## 🚀 Getting Started

### 1. Prerequisites
- **Local Machine:** Ansible installed.
- **Target Server:** A fresh Ubuntu 24.04 server (EC2, local VM, or VPS).
- **SSH Key:** You must have an SSH public key at `~/.ssh/id_rsa.pub`.

### 2. Configuration
Update the `ansible/inventory` file with your server's IP and connection details:

```ini
[servers]
<YOUR_SERVER_IP> ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/your-aws-key.pem
```

### 3. Execution
Run the playbook from the project root:

```bash
cd ansible
ansible-playbook playbooks/site.yml
```

---

## 🔍 Verification

### Web Application
Access the sample application in your browser:
`http://<YOUR_SERVER_IP>:5000`

### SSH Access
Verify the new user setup and key-based login:
```bash
ssh -i ~/.ssh/id_rsa deployer@<YOUR_SERVER_IP>
```

### Security
Confirm root login is disabled:
```bash
ssh root@<YOUR_SERVER_IP>  # Should be denied
```

---

## 📦 Project Structure

```text
infra-automation-challenge/
├── ansible/
│   ├── roles/             # Modular roles: common, security, docker, app
│   ├── playbooks/         # site.yml (Main Entry Point)
│   ├── vars/              # main.yml (Configurable variables)
│   └── inventory          # Target server definitions
├── docker/
│   └── app/               # Flask app source and Dockerfile
├── docs/
│   └── decision-log.md    # Architectural choices and reasoning
└── README.md
```

---

## 🛠 Built With
- **Ansible** (Automation & Configuration Management)
- **Docker** (Containerization)
- **Python/Flask** (Sample Application)
- **fail2ban** (Intrusion Prevention)