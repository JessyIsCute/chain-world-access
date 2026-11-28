# Chain World access list

`access.json` is read by the Chain World VRChat world every few minutes.

- `whitelistEnabled`: when true, only admins, wardens and whitelisted names may enter.
- `admins`: world creator role (always claim the warden role, open any padlock).
- `wardens`: may claim the warden role even while it is locked.
- `whitelist`, `banned`: VRChat display names.
- `presets`: fitting profiles per display name, 5 slots each:
  `"Name": { "Profile name": { "slot": 1, "points": [[px,py,pz, qx,qy,qz,qw, size] x 10] } }`.
  `slot` (1-5) is optional; profiles without one fill the free slots in order.
  `avatar` (optional, `"avtr_..."`): the avatar this profile is for; the fitting room's clone pedestal shows it (a private avatar only to its uploader).

## Profile sync

The world syncs your 5 fitting slots with this file by default: whenever the list loads, empty slots
and slots you have not changed since the last sync take your profiles from here.

- **Sync with git** (fitting panel) reloads the list now and prints every slot to the VRChat log.
  Slots you changed in the world are kept; press it twice within 3 s to overwrite them with git.
- To push your in-world changes here, run on the PC you played on:
  `irm https://raw.githubusercontent.com/JessyIsCute/chain-world-access/main/get-fit.ps1 | iex`
  It merges the slots from the log into `access.json`, shows the diff and asks before pushing.
