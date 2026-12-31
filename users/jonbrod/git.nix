{ 
    pkgs,
    ...
}: {
  programs.git = {
    enable = true;
    settings.user = {
      name = "jonbrod";
      email = "jonathanbrodka@gmail.com";
    };
    includes = [
      {
        condition = "gitdir:~/NDRfragt/";
        contents = {
          user.name = "Jonathan Brodka";
          user.email = "j.brodka.fm@ndr.de";
          core.sshCommand = "ssh -i ~/.ssh/NDRfragt -o IdentitiesOnly=yes";
        };
      }
    ];
  };
}
