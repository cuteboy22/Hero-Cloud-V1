# Hero Cloud V1 --- Easy Installation Guide

This guide is for the `Hero-Cloud-V1.sh` installer in this repository.

> **Important:** This document does not modify the installer script. The
> current script has a known dashboard wordmark issue: `hero_row()`
> looks up lowercase letters and the hyphen in associative arrays that
> only define uppercase letters. Under `set -u`, this can stop the
> installer with an `unbound variable` error. Fix and test the shell
> script itself before treating installation as error-free.

## 1. Supported systems

The installer currently checks for:

-   Ubuntu 22.04 or 24.04
-   Debian 12 or 13
-   64-bit AMD64 / x86_64
-   Root access
-   Working internet connection

Debian 11, ARM64, and other distributions are not accepted by the
current script.

## 2. One-command installation

Log in to your own VPS as `root`, then paste this command:

``` bash
git clone https://github.com/cuteboy22/Hero-Cloud-V1.git && cd Hero-Cloud-V1 && bash Hero-Cloud-V1.sh
```

This downloads the repository, enters its folder, and starts the
installer.

If the folder already exists, update it and run the installer:

``` bash
cd /root/Hero-Cloud-V1 && git pull --ff-only && bash Hero-Cloud-V1.sh
```

Do not run both commands at the same time. Use the first for a fresh
installation and the second for an existing clone.

## 3. Before starting

-   Use a VPS that you own or are authorized to administer.
-   Make sure you have a backup if the VPS already hosts services or
    data.
-   Confirm that the OS and architecture match the supported list above.
-   Keep your SSH session open while the installer runs.
-   Do not paste passwords, API tokens, Discord tokens, or other secrets
    into public chats or GitHub issues.

The installer requires `apt-get`, `dpkg`, `systemctl`, `curl`,
`python3`, `awk`, `grep`, and `sed`. It checks for these commands and
reports a missing dependency.

## 4. Using the dashboard

After the script starts, follow the numbered choices shown on screen.
The current dashboard lists these top-level areas:

-   VPS
-   Panel
-   Wings
-   Toolbox
-   Themes
-   System
-   Container
-   New Module
-   Extras

Not every menu item represents a completed installation feature. Some
options may display `COMING SOON`; do not treat those as working
modules.

The Panel Center contains Minecraft panel and VPS panel menus. Some
listed products are licensed or legacy options and may only show an
information notice rather than install.

## 5. Domain, DNS, and credentials

For panel or Wings setup:

1.  Use a domain you control.
2.  Point the required DNS record to the correct server IP.
3.  Follow the installer's DNS instructions. Some checks require
    DNS-only rather than a proxied Cloudflare record.
4.  Use only the API token permissions needed for the selected task.
5.  Never share Cloudflare tokens, SSH credentials, or panel
    administrator passwords.

## 6. Troubleshooting

### Check the operating system

``` bash
cat /etc/os-release
dpkg --print-architecture
```

### Check Bash syntax before running

``` bash
bash -n Hero-Cloud-V1.sh
```

A successful syntax check does not guarantee that every menu action
works; it only checks Bash syntax.

### Check package-manager state

``` bash
dpkg --audit
apt-get update
```

If the package manager reports an interrupted configuration, review the
output before attempting repairs.

### Check failed services

``` bash
systemctl --failed
journalctl -xe --no-pager
```

For a specific service, use:

``` bash
systemctl status SERVICE_NAME --no-pager
journalctl -u SERVICE_NAME -n 80 --no-pager
```

Replace `SERVICE_NAME` with the actual service name.

### Dashboard error: `ref[$ch]: unbound variable`

This is a bug in the current `hero_row()` wordmark function, not a
missing package. The function's character map does not define every
character in `Hero-Cloud-V1`. Updating this guide alone cannot fix it.
The installer script must be corrected and tested, then committed to the
repository.

### Find the AutoFix log

``` bash
tail -n 100 /var/log/hero-cloud-autofix.log
```

The AutoFix tool may restart detected services and repair selected
application settings. Review its output; it cannot guarantee that every
problem will be repaired.

## 7. Update and uninstall precautions

-   Back up panel databases, configuration files, and server data before
    updates.
-   Read each menu action before confirming it.
-   Do not assume uninstall removes only application files. Check the
    exact prompt and take a full backup first.
-   Test updates on a non-production VPS before using them on a server
    with important data.

## 8. Project files

-   Main installer: `Hero-Cloud-V1.sh`
-   Installation guide: `HOW-TO-INSTALL.md`
-   Repository: https://github.com/cuteboy22/Hero-Cloud-V1

## Important status note

This guide is an installation-documentation update, not a certification
that the installer is error-free. The dashboard wordmark bug identified
above must be fixed in `Hero-Cloud-V1.sh` separately. Test the corrected
script on a fresh supported VPS before using it for production
workloads.
