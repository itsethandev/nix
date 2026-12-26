{
  fetchFromGitHub,
  lib,
  ollama-vulkan,
}:
# Backport nixpkgs #598149 until nixos-unstable ships Qwen4 support.
if lib.versionAtLeast ollama-vulkan.version "0.40.21"
then ollama-vulkan
else
  ollama-vulkan.overrideAttrs (finalAttrs: old: {
    version = "0.40.21";
    src = fetchFromGitHub {
      owner = "ollama";
      repo = "ollama";
      tag = "v${finalAttrs.version}";
      hash = "sha256-Xz5NVnrMuJIWb5iMhsDB/66d2V4rzuiRJUI7nxVaznk=";
    };
    vendorHash = "sha256-uve9hwFUf+AJC05tu8R5jii6llDGyEe3ZCxnnvede78=";
    passthru =
      old.passthru
      // {
        llamaCppVersion = "b12973";
        llamaCppSrc = fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          tag = finalAttrs.passthru.llamaCppVersion;
          hash = "sha256-sgTY3x8G5wCiMdUd33k+OYpYAS4Z6Z3jnHBx0GTHZrc=";
        };
      };
  })
