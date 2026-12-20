# nixbot scheduled effects. The GitToken comes from nixbot at runtime (a
# github app installation token on github repos).
{ pkgs, nixbot }:
let
  inherit (nixbot.lib.effects { inherit pkgs; }) mkEffect;

  # nixbot mounts a pushable clone of the effect's commit at
  # $NIXBOT_EFFECT_CHECKOUT, which is also the working directory. The updater
  # comes from nixfiles, which needs no flake input to run.
  updateFlakeInputs = mkEffect {
    name = "effect-update-flake-inputs";
    checkout = true;
    inputs = [ pkgs.nix ];
    secretsMap.git.type = "GitToken";
    effectScript = ''
      nix --extra-experimental-features 'nix-command flakes' \
        run github:fosskar/nixfiles#updater-effect -- flake-inputs
    '';
  };
in
_args: {
  onSchedule.update-flake-inputs = {
    when = {
      dayOfWeek = [ "Sun" ];
      hour = 11;
      minute = 0;
    };
    outputs.effects.update-flake-inputs = updateFlakeInputs;
  };
}
