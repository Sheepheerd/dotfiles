# The desktop palette and font as an attrset of `#rrggbb` strings. The sddm
# greeter's theme.conf is the source of truth, so the login screen, lock
# screen, launcher and window borders cannot drift apart. It is plain
# `key=value` lines plus comments.
{ lib }:

lib.pipe ../../nixos/client/sddm/theme/theme.conf [
  builtins.readFile
  (lib.splitString "\n")
  (lib.filter (line: lib.hasInfix "=" line && !lib.hasPrefix "#" line))
  (map (
    line:
    let
      parts = lib.splitString "=" line;
    in
    lib.nameValuePair (lib.head parts) (lib.concatStringsSep "=" (lib.tail parts))
  ))
  lib.listToAttrs
]
