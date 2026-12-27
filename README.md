# nix-config

From template `github:misterio77/nix-starter-config#standard`.

## Usage 

### Update flake
```
nix flake update
```

### Update system 
```
sudo nixos-rebuild switch --flake .#hostname
```

### Update home
```
home-manager switch --flake .#username@hostname
```

### Query configuration

```
# Get hostname form current flake nixos configuration (replace #hostname)
nix eval .#nixosConfigurations.#hostname.config.networking.hostName
``` 


### Upgrade channel


1. Bump the `nixpkgs` and `home-manager` release branches in `flake.nix`, then run
```
nix flake update nixpkgs home-manager
```

2. Test update
```
make test-system
```

3. Switch update
```
make update-system TAG=update-26.11
```