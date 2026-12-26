{ pkgs, ... }:
{
  # ArtCraft graphics editors, replacing Affinity.
  home.packages = with pkgs; [
    photocraft # raster editor with layered PSD/PSB support
    vectorcraft # vector illustration for SVG and PDF
  ];
}
