{
  lib,
  python3Packages,
  fetchFromGitHub,
  drawio-headless,
  pandoc,
  runCommand,
  texliveTeTeX,
}:

let
  version = "1.2";

  src = fetchFromGitHub {
    owner = "tfc";
    repo = "pandoc-drawio-filter";
    tag = version;
    hash = "sha256-Xe+WhlMu8p+pa/c+oe3yuvqKYx6FTjxHlAhE4GRacF0=";
  };

  pandoc-drawio-filter = python3Packages.buildPythonApplication {
    pname = "pandoc-drawio-filter";

    inherit src version;
    pyproject = true;

    build-system = [ python3Packages.setuptools ];

    dependencies = [
      drawio-headless
      python3Packages.pandocfilters
    ];

    nativeCheckInputs = [ python3Packages.pytestCheckHook ];

    passthru.tests.example-doc =
      let
        env = {
          nativeBuildInputs = [
            pandoc
            pandoc-drawio-filter
            texliveTeTeX
          ];
        };
      in
      runCommand "$pandoc-drawio-filter-example-doc.pdf" env ''
        cp -r ${src}/example/* .
        pandoc -F pandoc-drawio example.md -T pdf -o $out
      '';

    meta = {
      homepage = "https://github.com/tfc/pandoc-drawio-filter";
      description = "Pandoc filter which converts draw.io diagrams to PDF";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ tfc ];
      mainProgram = "pandoc-drawio";
    };
  };

in

pandoc-drawio-filter
