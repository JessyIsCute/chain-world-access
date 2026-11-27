# Chain World access list

`access.json` is read by the Chain World VRChat world every few minutes.

- `whitelistEnabled`: when true, only admins, wardens and whitelisted names may enter.
- `admins`: world creator role (always claim the warden role, open any padlock).
- `wardens`: may claim the warden role even while it is locked.
- `whitelist`, `banned`: VRChat display names.
- `presets`: fitting-room presets per display name, as printed by the "Print fit" button
  (`"Name": { "points": [[px,py,pz, qx,qy,qz,qw, size] x 10] }`).
