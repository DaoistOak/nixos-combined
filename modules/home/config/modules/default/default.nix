{ ... }:

{
  # Per-category default applications.
  #
  # The right-hand side is the desktop file ID, not the executable name.
  # Find what is installed with:
  #   ls /run/current-system/sw/share/applications
  #   ls ~/.nix-profile/share/applications
  #
  # Change the value for a category to whatever desktop file you prefer.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # Web browser
      "text/html" = "zen.desktop";
      "x-scheme-handler/http" = "zen.desktop";
      "x-scheme-handler/https" = "zen.desktop";
      "x-www-browser" = "zen.desktop";

      # File manager / folders
      "inode/directory" = "org.kde.dolphin.desktop";

      # PDF
      "application/pdf" = "org.kde.okular.desktop";

      # Text editor
      "text/plain" = "org.kde.kate.desktop";
      "text/x-shellscript" = "org.kde.kate.desktop";
      "text/x-python" = "org.kde.kate.desktop";
      "text/x-c" = "org.kde.kate.desktop";

      # Mail
      "message/rfc822" = "thunderbird.desktop";
      "text/x-vcard" = "thunderbird.desktop";
      "application/x-address-book" = "thunderbird.desktop";

      # Calendar
      "application/ics" = "thunderbird.desktop";
      "text/calendar" = "thunderbird.desktop";

      # Images
      "image/png" = "org.kde.gwenview.desktop";
      "image/jpeg" = "org.kde.gwenview.desktop";
      "image/gif" = "org.kde.gwenview.desktop";
      "image/webp" = "org.kde.gwenview.desktop";
      "image/svg+xml" = "org.kde.gwenview.desktop";

      # Video
      "video/mp4" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";

      # Audio
      "audio/mpeg" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/x-wav" = "mpv.desktop";
    };
  };

  # Keep the shell helpers pointed at the same choices.
  home.sessionVariables = {
    BROWSER = "zen";
    TERMINAL = "ghostty";
  };

  # Home Manager owns the file; keep it authoritative over manual edits.
  xdg.configFile."mimeapps.list".force = true;
}
