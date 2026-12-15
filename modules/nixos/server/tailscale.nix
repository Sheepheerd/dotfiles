{ config, lib, ... }:
{
  options.solarsystem.modules.tailscaleServer = lib.mkEnableOption "Tailscale on a server";

  config = lib.mkIf config.solarsystem.modules.tailscaleServer {
    solarsystem.modules.tailscale = true;

    # tailscale0 is deliberately NOT a trusted interface: services that bind
    # 0.0.0.0 (jellyfin, sure, bank-bridge, NFS, ...) would otherwise be open to
    # every tailnet device, bypassing nginx. The tailnet gets 80/443 and SSH
    # like everyone else; modules open anything else on tailscale0 explicitly.
    solarsystem.tailscale.trustInterface = false;

    # `set` flags apply on every boot (`up` flags only run with an authKeyFile).
    # No exit node on purpose: services are reached over the tailnet directly, and
    # blocky already serves DNS to tailnet clients. To route a device's internet
    # traffic through home (e.g. on public wifi), add "--advertise-exit-node" here,
    # set `services.tailscale.useRoutingFeatures = "server"` for IP forwarding, and
    # approve it with `headscale nodes approve-routes`.
    services.tailscale.extraSetFlags = [
      # clear any previously advertised routes (an old 0.0.0.0/0 exit route)
      "--advertise-routes="
      "--advertise-exit-node=false"
      "--accept-dns=false"
    ];
  };
}
