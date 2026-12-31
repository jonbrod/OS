{ 
  config, 
  pkgs, 
  ... 
}: {
  # SSH-Konfiguration
  programs.ssh = {
    enable = true;
    extraConfig = ''
      Host github.com
        HostName github.com
        User git
        IdentityFile ~/.ssh/NDRfragt
        IdentitiesOnly yes
      Host gitlab.com
        HostName gitlab.com
        User git
        IdentityFile ~/.ssh/NDRfragt
        IdentitiesOnly yes
    '';
  };
}