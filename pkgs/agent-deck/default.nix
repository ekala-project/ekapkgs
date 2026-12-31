{
  lib,
  bashInteractive,
  buildGoModule,
  fetchFromGitHub,
  git,
  jq,
  lsof,
  ncurses,
  openssh,
  procps,
  python3,
  testers,
  tmux,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "agent-deck";
  version = "1.16.48";

  src = fetchFromGitHub {
    owner = "asheshgoplani";
    repo = "agent-deck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-j13/N5LOU6Dmu8Jrlgi3B9yA9epkNl0VoIKNKjIF47U=";
  };

  vendorHash = "sha256-L+RZ9yCC8Bmhk82jErhaaa7gp4ZQNymfadEOn03hU7g=";

  subPackages = [ "cmd/agent-deck" ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.Version=${finalAttrs.version}"
  ];

  # The tests drive real tmux sessions, inspect their processes (ps, pgrep,
  # lsof), run fake agents written in Python and exercise git worktrees and ssh.
  # Fake agents clear the screen (ncurses) and the skill scripts use jq.
  nativeCheckInputs = [
    git
    jq
    lsof
    ncurses
    openssh
    procps
    python3
    tmux
    writableTmpDirAsHomeHook
  ];

  # The test fixtures, and the example provider the tests embed and install,
  # use #!/usr/bin/env, which the sandbox does not have. go test recompiles the
  # embedded files, so the installed binary keeps the original provider.
  # The CLI tests also write fake agents with #!/bin/bash, start /bin/sleep and
  # copy /bin/sh under other names to fake tmux and claude processes, which
  # breaks when the sandbox's /bin/sh is a multi-call busybox. Shell sessions
  # run $SHELL in their pane, and stdenv's bash has no line editing, so the
  # echo of a typed message is not what agent-deck's prompt reader expects.
  preCheck = ''
    patchShebangs cmd/agent-deck/testdata internal/session/testdata skills examples/providers
    export SHELL=${lib.getExe bashInteractive}
    sed -i \
      -e 's|#!/bin/bash|#!${lib.getExe bashInteractive}|' \
      -e 's|os.ReadFile("/bin/sh")|os.ReadFile("${lib.getExe bashInteractive}")|' \
      -e 's|exec.Command("/bin/sleep"|exec.Command("sleep"|' \
      cmd/agent-deck/*_test.go
  '';

  checkFlags =
    let
      skippedTests = [
        # Timing budgets (40ms cold start) that a loaded builder misses.
        "TestPerf_ColdStart_Help"
        "TestPerf_ColdStart_Version"
        # Runs its fake codex with PATH=<dir>:/usr/bin:/bin, which has no `cat`
        # in the sandbox.
        "TestIssue2388_CapabilitiesCarryProbe"
        # The fake codex in its pane never receives the kickoff message in the
        # sandbox (fails with 1.16.46 too).
        "TestLaunchCodexLongMessageFile"
        # Drive agents and secret prompts through live tmux panes and time out
        # or find leftover sessions of the same name in the sandbox.
        "TestAskDeliverAcceptsMacAppStdinBytes"
        "TestAskSecretAcceptanceEndToEnd"
        "TestAskSecretNeverLeaks"
        "TestAskSecretNeverLeaksThroughAgentSession"
        "TestAskSecretRefusesExistingNameWithoutReplace"
        "TestOwnershipReconcileWithPaneProbeTimeoutRequiresConfirmation"
        "TestSessionCleanup_KeepsWorktreeUnlessPruneRequested"
        "TestSessionCleanup_KeepsWorktreeUsedByOtherProfile"
        "TestSessionCleanup_SkipsSessionRevivedDuringPrompt"
        "TestSessionRemove_AllErroredKeepsWorktreeSharedWithFailedStop"
        "TestSessionRemove_AllErroredKillsEachRemovedSession"
        "TestSessionRemove_ForceKillsLiveTmuxSession"
        # launch-subagent.sh exits early when its stubbed `agent-deck session
        # current` output is filtered empty in the sandbox.
        "TestLaunchSubagentScript_AppendsFanoutHintOnlyWithoutIdentityBlock"
        "TestLaunchSubagentScript_FanoutHintNoDuplicate"
      ];
    in
    [
      # The package's suite takes ~10 minutes, go test's default timeout.
      "-timeout=60m"
      "-skip=^(${lib.concatStringsSep "|" skippedTests})$"
    ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    # `agent-deck --version` prints "Agent Deck v<version>"; testVersion greps
    # for whole words, so the "v" prefix has to be part of the version string.
    version = "v${finalAttrs.version}";
  };

  meta = {
    description = "AI agent command center";
    homepage = "https://github.com/asheshgoplani/agent-deck";
    changelog = "https://github.com/asheshgoplani/agent-deck/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "agent-deck";
    platforms = lib.platforms.unix;
  };
})
