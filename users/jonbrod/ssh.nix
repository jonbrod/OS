{...}: {
  # SSH-Konfiguration
  programs.ssh = {
    enable = true;
    enableDefaultConfig = true;
    settings = {
      "ccc37-server" = {
        HostName = "100.93.205.35";
        User = "ccc37"; # Erzwingt den User für diesen Host
        IdentityFile = "/home/jonbrod/.ssh/id_ed25519"; # Wichtig: Falls der Pfad auf dem Laptop /home/jonbrod ist!
        IdentitiesOnly = "yes";
      };
      "ccc37-pc" = {
        HostName = "100.119.133.100";
        User = "ccc37"; # Erzwingt den User für diesen Host
        IdentityFile = "/home/jonbrod/.ssh/id_ed25519"; # Wichtig: Falls der Pfad auf dem Laptop /home/jonbrod ist!
        IdentitiesOnly = "yes";
      };
      "gitlab.gwdg.de" = {
        HostName = "gitlab.gwdg.de";
        User = "git";
        IdentityFile = "~/.ssh/uni_gitlab";
        IdentitiesOnly = "yes";
      };
      "github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/github";
        IdentitiesOnly = "yes";
      };
      "gitlab.com" = {
        HostName = "gitlab.com";
        User = "git";
        IdentityFile = "~/.ssh/NDRfragt";
        IdentitiesOnly = "yes";
      };
    };
  };
}
