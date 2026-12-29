{
  description = "Cloudflare Tunnel as a scheduler-managed HaNix application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      package = pkgs.cloudflared;
      iconPackage = pkgs.runCommand "hanix-cloudflared-icon" { } ''
        install -Dm444 ${./assets/hanix-app.svg} "$out/share/hanix/icon.svg"
      '';
      lightIconPackage = pkgs.runCommand "hanix-cloudflared-light-icon" { } ''
        install -Dm444 ${./assets/hanix-app-light.svg} "$out/share/hanix/icon.svg"
      '';
    in {
      packages.${system} = { default = package; hanixIcon = iconPackage; hanixIconLight = lightIconPackage; };
      nixosModules.default = ./module.nix;
      hanixApps.cloudflared = {
        title = "Cloudflared";
        description = "Outbound tunnel connector for HaNix web services.";
        sourceRevision = if self ? rev then self.rev else if self ? dirtyRev then self.dirtyRev else "uncommitted";
        icon = "/assets/apps/cloudflared.svg";
        lightIcon = "/assets/apps/light/cloudflared.svg";
        iconAsset = iconPackage;
        lightIconAsset = lightIconPackage;
        schemaVersion = 1;
        appId = "hanix.cloudflared";
        instanceId = "cloudflared";
        version = package.version;
        systems = [ system ];
        capabilities = { web = false; sso = false; storage = false; vip = false; };
        module = self.nixosModules.default;
        inherit package;
        units = [ "cloudflared.service" ];
        mainUnit = "cloudflared.service";
        port = null;
        readiness = "systemd";
        readinessPath = "/health";
        startupTimeout = 60;
        shutdownTimeout = 30;
        resources = { cpuShares = 50; memoryBytes = 134217728; };
        dependencies = [ ];
        storage = [ ];
      };
      checks.${system}.application = pkgs.runCommand "hanix-cloudflared-application" { } ''
        test -e ${./module.nix}
        test -x ${package}/bin/cloudflared
        test -s ${iconPackage}/share/hanix/icon.svg
        test -s ${lightIconPackage}/share/hanix/icon.svg
        touch $out
      '';
    };
}
