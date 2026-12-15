{ config, pkgs, lib, ... }:

{
  # GNOME Keyring as the Secret Service provider (org.freedesktop.secrets).
  # Provides libsecret-compatible secret storage for Noctalia Calendar,
  # browsers, git-credential, and other clients. Auto-unlocks the 'login'
  # keyring at SDDM login via PAM when the keyring password matches the
  # user password.
  #
  # NOTE: Only one Secret Service provider can own org.freedesktop.secrets
  # per D-Bus session. KeePassXC is still installed (system-packages) but is
  # NOT registered as a secret service daemon — use GNOME Keyring instead.
  services.gnome.gnome-keyring.enable = true;

  # Unlock the 'login' keyring automatically at SDDM login (pam_gnome_keyring
  # receives the password from the SDDM auth stack). Only works if the
  # keyring password matches the NixOS user password and you aren't using
  # passwordless auto-login.
  security.pam.services.sddm.enableGnomeKeyring = true;
}
