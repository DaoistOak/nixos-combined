{
  config,
  ...
}:

{
  # ~/.config/noctalia/ (Noctalia merges every *.toml in that dir, so the
  # dump was silently overriding the managed config). Declared here instead.
  programs.noctalia.settings.audio.enable_sounds = false;

}
