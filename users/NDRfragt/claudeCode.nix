{ 
  inputs,
  ...
} : {
  home.file.".claude/settings.json".text = builtins.readFile ../shared/settings.json;
}