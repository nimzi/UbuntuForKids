# UbuntuForKids

A friendly setup script that creates a safe, restricted user account for children on Ubuntu Desktop 24.04. Kids can explore the terminal and learn programming, but cannot install software or make system changes.

## Features

- ✅ Creates a restricted "kids" user account
- ✅ Removes all sudo/admin privileges
- ✅ Blocks dangerous commands (apt, systemctl, reboot, etc.)
- ✅ Hides and blocks Snap Store access
- ✅ Safe shell wrapper that prevents system modifications
- ✅ Friendly storytelling interface with colored output

## Requirements

- Ubuntu Desktop 24.04 (or compatible)
- Root/sudo access
- Bash shell

## Installation

1. Clone or download this repository:
   ```bash
   git clone https://github.com/yourusername/UbuntuForKids.git
   cd UbuntuForKids
   ```

2. Make the script executable:
   ```bash
   chmod +x setup_kids_env.sh
   ```

3. Run the script with sudo:
   ```bash
   sudo ./setup_kids_env.sh
   ```

4. Follow the interactive prompts to create the "kids" account (if it doesn't exist).

## What It Does

The script performs the following security configurations:

1. **Creates/verifies the "kids" account** - Sets up a new user if needed
2. **Removes admin groups** - Removes user from `sudo`, `adm`, and `lpadmin` groups
3. **Blocks sudo access** - Adds a sudoers rule to completely deny sudo privileges
4. **Creates restricted shell** - Installs a custom shell wrapper (`kidsh`) that blocks dangerous commands
5. **Hides Snap Store** - Removes Snap Store from the application menu
6. **Blocks Snap Store execution** - Uses group permissions to prevent running snap-store

## Blocked Commands

The restricted shell blocks the following commands:
- Package managers: `apt`, `apt-get`, `dpkg`, `snap`
- System control: `systemctl`, `reboot`, `shutdown`
- File system: `mount`, `umount`, `chown`, `chmod`
- Process control: `killall`, `pkill`

## Security Notes

- The script must be run as root/sudo
- The "kids" account will have a restricted shell that prevents dangerous commands
- Sudo access is completely disabled via `/etc/sudoers.d/`
- Snap Store is hidden and blocked from execution
- This is a basic security measure - additional parental controls may be needed

## Uninstallation

To remove the restrictions:

1. Change the kids account shell back to bash:
   ```bash
   sudo usermod -s /bin/bash kids
   ```

2. Remove the sudoers rule:
   ```bash
   sudo rm /etc/sudoers.d/99-kids-no-sudo
   ```

3. Remove the custom shell:
   ```bash
   sudo rm /usr/local/bin/kidsh
   ```

4. Remove Snap Store restrictions (if needed):
   ```bash
   sudo chmod 755 /usr/bin/snap-store
   sudo rm /home/kids/.local/share/applications/snap-store.desktop
   ```

## License

This project is provided as-is for educational purposes.

## Contributing

Contributions, issues, and feature requests are welcome!

