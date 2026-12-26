{
  nixos.turing = {pkgs, ...}: {
    services.ollama = {
      enable = true;
      package = pkgs.callPackage ./ollama-vulkan.pkg.nix {};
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
