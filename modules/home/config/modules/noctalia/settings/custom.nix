{
  config,
  ...
}:

{
  # Additional custom noctalia TOML configs. Any *.toml in ~/.config/noctalia/
  # is merged by noctalia at runtime; declare them here so they're tracked in
  # the repo and applied on rebuild.
  #
  # Example (uncomment and adapt):
  #
  #   xdg.configFile."noctalia/custom.toml" = {
  #     force = true;
  #     text = ''
  #       # your custom config here
  #     '';
  #   };

}
