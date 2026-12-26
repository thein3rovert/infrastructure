{ lib, ... }:
{
  imports = [
    ./garage
    ./garage-webui
    ./fileshare
    ./syncthing
  ];
}
