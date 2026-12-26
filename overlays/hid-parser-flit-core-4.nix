# hid-parser 0.1.0 (a Solaar dependency) declares
# `requires = ['flit_core >=3.2,<4']`, and nixpkgs now ships flit-core 4, so
# the pypa build-dependency check rejects it and Solaar fails to build.
# hid-parser only uses flit_core.buildapi, which flit 4 still provides, so drop
# the upper bound until nixpkgs fixes the package upstream.
final: prev: {
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (pyFinal: pyPrev: {
      hid-parser = pyPrev.hid-parser.overridePythonAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace pyproject.toml \
            --replace-fail "'flit_core >=3.2,<4'" "'flit_core >=3.2'"
        '';
      });
    })
  ];
}
