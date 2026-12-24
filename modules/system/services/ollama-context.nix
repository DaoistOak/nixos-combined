{ ... }:

{
  # Increase Ollama's default context window from 4K to 32K so that
  # qwen3.5:4b can handle long conversations without hitting the
  # "prompt is longer than the context length" error.
  #
  # Using extraConfig instead of environment.etc because the latter tries to
  # create a subdirectory under /etc/systemd/system/ during sandboxed nix
  # build, which fails with "Permission denied". Systemd accepts multiple
  # Environment= lines, so this appends alongside the ollama module's own.
  systemd.services.ollama.serviceConfig = {
    extraConfig = ''
      Environment="OLLAMA_CONTEXT_LENGTH=32768"
    '';
  };
}
