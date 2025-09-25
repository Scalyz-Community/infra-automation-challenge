#!/usr/bin/env bash
set -euo pipefail

INVENTORY_FILE="ansible/inventory.ini"
PLAYBOOK="ansible/playbooks/site.yml"
Role_user="ansible/playbooks/users.yml"
ANSIBLE_DEFAULTS_FILE="ansible/vars/defaults.yml"

info() { echo "INFO: $*"; }
warn() { echo "WARN: $*" >&2; }
err() { echo "ERROR: $*" >&2; }

trim() { sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' <<<"$*"; }

# Validate public key file
validate_pubkey() {
  local pub="$1"
  if [[ ! -f "$pub" ]]; then err "Fichier introuvable: $pub"; return 1; fi
  if [[ ! -r "$pub" ]]; then err "Fichier non lisible: $pub"; return 2; fi
  if grep -qE 'PRIVATE KEY' "$pub"; then err "Le fichier semble être une clé privée. Fournissez la clé publique."; return 3; fi
  local line
  line=$(head -n1 "$pub" | tr -d '\r')
  if [[ "$line" =~ ^(ssh-(rsa|dss|ed25519)|ecdsa-sha2-nistp(256|384|521))[[:space:]]+[A-Za-z0-9+/=]{20,} ]]; then
    return 0
  else
    err "Format invalide pour une clé publique SSH."
    return 4
  fi
}

# Read YAML simple var: value
get_var_from_defaults() {
  local var="$1"
  grep -E "^[[:space:]]*$var:" "$ANSIBLE_DEFAULTS_FILE" | head -n1 | awk -F: '{print $2}' | xargs
}

write_inventory_with_key() {
  local ip="$1" user="$2" key="$3"
  mkdir -p "$(dirname "$INVENTORY_FILE")"
  cat >"$INVENTORY_FILE" <<EOF
[servers]
${ip} ansible_user=${user} ansible_ssh_private_key_file=${key}
EOF
  chmod 600 "$INVENTORY_FILE"
}

write_inventory_with_pass() {
  local ip="$1" user="$2" pass="$3"
  mkdir -p "$(dirname "$INVENTORY_FILE")"
  cat >"$INVENTORY_FILE" <<EOF
[servers]
${ip} ansible_user=${user} ansible_ssh_pass=${pass}
EOF
  chmod 600 "$INVENTORY_FILE"
}

ssh_test_key() {
  local ip="$1" user="$2" key="$3"
  ssh -o BatchMode=yes -o ConnectTimeout=8 -o StrictHostKeyChecking=no -i "$key" "$user@$ip" 'echo SSH_OK' 2>/dev/null | grep -q 'SSH_OK'
}

ssh_test_pass() {
  local ip="$1" user="$2" pass="$3"
  sshpass -p "$pass" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=8 -o PreferredAuthentications=password -o PubkeyAuthentication=no "$user@$ip" 'echo SSH_OK' 2>/dev/null | grep -q 'SSH_OK'
}

# Run playbook with deploy_ssh_pubkey containing the **content** of the key
run_playbook_with_pubkey_content() {
  local pub="$1"
  local pub_content
  pub_content=$(tr -d '\n' < "$pub")
  info "Running playbook $PLAYBOOK with deploy_ssh_pubkey content"
  ansible-playbook -i "$INVENTORY_FILE" "$PLAYBOOK" --extra-vars "deploy_ssh_pubkey='${pub_content}'"
}

# Disable sudo password remotely using first_user credentials
remote_disable_sudo_password() {
  local ip="$1" user="$2" pass="$3"
  info "Disabling sudo password on remote server for $user"

  local cmd
  cmd="echo '${pass}' | sudo -S bash -c \"printf '%s\n' '${user} ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/99-${user} && chmod 440 /etc/sudoers.d/99-${user} && visudo -c\""
  sshpass -p "$pass" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=8 "${user}@${ip}" "${cmd}"
}



parse_inventory_first_server() {
  local f="$INVENTORY_FILE"
  if [[ ! -f "$f" ]]; then
    err "Fichier d'inventaire introuvable: $f"
    return 1
  fi
  awk '
    BEGIN{found=0}
    /^\s*\[servers\]\s*$/ {found=1; next}
    found && /^[[:space:]]*$/ {next}
    found && /^[[:space:]]*#/ {next}
    found {print; exit}
  ' "$f"
}



parse_inventory_line() {
  local line="$1"
  local ip="" 
  local user=""
  local key="" 
  local pass=""
  ip=$(awk '{print $1}' <<<"$line")
  user=$(awk -F'ansible_user=' '{ if (NF>1) { split($2,a," "); print a[1] } }' <<<"$line" || true)
  key=$(awk -F'ansible_ssh_private_key_file=' '{ if (NF>1) { split($2,a," "); print a[1] }}' <<<"$line" || true)
  pass=$(awk -F'ansible_ssh_pass=' '{ if (NF>1) { split($2,a," "); print a[1] }}' <<<"$line" || true)
  echo "$ip|$user|$key|$pass"
}






# --------- Main ---------
if [[ $# -ne 1 ]]; then
  err "Usage: $0 /path/to/public_key.pub"
  exit 1
fi

PUBKEY_PATH="$1"
PUBKEY_PATH="${PUBKEY_PATH/#\~/$HOME}"
PUBKEY_PATH="$(trim "$PUBKEY_PATH")"

if ! validate_pubkey "$PUBKEY_PATH"; then exit 2; fi
info "Public key validated"




# 2) Parse first inventory line
INV_LINE=$(parse_inventory_first_server) || {
  err "Impossible de lire la première entrée sous [servers] dans $INVENTORY_FILE."
  exit 4
}
info "Ligne d'inventaire trouvée: $INV_LINE"


IFS="|" read -r HOST INV_USER INV_KEY INV_PASS <<< "$(parse_inventory_line "$INV_LINE")"


HOST="$(trim "$HOST")"
INV_USER="$(trim "$INV_USER")"
INV_KEY="$(trim "$INV_KEY")"
INV_PASS="$(trim "$INV_PASS")"

info "Host:$HOST user:$INV_USER key:$INV_KEY pass:$INV_PASS"

# 3) Try inventory credentials
if [[ -n "$INV_KEY" ]]; then
  info "Test connexion SSH (inventaire, clé)..."
  if ssh_test_key "$HOST" "$INV_USER" "$INV_KEY"; then
    info "Connexion OK via inventaire (clé). Lancement playbook."
    run_playbook_with_pubkey_content "$PUBKEY_PATH"
    exit $?
  else
    warn "Échec connexion via inventaire (clé)."
  fi
fi

if [[ -n "$INV_PASS" ]]; then
  info "Test connexion SSH (inventaire, mot de passe)..."
  if ssh_test_pass "$HOST" "$INV_USER" "$INV_PASS"; then
    info "Connexion OK via inventaire (mot de passe). Lancement playbook."
    run_playbook_with_pubkey_content "$PUBKEY_PATH"
    exit $?
  else
    warn "Échec connexion via inventaire (mot de passe)."
  fi
fi

# 4) Fallback: ask for deploy private key and first-connection password
echo
info "Connexion via inventaire échouée. Nous allons tenter d'autres méthodes."








IP_SERVER="$(get_var_from_defaults IP_server)"
FIRST_USER="$(get_var_from_defaults first_user)"
DEPLOY_USER="$(get_var_from_defaults deploy_user)"

if [[ -z "$IP_SERVER" || -z "$FIRST_USER" || -z "$DEPLOY_USER" ]]; then
  err "Impossible de lire IP_server, first_user ou deploy_user depuis $ANSIBLE_DEFAULTS_FILE"
  exit 3
fi

read -rp "Chemin clé privée pour deploy_user (ex: ~/.ssh/id_rsa) : " DEPLOY_PRIV_KEY
DEPLOY_PRIV_KEY="${DEPLOY_PRIV_KEY/#\~/$HOME}"
DEPLOY_PRIV_KEY="$(trim "$DEPLOY_PRIV_KEY")"

read -rsp "Mot de passe de la première connexion pour ${FIRST_USER}@${IP_SERVER} : " FIRST_PASS
echo

# Try deploy_user + key
if [[ -n "$DEPLOY_PRIV_KEY" ]] && ssh_test_key "$IP_SERVER" "$DEPLOY_USER" "$DEPLOY_PRIV_KEY"; then
  info "SSH OK with deploy_user + key"
  write_inventory_with_key "$IP_SERVER" "$DEPLOY_USER" "$DEPLOY_PRIV_KEY"
  run_playbook_with_pubkey_content "$PUBKEY_PATH"
  exit $?
fi

# Else try first_user + password
if ssh_test_pass "$IP_SERVER" "$FIRST_USER" "$FIRST_PASS"; then
  info "SSH OK with first_user + password"
  # Disable sudo password remotely
  remote_disable_sudo_password "$IP_SERVER" "$FIRST_USER" "$FIRST_PASS"
  write_inventory_with_pass "$IP_SERVER" "$FIRST_USER" "$FIRST_PASS"
  pub_content=$(tr -d '\n' < "$PUBKEY_PATH")
  ansible-playbook -i "$INVENTORY_FILE" "$Role_user" --extra-vars "deploy_ssh_pubkey='${pub_content}'"

# After playbook, rewrite inventory for deploy_user
  if [[ -n "$DEPLOY_PRIV_KEY" ]]; then
     write_inventory_with_key "$IP_SERVER" "$DEPLOY_USER" "$DEPLOY_PRIV_KEY"
     run_playbook_with_pubkey_content "$PUBKEY_PATH"
  fi

  rc=$?

  exit $rc
else
  err "Impossible de se connecter au serveur $IP_SERVER, verifier l'adresse IP et le compte user de premiere connexion dans le fichier des variables ansible/vars/defaults.yml"
  exit 4
fi
