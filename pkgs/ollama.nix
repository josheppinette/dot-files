# The nixpkgs build lacks the MLX engine, which is much faster on Apple Silicon.
{ fetchzip, runCommand }:

let
  version = "0.40.21";
  release = fetchzip {
    url = "https://github.com/ollama/ollama/releases/download/v${version}/ollama-darwin.tgz";
    hash = "sha256-eln45OmlGbPsMJUJEaQtM2M7+vWJ7h7sUQVAbira9gw=";
    stripRoot = false;
  };
in
runCommand "ollama-${version}" { meta.mainProgram = "ollama"; } ''
  mkdir -p $out/bin
  ln -s ${release}/ollama $out/bin/ollama
''
