{
  nixos.turing = {pkgs, ...}: {
    nixpkgs.overlays = [
      (final: prev: {
        # Backport nixpkgs #598149 until nixos-unstable ships Qwen4 support.
        ollama-vulkan =
          if final.lib.versionAtLeast prev.ollama-vulkan.version "0.40.21"
          then prev.ollama-vulkan
          else
            prev.ollama-vulkan.overrideAttrs (finalAttrs: old: {
              version = "0.40.21";
              src = final.fetchFromGitHub {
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
                  llamaCppSrc = final.fetchFromGitHub {
                    owner = "ggml-org";
                    repo = "llama.cpp";
                    tag = finalAttrs.passthru.llamaCppVersion;
                    hash = "sha256-sgTY3x8G5wCiMdUd33k+OYpYAS4Z6Z3jnHBx0GTHZrc=";
                  };
                };
            });
      })
    ];

    services.ollama = {
      enable = true;
      package = pkgs.ollama-vulkan;
      loadModels = ["qwen3.8:27b" "qwen4:35b-a3b-q4_K_M"];

      environmentVariables = {
        OLLAMA_IGPU_ENABLE = "1";
        OLLAMA_CONTEXT_LENGTH = "65536";
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_KEEP_ALIVE = "2m";
      };
    };
  };
}
