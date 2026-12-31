{ 
    pkgs,
    ...
}: {
    programs.git = {
        enable = true;
        settings.user = {
            name = "Jonathan Brodka";
            email = "j.brodka.fm@ndr.de";
        };
   };
}
