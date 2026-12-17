# Hero Cloud V1 — Fixed Installer

## Run the fix

Save `Hero-Cloud-V1-FIXED.sh` on the VPS, then run:

```bash
bash Hero-Cloud-V1-FIXED.sh
```

The launcher downloads the current upstream `Hero-Cloud-V1.sh`, patches the dashboard wordmark function, checks Bash syntax, and starts the installer.

## Error addressed

The original `hero_row()` function looked up characters from `Hero-Cloud-V1` in uppercase-only associative arrays. Lowercase letters and the hyphen could trigger:

```text
ref[$ch]: unbound variable
```

The replacement normalizes letters to uppercase, handles spaces and hyphens, and safely handles missing map entries.

## Important limitations

This fixes the reported wordmark error only. A successful `bash -n` check verifies Bash syntax, not every installer menu, external download, service setup, or operating-system interaction. No one can guarantee that no other error will occur without testing every path on a clean supported VPS.

The current upstream script checks Ubuntu 22.04/24.04 and Debian 12/13 on AMD64 and requires root access.

This launcher is not uploaded to GitHub. To use a short raw-GitHub command, the file must first be committed to the repository as `fix-install.sh`.
