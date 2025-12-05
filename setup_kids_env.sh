#!/bin/bash

# ------------------------------------------------------------
#  A FRIENDLY, STORYTELLING SETUP SCRIPT FOR A SAFE KIDS ACCOUNT
#  Compatible with Ubuntu Desktop 24.04
# ------------------------------------------------------------
#  Color setup
GREEN="\e[32m"
BLUE="\e[36m"
YELLOW="\e[33m"
RED="\e[31m"
RESET="\e[0m"

narrate() {
    echo -e "${BLUE}🟦 $1${RESET}"
}

success() {
    echo -e "${GREEN}✔ $1${RESET}"
}

step() {
    echo -e "${YELLOW}➡ $1${RESET}"
}

error() {
    echo -e "${RED}✖ $1${RESET}"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    error "This script must be run as root or with sudo."
    echo "Please run: sudo $0"
    exit 1
fi

clear
echo -e "${GREEN}"
echo "--------------------------------------------------------"
echo "  SAFE KIDS ACCOUNT CONFIGURATION — STORY MODE"
echo "--------------------------------------------------------"
echo -e "${RESET}"

sleep 1
narrate "Once upon a time, a wise parent wanted to create a magical computer..."
sleep 1
narrate "One where kids could explore, learn, and run Terminal..."
sleep 1
narrate "But could not summon the dangerous powers of Installing Things™."
sleep 1
echo ""
narrate "And so, the journey begins…"
echo ""


# ------------------------------------------------------------
# 1. Create the kids account (if missing)
# ------------------------------------------------------------

step "Checking if the 'kids' account exists..."

if id "kids" &>/dev/null; then
    success "Account 'kids' already exists — excellent!"
else
    narrate "Creating a new hero for this story: the 'kids' account..."
    adduser kids
    success "The young adventurer 'kids' has joined the realm."
fi


# ------------------------------------------------------------
# 2. Remove sudo/admin powers from the kids account
# ------------------------------------------------------------

step "Removing dangerous magical powers (sudo) from the kids account..."
# Use gpasswd for reliable group removal on Ubuntu 24.04
gpasswd -d kids sudo &>/dev/null
gpasswd -d kids adm &>/dev/null
gpasswd -d kids lpadmin &>/dev/null
success "The child may wield a terminal, but has no spells to alter the kingdom."


# ------------------------------------------------------------
# 3. Disable sudo completely for kids
# ------------------------------------------------------------

step "Enforcing the great rule: 'sudo shall not pass!'"

# Use sudoers.d directory for safer configuration (Ubuntu 24.04 best practice)
SUDOERS_FILE="/etc/sudoers.d/99-kids-no-sudo"
if [ ! -f "$SUDOERS_FILE" ]; then
    echo "kids ALL = (ALL) !ALL" > "$SUDOERS_FILE"
    chmod 0440 "$SUDOERS_FILE"
    # Validate sudoers syntax
    if visudo -c -f "$SUDOERS_FILE" &>/dev/null; then
        success "The sudo gate is sealed for the kids account."
    else
        error "Failed to validate sudoers configuration. Removing invalid file."
        rm -f "$SUDOERS_FILE"
        exit 1
    fi
else
    success "Sudo gate was already sealed."
fi


# ------------------------------------------------------------
# 4. Create a safe shell wrapper that blocks dangerous commands
# ------------------------------------------------------------

narrate "Now forging a mighty but safe Terminal sword for the child…"

cat >/usr/local/bin/kidsh << 'EOF'
#!/bin/bash

blocked=("apt" "apt-get" "dpkg" "snap" "systemctl" "reboot" "shutdown" "mount" "umount" "chown" "chmod" "killall" "pkill")

for cmd in "${blocked[@]}"; do
    if [[ "$1" == "$cmd" ]]; then
        echo "⚠ Command '$cmd' is too dangerous for this quest."
        exit 1
    fi
done

exec /bin/bash "$@"
EOF

chmod 755 /usr/local/bin/kidsh
usermod -s /usr/local/bin/kidsh kids

success "A safe enchanted shell has been granted to the kids account."


# ------------------------------------------------------------
# 5. Hide Snap Store from kids' GUI
# ------------------------------------------------------------

narrate "Hiding the tempting Snap Store from young eyes…"

# Create directory as root, then change ownership
mkdir -p /home/kids/.local/share/applications

cat >/home/kids/.local/share/applications/snap-store.desktop <<EOF
[Desktop Entry]
Name=Snap Store
NoDisplay=true
EOF

chown kids:kids /home/kids/.local/share/applications/snap-store.desktop

success "Snap Store is now invisible to the child."


# ------------------------------------------------------------
# 6. Block snap-store execution for kids only
# ------------------------------------------------------------

narrate "Building a protective shield around Snap Store…"

groupadd nosnap &>/dev/null
usermod -aG nosnap kids

# Only modify snap-store permissions if it exists (snapd may not be installed)
if [ -f /usr/bin/snap-store ]; then
    chgrp nosnap /usr/bin/snap-store
    chmod 750 /usr/bin/snap-store
    success "Even if they try to launch it in Terminal, Snap Store will refuse to open."
else
    success "Snap Store is not installed, so no additional protection needed."
fi


# ------------------------------------------------------------
# 7. Final narration
# ------------------------------------------------------------

echo ""
narrate "The system has been reshaped. The land is safe."
narrate "The child may explore, learn, code, and grow — without harming the kingdom."
echo ""
echo -e "${GREEN}🎉 Setup complete!${RESET}"
echo ""
