{
  nixConfig = {
    allow-import-from-derivation = false;
    extra-experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [
      "https://install.determinate.systems"
      "https://hyprland.cachix.org"
      "https://cache.numtide.com"
      "https://cache.lantian.pub/lantian"
      "https://nix-community.cachix.org"
      "https://vidhanio.cachix.org"
      "https://nyx-cache.chaotic.cx/"
    ];
    extra-trusted-public-keys = [
      "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "vidhanio.cachix.org-1:Qzk2G10fmck+K+pxP5nvHC5yl/ic315by091/bJpnio="
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
    ];
  };

  inputs = {
    # core
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree = {
      url = "github:denful/import-tree";
    };
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };
    nixpkgs-latest = {
      url = "github:nixos/nixpkgs";
    };
    systems = {
      url = "github:nix-systems/default-linux";
    };

    # tooling
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.inputs.systems.follows = "systems";
      };
    };
    files = {
      url = "github:mightyiam/files";
      flake = false;
    };
    hk-nix = {
      url = "github:nix-tools/hk-nix";
      inputs = {
        flake-parts.follows = "flake-parts";
        import-tree.follows = "import-tree";
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
    nix-update = {
      url = "github:Mic92/nix-update";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # system
    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    };
    determinate = {
      url = "github:DeterminateSystems/determinate";
      inputs.nix.inputs.flake-parts.follows = "flake-parts";
      inputs.nix.inputs.git-hooks-nix.inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:vidhanio/disko/feature/skip-partition-uuid";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence = {
      url = "github:nix-community/impermanence";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    aurora = {
      url = "github:aurora-silicon/nixos-aurora/9baf6e18a66c0d0f9c2922e8033fefa93199bc13";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nuschtos-search.inputs = {
          nix-index-database.follows = "nix-index-database";
          flake-utils.inputs.systems.follows = "systems";
        };
      };
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # desktop
    cursor-shaders = {
      url = "github:sahaj-b/cursor-shaders";
      flake = false;
    };
    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs = {
        aquamarine.inputs.nixpkgs.follows = "nixpkgs";
        hyprcursor.inputs.nixpkgs.follows = "nixpkgs";
        hyprgraphics.inputs.nixpkgs.follows = "nixpkgs";
        hyprland-guiutils.inputs.nixpkgs.follows = "nixpkgs";
        hyprland-protocols.inputs.nixpkgs.follows = "nixpkgs";
        hyprlang.inputs.nixpkgs.follows = "nixpkgs";
        hyprtoolkit.inputs.nixpkgs.follows = "nixpkgs";
        hyprutils.inputs.nixpkgs.follows = "nixpkgs";
        hyprwayland-scanner.inputs.nixpkgs.follows = "nixpkgs";
        hyprwire.inputs.nixpkgs.follows = "nixpkgs";
        pre-commit-hooks.inputs.nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        xdph.inputs.nixpkgs.follows = "nixpkgs";
      };
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        tinted-schemes.follows = "tinted-schemes";
      };
    };
    tinted-schemes = {
      url = "github:tinted-theming/schemes";
      flake = false;
    };
    vidhan-fonts = {
      url = "git+ssh://git@github.com/vidhanio/fonts";
      flake = false;
    };

    # programs
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.inputs.systems.follows = "systems";
      };
    };
    meowland = {
      url = "github:vidhanio/meowland";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
        rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
    mcsr = {
      url = "https://git.uku3lig.net/uku/mcsr-nixos/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak/latest";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
    steam-config-nix = {
      url = "github:different-name/steam-config-nix";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };

    # agents
    beautiful-rust = {
      url = "github:morganlinton/BeautifulRust";
      flake = false;
    };
    llama-cpp = {
      url = "github:ggml-org/llama.cpp";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
    viz = {
      url = "github:vidhanio/viz";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
        rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
