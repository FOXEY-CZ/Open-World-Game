# Staged independent render profiling workflow (not applied)

Apply only after exact-head #239 Windows and Android pass and merge. The candidate SHA below is the currently active #239 head, NOT yet verified; replace it if the verified head changes. Requires the corrected scripts staged in docs/staged-render-profile.md and docs/staged-render-comparison.md. Save as .github/workflows/render-profile.yml. No game release version bump needed for a diagnostic-only PR; if assigning a version, check uniqueness first. Run two isolated worktrees on a single software-rendered Linux host, with separate XDG data, config and cache folders, exact Godot 4.3, explicit Compatibility mode, identical resolution and no fixed FPS. Keep the existing Windows/Android jobs untouched and require their success for any merged source. This separate diagnostic job validates all 24 profile rows, uploads logs and JSON even if a run fails; do not treat shared-runner FPS as physical-device performance. The workflow is authored but not executed. Confirm that OS.get_cmdline_args includes the explicit renderer switch in 4.3; if not, pass a user argument and verify actual backend using RenderingServer.get_rendering_device() plus startup logs. Do not ignore parse errors or missing samples.

```yaml
name: Render profile comparison
on:
  workflow_dispatch:
  pull_request:
    branches: [main]
    paths:
      - 'tests/render_profile.gd'
      - 'tests/compare_render_profiles.py'
      - '.github/workflows/render-profile.yml'
permissions:
  contents: read
jobs:
  compare:
    runs-on: ubuntu-latest
    timeout-minutes: 40
    env:
      GODOT: /tmp/godot/Godot_v4.3-stable_linux.x86_64
      LIBGL_ALWAYS_SOFTWARE: "1"
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - name: Install pinned engine and graphics
        shell: bash
        run: |
          set -euo pipefail
          curl --fail --location --retry 3 https://github.com/godotengine/godot-builds/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip -o /tmp/godot-profile.zip
          unzip -q /tmp/godot-profile.zip -d /tmp/godot
          chmod +x "$GODOT"
          sudo apt-get update -qq
          sudo apt-get install -y xvfb xauth libgl1-mesa-dri
          "$GODOT" --version
      - name: Compare verified revisions on the same host
        shell: bash
        run: |
          set -euo pipefail
          mkdir -p "$GITHUB_WORKSPACE/render-reports"
          REPORT="$GITHUB_WORKSPACE/render-reports"
          BASE=ea3e25d75ec411d79327b87b1b9caf23cd3f955a
          CANDIDATE=6d38901c50655c8b905c58c194cbaba52167c70e
          git worktree add --detach /tmp/profile-baseline "$BASE"
          git worktree add --detach /tmp/profile-candidate "$CANDIDATE"
          for label in baseline candidate; do
            PROJECT="/tmp/profile-$label"
            export XDG_DATA_HOME="/tmp/profile-data-$label"
            export XDG_CONFIG_HOME="/tmp/profile-config-$label"
            export XDG_CACHE_HOME="/tmp/profile-cache-$label"
            mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
            cp tests/render_profile.gd "$PROJECT/tests/render_profile.gd"
            "$GODOT" --headless --path "$PROJECT" --editor --import 2>&1 | tee "$REPORT/$label-import.log"
            if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$REPORT/$label-import.log"; then exit 1; fi
            timeout 600s xvfb-run -a "$GODOT" --path "$PROJECT" --rendering-method gl_compatibility --audio-driver Dummy --resolution 960x540 --disable-vsync --script res://tests/render_profile.gd 2>&1 | tee "$REPORT/$label-profile.log"
            if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$REPORT/$label-profile.log"; then exit 1; fi
            test "$(grep -c '^PERF {' "$REPORT/$label-profile.log")" -eq 12
            PROFILE="$(find "$XDG_DATA_HOME" -type f -name render_profile.json -print -quit)"
            test -n "$PROFILE"
            test -s "$PROFILE"
            cp "$PROFILE" "$REPORT/$label.json"
          done
          python3 tests/compare_render_profiles.py "$REPORT/baseline.json" "$REPORT/candidate.json" --out "$REPORT/comparison.json" | tee "$REPORT/comparison.txt"
      - name: Upload render profile reports and diagnostics
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: render-profile-comparison
          path: render-reports/
          if-no-files-found: warn
          retention-days: 7
```
