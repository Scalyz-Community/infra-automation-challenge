#Design by MBETSI KWEGNA Didier

# Decision Log – Infra Automation Challenge

This document records key technical decisions made during the design and implementation of the automation project, and the rationale behind them.

---

## 1. Automation Tool: **Ansible**
- **Decision**: Use Ansible instead of Bash-only scripts or Terraform.
- **Rationale**:
  - Idempotency is built-in → ensures safe re-runs.
  - Large ecosystem (roles, modules, collections).
  - Simpler to use for provisioning + configuration in one tool.
  - YAML-based, easy to read and extend for team members.
- **Alternatives considered**: Bash scripts (less maintainable, no idempotency); Terraform (better for infra provisioning, less for config management).

---

## 2. Operating System: **Ubuntu 24.04 LTS**
- **Decision**: Target fresh Ubuntu 24.04 servers.
- **Rationale**:
  - Long-term support and widely used in cloud providers.
  - Modern package base (Docker supported, up-to-date security).
  - Matches client requirement.
- **Alternatives considered**: Debian 12, Ubuntu 22.04 → rejected to stay aligned with latest LTS release.

---

## 3. User Management
- **Decision**: Create a dedicated deployment user with sudo privileges and SSH key-only access.
- **Rationale**:
  - Follows best practice: no direct root login.
  - Supports secure, auditable access.
  - SSH keys more secure than passwords.
- **Alternatives considered**: Allow root login via password (less secure, rejected).

---

## 4. Security Hardening
- **Decision**: Disable root SSH login, disable password authentication, and install **fail2ban**.
- **Rationale**:
  - Protect against brute-force attacks and unauthorized access.
  - Enforce principle of least privilege.
- **Alternatives considered**: Only rely on cloud-provider firewalls → rejected because additional host-level defense adds resilience.

---

## 5. Container Runtime: **Docker**
- **Decision**: Use Docker (latest stable) for containerization.
- **Rationale**:
  - Widely adopted and supported on Ubuntu.
  - Large community and ecosystem for sample apps.
  - Easy to integrate with Ansible (`community.docker` collection).
- **Alternatives considered**: Podman, containerd → both valid but less universally supported in this context.

---

## 6. Logging & Maintenance
- **Decision**: Configure Docker log rotation (`json-file` driver with size and file limits).
- **Rationale**:
  - Prevent disk space exhaustion from uncontrolled logs.
  - Simple, lightweight solution using Docker’s built-in features.
- **Alternatives considered**: Centralized logging stack (ELK, Loki) → overkill for a small lab.

---

## 7. Sample Application
- **Decision**: Package a minimal **Flask app** inside a Docker container.
- **Rationale**:
  - Demonstrates containerized deployment clearly.
  - Small footprint, easy to test with `curl`.
- **Alternatives considered**: Static HTML app with Nginx → valid, but Flask better illustrates a “real app” scenario.

---

## 8. Configuration Management
- **Decision**: Store all configurable values in one file: `ansible/vars/defaults.yml`.
- **Rationale**:
  - Centralized configuration → avoids hardcoding environment-specific values.
  - Makes overrides easy with `--extra-vars`.
- **Alternatives considered**: Multiple scattered vars files → harder to maintain.

---

## 9. Repository Structure
- **Decision**: Follow a clear layered structure (`ansible/roles/`, `docker/app/`, `tests/`).
- **Rationale**:
  - Improves readability and separation of concerns.
  - Roles reusable across projects.
  - Aligns with Ansible best practices.
- **Alternatives considered**: Flat playbook structure → rejected for scalability reasons.

---

## 10. Testing
- **Decision**: Use Ansible `ping` module + curl script (`tests/validate.sh`) for functional testing.
- **Rationale**:
  - Lightweight verification without external dependencies.
  - Ensures automation produces a working server + app.
- **Alternatives considered**: Full Molecule test suite → valuable for production, but too heavy for lab scope.

---

## 11. Idempotency
- **Decision**: Ensure all tasks use Ansible modules (`user`, `authorized_key`, `apt`, `template`, `docker_container`).
- **Rationale**:
  - Running playbooks multiple times will not break or duplicate state.
  - Aligns with infrastructure-as-code best practices.
- **Alternatives considered**: Shell commands in `command`/`shell` modules → less idempotent, rejected.

---

## 12. Secrets Management
- **Decision**: Do not hardcode SSH keys or secrets in repo; pass via `--extra-vars` or environment.
- **Rationale**:
  - Avoids leaking sensitive info in version control.
  - Keeps repo portable and shareable.
- **Alternatives considered**: Commit a default key → insecure, rejected.
