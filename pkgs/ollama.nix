# The nixpkgs build lacks the MLX engine, which is much faster on Apple Silicon.
{ fetchzip, runCommand }:

let
  version = "0.40.25";
  release = fetchzip {
    url = "https://github.com/ollama/ollama/releases/download/v${version}/ollama-darwin.tgz";
    hash = "sha256-B3MH+NeFeVJJ19Mld5CaybfWUIREWUAvHX4WXIQ6hds=";
    stripRoot = false;
  };
in
runCommand "ollama-${version}" { meta.mainProgram = "ollama"; } ''
  mkdir -p $out/bin
  ln -s ${release}/ollama $out/bin/ollama
''
