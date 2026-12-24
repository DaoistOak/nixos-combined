{ lib, ... }:

{
  # Increase Ollama's default context window from 4K to 32K so that
  # qwen3.5:4b can handle long conversations without hitting the
  # "prompt is longer than the context length" error.
  #
  # Using a systemd drop-in because systemd.services.ollama.serviceConfig
  # is managed by the ollama NixOS module and doesn't merge cleanly.
  environment.etc."systemd/system/ollama.service.d/override.conf".text = ''
[Service]
Environment="OLLAMA_CONTEXT_LENGTH=32768"
'';
}
