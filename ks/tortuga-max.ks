%include tortuga-min.ks

%packages
vlc
gimp
krita
obs-studio
libreoffice
qbittorrent
kdeconnectd
ark
spectacle
neovim
python3
python3-pip
python3-virtualenv
portaudio
%end

%post --nochroot
mkdir -p "$INSTALL_ROOT/tmp/tortuga-max-repo"
cp -r /workspace/branding "$INSTALL_ROOT/tmp/tortuga-max-repo/"
cp -r /workspace/config "$INSTALL_ROOT/tmp/tortuga-max-repo/"
cp -r /workspace/assets "$INSTALL_ROOT/tmp/tortuga-max-repo/" 2>/dev/null || true
%end

%post
REPO="/tmp/tortuga-max-repo"

# 1. Switch Identity, Wallpaper, SDDM & GRUB Background to Max
sed -i 's/(Min)/(Max)/g' /etc/os-release /etc/issue 2>/dev/null || true
sed -i 's/Min/Max/g' /etc/os-release /etc/issue /etc/xdg/kcm-about-distrorc 2>/dev/null || true

cp "$REPO/branding/wallpaper_max.png" /usr/share/wallpapers/TortugaLinux/contents/images/1920x1080.png
cp "$REPO/branding/wallpaper_max.png" /usr/share/sddm/themes/tortugalinux/background.png
cp "$REPO/branding/wallpaper_max.png" /boot/grub2/themes/tortugalinux/background.png

# 2. Enable RPM Fusion (Free & Nonfree)
dnf install -y \
  https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-45.noarch.rpm \
  https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-45.noarch.rpm || true

# vantagent will go here in the future

rm -rf "$REPO"
%end