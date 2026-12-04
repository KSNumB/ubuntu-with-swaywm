# Setting up a clone of this PC

Last updated: 2026-11-24

The clone must **ask for the disk password at boot**. This PC unlocks its disk
automatically with Clevis + TPM2. The clone must not do that.

## Recommended: fresh install + `install.sh`

1. **Install Ubuntu 24.04 desktop.** Under *Disk setup*, pick
   **Advanced features → Use LVM and encryption** and set a passphrase.
   Do **not** pick *"Hardware-backed (TPM) full disk encryption"*. That option is
   TPM unlock again.
2. **Desktop** (sections 1–4 of [CHANGES.md](CHANGES.md)):
   ```sh
   sudo apt-get install -y git
   git clone https://github.com/KSNumB/ubuntu-with-swaywm.git
   cd ubuntu-with-swaywm && ./install.sh
   sudo systemctl set-default multi-user.target   # boot to text login, sway starts on tty1–5
   ```
3. **By hand** (not in `install.sh`, see CHANGES.md sections 5–6):
   - Domain join: `sudo apt install realmd sssd sssd-tools adcli krb5-user oddjob-mkhomedir`,
     then `sudo realm join -U <admin-user> <domain>` and `sudo pam-auth-update --enable mkhomedir`.
   - Dev tools: build-essential/cmake/ninja, Yocto deps, `docker.io` + `docker-compose-v2`
     (`sudo usermod -aG docker $USER`), `claude-code` apt repo, snaps `code` and `bitwarden`,
     `~/.fuelup`, `~/.dotnet`.
   - HWE kernel: `sudo apt install linux-generic-hwe-24.04`.
   - Personal files you copy over yourself: `~/.ssh`, `~/.gitconfig`.
4. **Do not install** `clevis`, `clevis-luks`, `clevis-tpm2`, `clevis-initramfs`
   or `tpm2-tools`. `install.sh` does not install them.

## If you clone the whole disk instead (dd / Clonezilla)

The image includes the Clevis binding, the same LUKS key, the same machine ID
and the same SSH host keys. Fix all of this on the clone before you use it:

```sh
dev=/dev/nvme0n1p3                                   # LUKS partition (lsblk)
sudo clevis luks list -d $dev                        # shows e.g. "1: tpm2 ..."
sudo clevis luks unbind -d $dev -s 1                 # remove TPM key slot + token
sudo apt purge clevis clevis-luks clevis-tpm2 clevis-initramfs tpm2-tools
sudo apt autoremove --purge
sudo update-initramfs -u -k all                      # initramfs without clevis hook
sudo cryptsetup luksChangeKey $dev                   # new passphrase for the clone

# new identity
sudo rm /etc/machine-id && sudo systemd-machine-id-setup
sudo rm /etc/ssh/ssh_host_* && sudo dpkg-reconfigure openssh-server
sudo hostnamectl set-hostname <new-name>
sudo realm leave && sudo realm join -U <admin-user> <domain>
```

Note: a disk clone has the same LUKS master key as the original, even after
`luksChangeKey`. If that is a problem, do a fresh install.

## Check

```sh
sudo cryptsetup luksDump /dev/nvme0n1p3 | sed -n '/^Tokens/,/^Digests/p'   # no clevis token
lsinitramfs /boot/initrd.img-$(uname -r) | grep -c clevis                 # 0
dpkg -l | grep -E 'clevis|tpm2-tools'                                    # nothing
```

After a reboot, the boot screen asks for the disk passphrase. Then the text
login asks for your user/domain password, and sway starts.
