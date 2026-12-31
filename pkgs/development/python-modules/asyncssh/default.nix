{
  lib,
  aiofiles,
  bcrypt,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  fido2,
  gssapi,
  ifaddr,
  libsodium,
  openssh,
  openssl,
  pyopenssl,
  pytestCheckHook,
  python-pkcs11,
  setuptools,
  stdenv,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "asyncssh";
  version = "2.26.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ronf";
    repo = "asyncssh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kqv5U91rU57/jU1kgJ9PIuorPkCQjkfXAfdVIlKoMOY=";
  };

  build-system = [ setuptools ];

  dependencies = [
    cryptography
    typing-extensions
  ];

  buildInputs = [ libsodium ];

  optional-dependencies = {
    bcrypt = [ bcrypt ];
    fido2 = [ fido2 ];
    ifaddr = [ ifaddr ];
    gssapi = [ gssapi ];
    pkcs11 = [ python-pkcs11 ];
    pyOpenSSL = [ pyopenssl ];
  };

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    aiofiles
    openssh
    openssl
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  patches = [
    # Reverts https://github.com/ronf/asyncssh/commit/4b3dec994b3aa821dba4db507030b569c3a32730
    #
    # This changed the test to avoid setting the sticky bit
    # because that's not allowed for plain files in FreeBSD.
    # However that broke the test on NixOS, failing with
    # "Operation not permitted"
    ./fix-sftp-chmod-test-nixos.patch
  ];

  disabledTests = [
    # SFTP copy ends up with an empty file on ZFS
    "test_copy_max_requests"
    # Requires network access
    "test_canonicalize_fully_qualified"
    # Requires liboqs
    "test_gss_kex_explicit_order"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Requires network access
    "test_canonicalize_failure"
  ];

  pythonImportsCheck = [ "asyncssh" ];

  meta = {
    description = "Asynchronous SSHv2 Python client and server library";
    homepage = "https://asyncssh.readthedocs.io/";
    changelog = "https://github.com/ronf/asyncssh/blob/${finalAttrs.src.tag}/docs/changes.rst";
    license =
      with lib.licenses;
      OR [
        epl20
        gpl2Plus
      ];
    maintainers = [ ];
  };
})
