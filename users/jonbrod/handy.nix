{
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    scrcpy
    android-tools #provides adb/fastboot 
  ];
}
