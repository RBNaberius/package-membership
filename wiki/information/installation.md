# Installation

## With Wally

The package is described in `wally.toml` as `rbnaberius/rbmembership`. Once it is published to the
Wally index, add it to the `[dependencies]` of your own `wally.toml`:

```toml
[dependencies]
RBMembership = "rbnaberius/rbmembership@0.1.1"
```

Then install it:

```sh
wally install
```

## From source with Rojo

The toolchain is pinned in `aftman.toml`.

```sh
aftman install
rojo build default.project.json -o membership.rbxlx
```

Open `membership.rbxlx` in Roblox Studio, or run `rojo serve` and connect the Rojo plugin.

Every consumer talks to the package through its central API module, `MembershipAPI`.
