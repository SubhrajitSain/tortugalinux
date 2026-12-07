lang en_US.UTF-8
keyboard us
network --bootproto=dhcp --hostname=tortuga --onboot=on
timezone UTC
selinux --enforcing
firewall --enabled --service=mdns
services --enabled=NetworkManager,ModemManager,bluetooth,cups
xconfig --startxonboot
rootpw --lock
shutdown

bootloader --location=mbr
zerombr
clearpart --all --initlabel
part / --size=12288 --fstype="ext4"

url --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-45&arch=$basearch
repo --name="fedora" --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=fedora-45&arch=$basearch
repo --name="updates" --mirrorlist=https://mirrors.fedoraproject.org/mirrorlist?repo=updates-released-f45&arch=$basearch

%packages
@core
@standard
@hardware-support
@base-x
@kde-desktop-environment
@fonts
@networkmanager-submodules
sddm
plasma-workspace
plasma-desktop
anaconda
anaconda-live
dracut-live
livesys-scripts
kernel
kernel-modules
kernel-modules-extra
grub2-efi-x64
grub2-efi-x64-cdboot
grub2-pc-modules
shim-x64
efibootmgr
firefox
fastfetch
htop
btop
curl
wget
unzip
p7zip
p7zip-plugins
nano
flatpak
plymouth-plugin-script
%end

%post --nochroot
mkdir -p "$INSTALL_ROOT/tmp/tortuga-repo"
cp -r /workspace/branding "$INSTALL_ROOT/tmp/tortuga-repo/"
cp -r /workspace/config "$INSTALL_ROOT/tmp/tortuga-repo/"
cp -r /workspace/installer "$INSTALL_ROOT/tmp/tortuga-repo/" 2>/dev/null || true
cp /workspace/material-theme.json "$INSTALL_ROOT/tmp/tortuga-repo/" 2>/dev/null || true
%end

%post
REPO="/tmp/tortuga-repo"

# Live CD configuration
cat << 'EOF' > /etc/sysconfig/livesys
livesys_session="plasma"
EOF
systemctl enable livesys.service livesys-late.service || true

# Set hostname to tortuga (computer name + network name)
echo "tortuga" > /etc/hostname

cat << 'EOF' > /etc/hosts
127.0.0.1   localhost localhost.localdomain tortuga tortuga.localdomain
::1         localhost localhost.localdomain tortuga tortuga.localdomain
EOF

if command -v hostnamectl >/dev/null 2>&1; then
  hostnamectl set-hostname tortuga || true
fi

systemctl enable avahi-daemon.service systemd-resolved.service 2>/dev/null || true

# 1. Identity (/etc/os-release & /etc/issue)
cp "$REPO/branding/os-release" /etc/os-release
cp "$REPO/branding/issue" /etc/issue
sed -i 's/TortugaLinux/TortugaLinux (Min)/g' /etc/issue

# 2. Logos & Shared Branding Assets
mkdir -p /usr/share/pixmaps /usr/share/icons/hicolor/scalable/apps /usr/share/tortugalinux/branding /etc/xdg
cp "$REPO/branding/tortugalinux.png" /usr/share/pixmaps/tortugalinux.png
cp "$REPO/branding/product-logo.png" /usr/share/pixmaps/tortugalinux-logo.png
cp "$REPO/branding/tortugalinux.svg" /usr/share/icons/hicolor/scalable/apps/tortugalinux.svg
cp "$REPO/branding/sidebar-bg.png" /usr/share/tortugalinux/branding/sidebar-bg.png
cp "$REPO/branding/topbar-bg.png" /usr/share/tortugalinux/branding/topbar-bg.png
cp "$REPO/material-theme.json" /usr/share/tortugalinux/branding/ 2>/dev/null || true

cat << 'EOF' > /etc/xdg/kcm-about-distrorc
[General]
LogoPath=/usr/share/pixmaps/tortugalinux-logo.png
Website=https://github.com/SubhrajitSain/tortugalinux
Variant=Min
EOF

# 3. Default Wallpaper (Min)
WP_DIR="/usr/share/wallpapers/TortugaLinux/contents/images"
mkdir -p "$WP_DIR"
cat << 'EOF' > /usr/share/wallpapers/TortugaLinux/metadata.json
{
  "KPlugin": {
    "Id": "TortugaLinux",
    "Name": "TortugaLinux"
  }
}
EOF
cp "$REPO/branding/wallpaper_min.png" "$WP_DIR/1920x1080.png"

# 4. KDE Splash Screen (branding/plasma)
mkdir -p /usr/share/plasma/look-and-feel/org.tortugalinux.desktop
cp -r "$REPO/branding/plasma/"* /usr/share/plasma/look-and-feel/org.tortugalinux.desktop/
mkdir -p /etc/skel/.config
cat << 'EOF' > /etc/skel/.config/ksplashrc
[KSplash]
Engine=KSplashQML
Theme=org.tortugalinux.desktop
EOF

# 5. SDDM Theme (branding/sddm)
mkdir -p /usr/share/sddm/themes/tortugalinux /etc/sddm.conf.d
cp -r "$REPO/branding/sddm/"* /usr/share/sddm/themes/tortugalinux/
cp "$REPO/branding/tortugalinux.png" /usr/share/sddm/themes/tortugalinux/tortugalinux.png
cp "$REPO/branding/wallpaper_min.png" /usr/share/sddm/themes/tortugalinux/background.png
cat << 'EOF' > /etc/sddm.conf.d/tortugalinux.conf
[Theme]
Current=tortugalinux
EOF

# 6. Plymouth Boot Theme (branding/plymouth)
mkdir -p /usr/share/plymouth/themes/tortugalinux
cp -r "$REPO/branding/plymouth/"* /usr/share/plymouth/themes/tortugalinux/
cp "$REPO/branding/tortugalinux.png" /usr/share/plymouth/themes/tortugalinux/tortugalinux.png
plymouth-set-default-theme tortugalinux || true

# 7. GRUB Theme (branding/grub)
mkdir -p /boot/grub2/themes/tortugalinux
cp -r "$REPO/branding/grub/"* /boot/grub2/themes/tortugalinux/
cp "$REPO/branding/wallpaper_min.png" /boot/grub2/themes/tortugalinux/background.png
sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="TortugaLinux"/' /etc/default/grub || echo 'GRUB_DISTRIBUTOR="TortugaLinux"' >> /etc/default/grub
echo 'GRUB_THEME="/boot/grub2/themes/tortugalinux/theme.txt"' >> /etc/default/grub

# 8. Startup Sound & Autostart
mkdir -p /usr/share/sounds/tortugalinux /etc/xdg/autostart
cp "$REPO/branding/startup.wav" /usr/share/sounds/tortugalinux/startup.wav
cp "$REPO/config/startup.desktop" /etc/xdg/autostart/startup.desktop

# 9. App & Shell Configs
mkdir -p /etc/firefox/policies /etc/skel/.config/fastfetch /etc/skel/.config/neofetch
cp "$REPO/config/firefox_policies.json" /etc/firefox/policies/policies.json
cp "$REPO/config/fastfetch.jsonc" /etc/skel/.config/fastfetch/config.jsonc
cp "$REPO/config/neofetch.conf" /etc/skel/.config/neofetch/config.conf

# 10. Installer Custom CSS
if [ -f "$REPO/installer/tortuga.css" ]; then
  cp "$REPO/installer/tortuga.css" /usr/share/tortugalinux/branding/tortuga.css
  mkdir -p /etc/anaconda/product.d
  cp "$REPO/installer/tortuga.css" /etc/anaconda/product.d/tortuga.css 2>/dev/null || true
fi

# Enable Flathub
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true

rm -rf "$REPO"
%end