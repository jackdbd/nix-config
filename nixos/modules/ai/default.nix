{ pkgs, ... }:
{
  meta = { };

  imports = [ ];

  options = { };

  config = {
    environment.systemPackages = with pkgs; [
      antigravity
      claude-code
      claude-code-router
      claude-monitor
      codex
    ];
  };
}
