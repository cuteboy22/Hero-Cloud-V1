#!/usr/bin/env bash
# Hero Cloud V1 Full Installer - Pterodactyl Panel, Wings and Cloudflare DNS helper
# Hero Cloud V1 build
# Wraps the community pterodactyl-installer; not affiliated with Pterodactyl.
set -Eeuo pipefail

[[ ${EUID:-$(id -u)} -eq 0 ]] || { echo 'Please run as root: sudo bash Hero-Cloud-V1-God.sh'; exit 1; }

RED='\033[0;31m'; GREEN='\033[0;32m'; CYAN='\033[0;36m'; NC='\033[0m'
info(){ echo -e "${CYAN}$*${NC}"; }
ok(){ echo -e "${GREEN}$*${NC}"; }
die(){ echo -e "${RED}ERROR: $*${NC}" >&2; exit 1; }

. /etc/os-release
case "${ID:-}" in
  ubuntu) [[ "${VERSION_ID:-}" == '22.04' || "${VERSION_ID:-}" == '24.04' ]] || die 'Supported OS: Ubuntu 22.04/24.04, Debian 12/13.' ;;
  debian) [[ "${VERSION_ID:-}" == '12' || "${VERSION_ID:-}" == '13' ]] || die 'Supported OS: Ubuntu 22.04/24.04, Debian 12/13.' ;;
  *) die 'Supported OS: Ubuntu 22.04/24.04, Debian 12/13.' ;;
esac
[[ "$(dpkg --print-architecture)" == amd64 ]] || die 'This installer currently supports amd64 only.'

# Dashboard colors and live host metrics (matches the supplied Obsidian layout).
PURPLE='\033[0;35m'; YELLOW='\033[1;33m'; DIM='\033[0;90m'; WHITE='\033[1;37m'; BLUE='\033[0;34m'; BGRED='\033[41;97m'; LILAC='\033[38;5;183m'; HOTPURPLE='\033[38;5;201m'


big_panel_header(){
  local title="$1" subtitle="${2:-}"
  printf '\n%b╔══════════════════════════════════════════════════════════════════════╗%b\n' "$HOTPURPLE" "$NC"
  printf '%b║%b                 %bH E R O   C L O U D   V1%b                 %b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$NC" "$HOTPURPLE" "$NC"
  printf '%b╠══════════════════════════════════════════════════════════════════════╣%b\n' "$HOTPURPLE" "$NC"
  printf '%b║%b  %b%-68.68s%b%b║%b\n' "$HOTPURPLE" "$NC" "$LILAC" "$title" "$NC" "$HOTPURPLE" "$NC"
  [[ -z "$subtitle" ]] || printf '%b║%b  %b%-68.68s%b%b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$subtitle" "$NC" "$HOTPURPLE" "$NC"
  printf '%b╚══════════════════════════════════════════════════════════════════════╝%b\n\n' "$HOTPURPLE" "$NC"
}

human_uptime(){
  local sec days hours mins
  sec="$(cut -d. -f1 /proc/uptime 2>/dev/null || echo 0)"
  days=$((sec/86400)); hours=$(((sec%86400)/3600)); mins=$(((sec%3600)/60))
  if (( days > 0 )); then printf '%s days, %s hours' "$days" "$hours"; else printf '%s hours, %s minutes' "$hours" "$mins"; fi
}
cpu_usage(){
  local a b c d idle total diff
  read -r _ a b c d _ < /proc/stat
  total=$((a+b+c+d)); idle=$d
  sleep 0.15
  read -r _ a b c d _ < /proc/stat
  local total2=$((a+b+c+d)) idle2=$d
  diff=$((total2-total)); (( diff > 0 )) && printf '%s' "$(((diff-(idle2-idle))*100/diff))" || printf '0'
}
ram_usage(){ awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {if(t>0) printf "%d", (t-a)*100/t; else print 0}' /proc/meminfo; }
network_state(){ if curl -4fsS --max-time 3 https://api.ipify.org >/dev/null 2>&1; then printf 'CONNECTED'; else printf 'OFFLINE'; fi; }

dashboard(){
  local host up cpu ram disk net
  host="$(hostname -s 2>/dev/null || hostname)"; up="$(human_uptime)"; cpu="$(cpu_usage)"; ram="$(ram_usage)"; disk="$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')"; net="$(network_state)"
  clear 2>/dev/null || true
  printf '\n  %b▰ VPS: %-16s%b  %b◷ %-22s%b  %b▣ DISK: %s%%%b  %b▣ RAM: %s%%%b\n\n' "$BLUE" "$host" "$NC" "$PURPLE" "$up" "$NC" "$GREEN" "$disk" "$NC" "$CYAN" "$ram" "$NC"

  # Bold compact Hero Cloud wordmark: consistent width for mobile terminals.
  printf '  %b╔════════════════════════════════════════════════════════════════════╗%b\n' "$HOTPURPLE" "$NC"
  printf '  %b║%b              %b██╗  ██╗███████╗██████╗  ██████╗%b                   %b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$NC" "$HOTPURPLE" "$NC"
  printf '  %b║%b              %b██║  ██║██╔════╝██╔══██╗██╔═══██╗%b                  %b║%b\n' "$HOTPURPLE" "$NC" "$BLUE" "$NC" "$HOTPURPLE" "$NC"
  printf '  %b║%b              %b███████║█████╗  ██████╔╝██║   ██║%b                  %b║%b\n' "$HOTPURPLE" "$NC" "$PURPLE" "$NC" "$HOTPURPLE" "$NC"
  printf '  %b║%b              %b██╔══██║██╔══╝  ██╔══██╗██║   ██║%b                  %b║%b\n' "$HOTPURPLE" "$NC" "$YELLOW" "$NC" "$HOTPURPLE" "$NC"
  printf '  %b║%b              %b██║  ██║███████╗██║  ██║╚██████╔╝%b                  %b║%b\n' "$HOTPURPLE" "$NC" "$GREEN" "$NC" "$HOTPURPLE" "$NC"
  printf '  %b╚════════════════════════════════════════════════════════════════════╝%b\n' "$HOTPURPLE" "$NC"
  printf '                    %b✦ H E R O   C L O U D   V 1 ✦%b\n' "$LILAC" "$NC"
  printf '  %b━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━%b\n' "$LILAC" "$NC"

  printf '\n%b● SYSTEM STATUS%b\n' "$LILAC" "$NC"
  printf '  %bCPU Usage: %-4s%%     RAM Usage: %-4s%%     DISK: %-4s%%     Network: %b%b%b\n' "$LILAC" "$cpu" "$ram" "$disk" "$GREEN" "$net" "$NC"
  printf '\n%b▸ DEPLOYMENT & SERVICES%b\n' "$HOTPURPLE" "$NC"
  printf '  %b[1] VPS DEPLOY%b                    %b[5] THEMES (PANEL 2.0+)%b\n' "$LILAC" "$NC" "$LILAC" "$NC"
  printf '  %b[2] PANEL & VPS CENTER%b           %b[6] SYSTEM (COMING SOON)%b\n' "$LILAC" "$NC" "$LILAC" "$NC"
  printf '  %b[3] WINGS & NODE%b                 %b[7] CONTAINER (COMING SOON)%b\n' "$LILAC" "$NC" "$LILAC" "$NC"
  printf '  %b[8] NEW MODULE%b                   %b(COMING SOON)%b\n' "$LILAC" "$NC" "$DIM" "$NC"
  printf '\n%b⚙ MAINTENANCE & TOOLS%b\n' "$HOTPURPLE" "$NC"
  printf '  %b[4] TOOLBOX / TOKEN%b              %b[0] SHUTDOWN%b\n' "$LILAC" "$NC" "$BGRED" "$NC"
  printf '  %b[9] EXTRAS%b                      %b(COMING SOON)%b\n' "$LILAC" "$NC" "$DIM" "$NC"
  printf '\n%b━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━%b\n' "$LILAC" "$NC"
}

panel_menu(){
  while true; do
    clear 2>/dev/null || true
    printf '\n%b╔══════════════════════════════════════════════════════════════╗%b\n' "$HOTPURPLE" "$NC"
    printf '%b║%b                    %bH E R O   C L O U D%b                    %b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                     %bV1 GOD • PANEL CENTER%b                      %b║%b\n' "$HOTPURPLE" "$NC" "$LILAC" "$NC" "$HOTPURPLE" "$NC"
    printf '%b╚══════════════════════════════════════════════════════════════╝%b\n\n' "$HOTPURPLE" "$NC"
    printf '  %b[01]%b  %bMINECRAFT PANEL INSTALL CENTER%b  %b➜%b\n\n' "$CYAN" "$NC" "$GREEN" "$NC" "$LILAC" "$NC"
    printf '  %b[02]%b  %bVPS PANEL INSTALL CENTER%b        %b➜%b\n\n' "$CYAN" "$NC" "$GREEN" "$NC" "$LILAC" "$NC"
    printf '  %b[00]%b  %bBack to Home%b\n\n' "$WHITE" "$NC" "$DIM" "$NC"
    printf '%b━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━%b\n' "$LILAC" "$NC"
    read -r -p '  Select Panel Number: ' sub
    case "$sub" in
      1|01) minecraft_panel_menu ;;
      2|02) vps_panel_menu ;;
      0|00) return 0 ;;
      *) echo 'Invalid option.'; sleep 1 ;;
    esac
  done
}

minecraft_panel_menu(){
  local m
  while true; do
    clear 2>/dev/null || true
    printf '\n%b╔══════════════════════════════════════════════════════════════════════════╗%b\n' "$HOTPURPLE" "$NC"
    printf '%b║%b              %bH E R O   C L O U D  •  M I N E C R A F T%b               %b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                    %bPANEL INSTALL CENTER%b                              %b║%b\n' "$HOTPURPLE" "$NC" "$LILAC" "$NC" "$HOTPURPLE" "$NC"
    printf '%b╚══════════════════════════════════════════════════════════════════════════╝%b\n\n' "$HOTPURPLE" "$NC"
    printf '%b  ┌─ OPEN-SOURCE / SELF-HOSTED ────────────────────────────────────────────┐%b\n' "$LILAC" "$NC"
    printf '  %b[01]%b %-25b %b[06]%b %bMCSManager%b\n' "$CYAN" "$NC" 'Pterodactyl Panel' "$CYAN" "$NC" "$GREEN" "$NC"
    printf '  %b[02]%b %-25b %b[07]%b %bAMP (CubeCoders) — LICENSED%b\n' "$CYAN" "$NC" 'Pelican Panel' "$CYAN" "$NC" "$YELLOW" "$NC"
    printf '  %b[03]%b %-25b %b[08]%b %bMulticraft — LICENSED%b\n' "$CYAN" "$NC" 'PufferPanel' "$CYAN" "$NC" "$YELLOW" "$NC"
    printf '  %b[04]%b %-25b %b[09]%b %bMineOS — LEGACY%b\n' "$CYAN" "$NC" 'Crafty Controller' "$CYAN" "$NC" "$DIM" "$NC"
    printf '  %b[05]%b %-25b %b[10]%b %bMcMyAdmin — LEGACY%b\n' "$CYAN" "$NC" 'FeatherPanel' "$CYAN" "$NC" "$DIM" "$NC"
    printf '%b  └──────────────────────────────────────────────────────────────────────┘%b\n\n' "$LILAC" "$NC"
    printf '  %b[00]%b  %bBack to Panel Center%b\n\n' "$WHITE" "$NC" "$DIM" "$NC"
    printf '%b━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━%b\n' "$LILAC" "$NC"
    read -r -p '  Select Minecraft Panel Number: ' m
    case "$m" in
      1|01) pterodactyl_manager ;;
      2|02) pelican_manager ;;
      3|03) pufferpanel_manager ;;
      4|04) crafty_manager ;;
      5|05) featherpanel_manager ;;
      6|06) mcsm_manager ;;
      7|07) licensed_panel_notice 'AMP (CubeCoders)' 'https://cubecoders.com/AMP' ;;
      8|08) licensed_panel_notice 'Multicraft' 'https://www.multicraft.org/site/docs/install' ;;
      9|09) legacy_panel_notice 'MineOS' 'This is a legacy project; no maintained, verified installer is bundled.' 'https://github.com/hexparrot/mineos-node' ;;
      10) legacy_panel_notice 'McMyAdmin' 'This is a legacy/discontinued option; no maintained, verified installer is bundled.' 'https://www.mcmyadmin.com/' ;;
      0|00) return 0 ;;
      *) echo 'Invalid option.'; sleep 1 ;;
    esac
  done
}

licensed_panel_notice(){
  local title="$1" url="$2"
  coming_soon "$title — LICENSED INSTALL FLOW (OFFICIAL LICENSE REQUIRED)"
  printf 'Official information: %s\n' "$url"
  read -r -p 'Press Enter to return...' _
}
legacy_panel_notice(){
  local title="$1" message="$2" url="$3"
  coming_soon "$title — LEGACY INSTALLER"
  printf '%s\n' "$message" "Project information: $url"
  read -r -p 'Press Enter to return...' _
}

manager_action(){
  local title="$1" install_fn="$2" update_fn="$3" uninstall_fn="$4" status_fn="$5" action
  while true; do
    clear 2>/dev/null || true
    printf '\n%b╔══════════════════════════════════════════════════════════════════════╗%b\n' "$HOTPURPLE" "$NC"
    printf '%b║%b  %b%-68.68s%b%b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$title" "$NC" "$HOTPURPLE" "$NC"
    printf '%b╠══════════════════════════════════════════════════════════════════════╣%b\n' "$HOTPURPLE" "$NC"
    printf '%b║%b                                                                      %b║%b\n' "$HOTPURPLE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b       %b[1]  INSTALL%b                                                 %b║%b\n' "$HOTPURPLE" "$NC" "$GREEN" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                                                                      %b║%b\n' "$HOTPURPLE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b       %b[2]  UPDATE%b                                                  %b║%b\n' "$HOTPURPLE" "$NC" "$CYAN" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                                                                      %b║%b\n' "$HOTPURPLE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b       %b[3]  UNINSTALL%b                                               %b║%b\n' "$HOTPURPLE" "$NC" "$RED" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                                                                      %b║%b\n' "$HOTPURPLE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b       %b[4]  STATUS / CHECK%b                                          %b║%b\n' "$HOTPURPLE" "$NC" "$YELLOW" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                                                                      %b║%b\n' "$HOTPURPLE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b       %b[0]  BACK%b                                                    %b║%b\n' "$HOTPURPLE" "$NC" "$WHITE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b║%b                                                                      %b║%b\n' "$HOTPURPLE" "$NC" "$HOTPURPLE" "$NC"
    printf '%b╚══════════════════════════════════════════════════════════════════════╝%b\n\n' "$HOTPURPLE" "$NC"
    read -r -p '  CHOOSE ACTION: ' action
    case "$action" in
      1) if "$install_fn"; then :; else echo 'Install action failed; returning to manager.'; fi ;;
      2) if "$update_fn"; then :; else echo 'Update action failed; returning to manager.'; fi ;;
      3) if "$uninstall_fn"; then :; else echo 'Uninstall action failed; returning to manager.'; fi ;;
      4) if "$status_fn"; then :; else echo 'Status check reported an issue.'; fi ;;
      0) return 0 ;;
      *) echo 'Invalid option.'; sleep 1 ;;
    esac
    read -r -p 'Press Enter to return...' _
  done
}

pterodactyl_manager(){
  manager_action 'PTERODACTYL' pterodactyl_install pterodactyl_update pterodactyl_uninstall pterodactyl_status
}
pterodactyl_install(){ install_upstream 0; }
pterodactyl_update(){
  local panel='/var/www/pterodactyl'
  [[ -f "$panel/artisan" && -d "$panel/.git" ]] || { echo 'Pterodactyl source install or artisan file not found; refusing an unsafe update.'; return 1; }
  command -v composer >/dev/null 2>&1 || { echo 'Composer is required for the panel update.'; return 1; }
  command -v php >/dev/null 2>&1 || { echo 'PHP is required for the panel update.'; return 1; }
  echo 'This updates Pterodactyl panel code and runs database migrations. Back up the database first.'
  read -r -p 'Continue with panel update? [Y/N]: ' confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo 'Cancelled.'; return 0; }
  cd "$panel" || return 1
  php artisan down || true
  local rc=0
  git fetch --all --tags && git pull --ff-only && \
    composer install --no-dev --optimize-autoloader --no-interaction && \
    php artisan migrate --seed --force && \
    php artisan view:clear && php artisan config:clear && php artisan cache:clear && \
    { [[ ! -f package.json ]] || { command -v yarn >/dev/null 2>&1 && yarn install --production=false --frozen-lockfile && yarn build:production; }; } || rc=$?
  if (( rc == 0 )); then
    php artisan up || rc=$?
  else
    php artisan up || true
  fi
  if (( rc == 0 )); then
    systemctl restart pteroq 2>/dev/null || true
    ok 'Pterodactyl panel update completed.'
  else
    echo "Pterodactyl update failed (exit $rc). Maintenance mode was asked to exit; inspect the output before retrying."
  fi
  return "$rc"
}
pterodactyl_uninstall(){
  local panel='/var/www/pterodactyl'
  [[ -d "$panel" ]] || { echo 'Pterodactyl panel files not found.'; return 1; }
  echo 'WARNING: this permanently deletes /var/www/pterodactyl and the Pterodactyl queue service.'
  echo 'The database, database user, Wings, server files and shared Nginx/PHP packages are NOT deleted.'
  read -r -p 'Delete the Pterodactyl panel files now? [Y/N]: ' confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo 'Cancelled. Nothing was removed.'; return 0; }
  systemctl disable --now pteroq 2>/dev/null || true
  rm -f /etc/systemd/system/pteroq.service
  systemctl daemon-reload
  rm -rf -- "$panel"
  ok 'Pterodactyl panel files and pteroq service removed. Database and Wings were preserved.'
}

pterodactyl_status(){
  if [[ -f /var/www/pterodactyl/artisan ]]; then
    echo 'Panel files: FOUND'
    systemctl --no-pager --full status nginx php*-fpm pteroq 2>/dev/null | sed -n '1,35p' || true
  else echo 'Pterodactyl Panel: NOT FOUND'; fi
}

pelican_manager(){ manager_action 'PELICAN PANEL' pelican_install pelican_update pelican_uninstall pelican_status; }
pelican_install(){
  command -v docker >/dev/null 2>&1 || echo 'Pelican official installer can install Docker if required.'
  if [[ -d /opt/pelican ]]; then echo 'Pelican directory already exists. Choose Update instead.'; return 1; fi
  echo 'Official Pelican installer will be downloaded and reviewed before execution.'
  local tmp
  tmp="$(mktemp)"
  if ! curl -fsSL https://pelican.dev/install.sh -o "$tmp"; then rm -f "$tmp"; echo 'Download failed.'; return 1; fi
  bash "$tmp" --interactive
  local rc=$?
  rm -f "$tmp"
  return "$rc"
}
pelican_update(){
  if [[ ! -x /opt/pelican/deploy.sh ]]; then echo 'Pelican deploy script not found at /opt/pelican/deploy.sh.'; return 1; fi
  /opt/pelican/deploy.sh
}
pelican_uninstall(){
  [[ -d /opt/pelican ]] || { echo 'Pelican installation not found.'; return 1; }
  echo 'WARNING: this removes the Pelican Docker stack and its deployment directory. Back up /opt/pelican/pelican.env and database data first.'
  read -r -p 'Uninstall Pelican and move its deployment/data directory to backup? [Y/N]: ' confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo 'Cancelled.'; return 0; }
  docker stack rm pelican 2>/dev/null || true
  sleep 3
  local backup="/root/hero-cloud-backups/pelican-$(date +%Y%m%d-%H%M%S)"
  install -d -m 0700 "$(dirname "$backup")"
  mv /opt/pelican "$backup"
  echo "Stack removed. Deployment/data directory preserved at: $backup"
}
pelican_status(){
  if [[ -d /opt/pelican ]]; then
    docker stack services pelican 2>/dev/null || true
    echo 'Deployment directory: /opt/pelican'
  else echo 'Pelican Panel: NOT FOUND'; fi
}

pufferpanel_manager(){ manager_action 'PUFFERPANEL' pufferpanel_install pufferpanel_update pufferpanel_uninstall pufferpanel_status; }
pufferpanel_install(){
  . /etc/os-release
  case "${ID:-}:${VERSION_ID:-}" in
    ubuntu:22.04|ubuntu:24.04|debian:11) ;;
    *) echo "PufferPanel docs list Ubuntu 22.04/24.04 and Debian 10/11 as supported. This host is ${PRETTY_NAME:-unknown}; stopping rather than forcing an unsupported install."; return 1 ;;
  esac
  apt-get update
  apt-get install -y curl gnupg apt-transport-https ca-certificates
  install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://packagecloud.io/pufferpanel/pufferpanel/gpgkey | gpg --dearmor --yes -o /etc/apt/keyrings/pufferpanel.gpg
  cat > /etc/apt/sources.list.d/pufferpanel.sources <<'EOF'
X-Repolib-Name: PufferPanel
Types: deb
URIs: https://packagecloud.io/pufferpanel/pufferpanel/any/
Suites: any
Components: main
Signed-By: /etc/apt/keyrings/pufferpanel.gpg
EOF
  apt-get update
  apt-get install -y pufferpanel
  systemctl enable --now pufferpanel
  echo
  echo 'Create the first administrator account now:'
  pufferpanel user add
  echo 'PufferPanel should be available on port 8080. Configure HTTPS/reverse proxy before production use.'
}
pufferpanel_update(){
  command -v pufferpanel >/dev/null 2>&1 || { echo 'PufferPanel is not installed.'; return 1; }
  apt-get update && apt-get install --only-upgrade -y pufferpanel
  systemctl restart pufferpanel
}
pufferpanel_uninstall(){
  dpkg -s pufferpanel >/dev/null 2>&1 || { echo 'PufferPanel is not installed.'; return 1; }
  echo 'This removes the PufferPanel package. Configuration and server data directories are preserved.'
  read -r -p 'Uninstall PufferPanel package? [Y/N]: ' confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || { echo 'Cancelled.'; return 0; }
  systemctl disable --now pufferpanel 2>/dev/null || true
  apt-get purge -y pufferpanel
  echo 'PufferPanel package removed. /etc/pufferpanel and /var/lib/pufferpanel were preserved.'
}
pufferpanel_status(){
  if dpkg -s pufferpanel >/dev/null 2>&1; then systemctl --no-pager --full status pufferpanel || true; else echo 'PufferPanel: NOT INSTALLED'; fi
}

crafty_manager(){ manager_action 'CRAFTY CONTROLLER' crafty_install crafty_update crafty_uninstall crafty_status; }
crafty_install(){
  command -v git >/dev/null 2>&1 || { apt-get update && apt-get install -y git; }
  if [[ -d /var/opt/minecraft/crafty ]]; then echo 'Crafty directory already exists. Choose Update instead.'; return 1; fi
  local tmp
  tmp="$(mktemp -d)"
  git clone --depth 1 https://gitlab.com/crafty-controller/crafty-installer-4.0.git "$tmp/crafty-installer-4.0" || { rm -rf "$tmp"; return 1; }
  (cd "$tmp/crafty-installer-4.0" && bash ./install_crafty.sh)
  local rc=$?
  rm -rf "$tmp"
  return "$rc"
}
crafty_update(){
  [[ -x /var/opt/minecraft/crafty/update_crafty.sh ]] || { echo 'Crafty updater not found. Is Crafty installed with the official installer?'; return 1; }
  systemctl stop crafty 2>/dev/null || true
  runuser -u crafty -- /var/opt/minecraft/crafty/update_crafty.sh
  systemctl start crafty 2>/dev/null || true
}
crafty_uninstall(){
  [[ -d /var/opt/minecraft/crafty ]] || { echo 'Crafty directory no
