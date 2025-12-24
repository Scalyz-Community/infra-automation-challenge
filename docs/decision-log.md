# Architectural Decision Log

## 1. Automation Tool: Ansible
**Decision:** We selected **Ansible** as the primary automation tool.
**Reasoning:**
*   **Agentless:** No software needs to be installed on the target server, simplifying bootstrapping.
*   **Idempotency:** Native modules ensure we can run the playbook multiple times safely.
*   **Inventory Management:** Easy to switch between local testing and cloud deployment by just changing the inventory file.

## 2. Code Structure: Modular Roles
**Decision:** We organized the Ansible code into four distinct roles (`common`, `security`, `docker`, `app`).
**Reasoning:**
*   **Separation of Concerns:** Each role handles a specific domain (e.g., security vs. app logic).
*   **Reusability:** The `common` and `security` roles can be reused for other server types (e.g., database servers) without modification.
*   **Maintainability:** Smaller, focused task files are easier to debug than a monolithic playbook.

## 3. Application Stack: Python Flask with Docker
**Decision:** We used a lightweight **Python Flask** application containerized with **Docker**.
**Reasoning:**
*   **Portability:** Docker ensures the app runs consistently across all environments.
*   **Security:** We explicitly configured a non-root user (`appuser`) inside the container to minimize the attack surface.
*   **Simplicity:** Flask allows for a single-file application that is easy to demonstrate and test (`/` route showing hostname).

## 4. Security Hardening
**Decision:** Implemented a dedicated `security` role with `fail2ban` and SSH hardening.
**Reasoning:**
*   **Root Access:** Disabling `PermitRootLogin` forces the use of a traceable user account.
*   **Intrusion Prevention:** `fail2ban` automatically protects against brute-force SSH attacks.
*   **Defense in Depth:** We combine host-level security (fail2ban) with container-level security (non-root user).

## 5. Log Rotation Strategy
**Decision:** Configured Docker's native `json-file` logging driver with `max-size` and `max-file` limits.
**Reasoning:**
*   **Efficiency:** Docker manages rotation automatically without needing external cron jobs or `logrotate` configs.
*   **Reliability:** Prevents disk exhaustion from runaway application logs.
