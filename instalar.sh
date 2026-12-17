#!/usr/bin/env bash
# instalar.sh: prepara la máquina para AIOS. Lo lee y lo ejecuta el Claude del compañero (ver INSTALAR.md).
# Idempotente: cada paso comprueba si ya está y dice `ya estaba: …`. No pide datos ni contraseñas.
# Sale con 1 si un paso falla y con 2 si solo falta el servidor de Orca (el resto queda hecho).
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

REPO="goldenigh1423/aios-instalar"
AIOS_BASE="https://github.com/${REPO}/releases/latest/download"
AIOS_TAR="aios-x86_64-linux.tar.gz"

# Servidor de Orca (orca-ide). Por defecto, la última release de stablyai/orca para esta arquitectura.
# Para fijar versión: ORCA_SERVER_URL=https://github.com/stablyai/orca/releases/download/v1.4.313/orca-server-linux-x64.tar.gz
# Si se exporta vacía (ORCA_SERVER_URL=""), este paso se omite y el script sale con 2.
ORCA_RELEASES="https://github.com/stablyai/orca/releases/latest/download"

PAQUETES=(git jq curl ca-certificates)

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

falta_orca=0
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

ya() { echo "ya estaba: $1"; }
hecho() { echo "instalado: $1"; }
error() { echo "error: $1" >&2; exit 1; }

# 0. Requisitos: Linux con systemd y root o sudo sin contraseña.
requisitos() {
  [ "$(uname -s)" = "Linux" ] || error "AIOS solo se instala en Linux"
  [ -d /run/systemd/system ] || error "hace falta systemd (no se ve /run/systemd/system)"
  if [ -n "$SUDO" ]; then
    command -v sudo >/dev/null 2>&1 || error "hace falta ser root o tener sudo"
    sudo -n true 2>/dev/null || error "sudo pide contraseña: ejecuta esto como root o con sudo sin contraseña"
  fi
  echo "ok: Linux con systemd y permisos de administrador"
}

# 1. Paquetes base con apt.
paquetes() {
  local faltan=() p
  for p in "${PAQUETES[@]}"; do
    dpkg -s "$p" >/dev/null 2>&1 || faltan+=("$p")
  done
  if [ "${#faltan[@]}" -eq 0 ]; then
    ya "paquetes base (${PAQUETES[*]})"
    return 0
  fi
  command -v apt-get >/dev/null 2>&1 || error "no hay apt-get: este instalador solo sabe usar apt (Ubuntu o Debian). Faltan: ${faltan[*]}"
  $SUDO apt-get update -qq
  $SUDO apt-get install -y -qq "${faltan[@]}"
  hecho "paquetes: ${faltan[*]}"
}

# 2. Tailscale con su instalador oficial.
tailscale_paso() {
  if command -v tailscale >/dev/null 2>&1; then
    ya "tailscale"
    return 0
  fi
  curl -fsSL https://tailscale.com/install.sh | $SUDO sh
  command -v tailscale >/dev/null 2>&1 || error "tailscale no quedó instalado"
  hecho "tailscale"
}

# 3. GitHub CLI desde el repo apt oficial.
gh_paso() {
  if command -v gh >/dev/null 2>&1; then
    ya "gh"
    return 0
  fi
  $SUDO mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | $SUDO tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  $SUDO chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | $SUDO tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  $SUDO apt-get update -qq
  $SUDO apt-get install -y -qq gh
  hecho "gh"
}

# 4. Binario aios del último Release, verificado con su sha256.
aios_paso() {
  [ "$(uname -m)" = "x86_64" ] || error "el binario aios solo existe para x86_64 (esta máquina es $(uname -m))"
  local dir="$tmp/aios"
  mkdir -p "$dir/x"
  curl -fsSL -o "$dir/$AIOS_TAR" "$AIOS_BASE/$AIOS_TAR"
  curl -fsSL -o "$dir/$AIOS_TAR.sha256" "$AIOS_BASE/$AIOS_TAR.sha256"
  if ! (cd "$dir" && sha256sum -c --quiet "$AIOS_TAR.sha256"); then
    error "el sha256 de $AIOS_TAR no cuadra: no se instala nada"
  fi
  tar -xzf "$dir/$AIOS_TAR" -C "$dir/x" aios
  [ -f "$dir/x/aios" ] || error "el paquete de aios no trae el archivo aios"
  if [ -f /usr/local/bin/aios ] && cmp -s "$dir/x/aios" /usr/local/bin/aios; then
    ya "/usr/local/bin/aios (misma versión)"
    return 0
  fi
  $SUDO install -m 0755 "$dir/x/aios" /usr/local/bin/aios
  hecho "/usr/local/bin/aios"
}

# 5. Servidor de Orca (orca-ide): descarga, verifica la suma y enlaza el binario.
orca_paso() {
  if command -v orca-ide >/dev/null 2>&1 || [ -x /usr/local/bin/orca-ide ]; then
    ya "orca-ide"
    return 0
  fi
  local arch
  case "$(uname -m)" in
    x86_64) arch="x64" ;;
    aarch64) arch="arm64" ;;
    *) error "no hay servidor Orca para $(uname -m)" ;;
  esac
  local url="${ORCA_SERVER_URL-$ORCA_RELEASES/orca-server-linux-$arch.tar.gz}"
  if [ -z "$url" ]; then
    echo "falta: el servidor Orca (orca-ide) no está instalado y ORCA_SERVER_URL está vacía: paso pendiente" >&2
    falta_orca=1
    return 0
  fi
  local nombre="${url##*/}"
  local dir="$tmp/orca"
  mkdir -p "$dir/x"
  curl -fsSL -o "$dir/$nombre" "$url"
  curl -fsSL -o "$dir/sumas.txt" "${url%/*}/orca-server-sha256sums.txt"
  local esperado real
  esperado="$(awk -v n="$nombre" '$2 == n || $2 == "*" n {print $1}' "$dir/sumas.txt")"
  [ -n "$esperado" ] || error "$nombre no aparece en las sumas de Orca: no se instala"
  real="$(sha256sum "$dir/$nombre" | awk '{print $1}')"
  [ "$real" = "$esperado" ] || error "la suma de $nombre no cuadra: no se instala"
  tar xzf "$dir/$nombre" --strip-components=1 -C "$dir/x"
  [ -x "$dir/x/bin/orca-ide" ] || error "en el paquete de Orca no está bin/orca-ide"
  $SUDO rm -rf /opt/orca-server
  $SUDO mv "$dir/x" /opt/orca-server
  $SUDO ln -sfn /opt/orca-server/bin/orca-ide /usr/local/bin/orca-ide
  hecho "orca-ide en /opt/orca-server (enlace /usr/local/bin/orca-ide)"
}

requisitos
paquetes
tailscale_paso
gh_paso
aios_paso
orca_paso

if [ "$falta_orca" -eq 1 ]; then
  echo "pendiente: falta el servidor Orca. Lo demás está listo; para. Vuelve a ejecutar cuando haya una URL." >&2
  exit 2
fi
echo "listo: paquetes, tailscale, gh, aios y orca-ide."
