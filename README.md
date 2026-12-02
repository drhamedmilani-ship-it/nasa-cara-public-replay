# Public NASA CARA analytical reference replay

Independent public numerical reproducibility harness. Not affiliated with or endorsed by NASA. Contains no private research data or code. All NASA source is fetched directly from its official repository at the exact commit pinned in PUBLIC_PINS.json. Original NASA license notices and terms remain in the upstream checkout; do not modify/remove them. The new orchestration files may be used under MIT (see LICENSE).

## Run (only after repository owner authorizes public publication)

1. Create a separate genuinely public repository for this open reproducibility harness, not a private project converted to public. Upload ONLY the contents of this package, preserving `.github/workflows/cara-native.yml` including the dot directory. Do not include any other archives, credentials, private context, data, names or code.
2. Enable GitHub Actions, use the standard public runner only, and confirm applicable terms and free resource availability. No purchases, larger runners, paid storage or license tokens. The workflow is manual only. Do not run until approved by the repository owner. If permissions, authentication, billing or licensing block execution, stop and report.
3. Select Actions → Public CARA analytical reference replay → Run workflow. Three jobs attempt all 53 cases per analytical method (159 requested case-method receipts). Source verification failure stops the affected job; no silent substitutes. Download the three result artifacts and run logs, retaining any errors and missing receipts. The workflow has not been run in MATLAB before publication.
4. Return one local ZIP of the result artifacts, original workflow, upstream source verification, runtime logs and run URL. Do not claim any execution based only on preparation. Delete result artifacts after retrieval if needed to stay within free storage allowances.

## Scope

The analytical methods are Pc2D, Nc2D, Nc3D via the unchanged official PcMultiStep_FromCDM wrapper, as used by NASA's public comparison driver. This differs from the earlier standalone Pc2D_FromCDM call; keep that distinction in subsequent comparisons. The wrapper explicitly disables cross-object covariance corrections for its published-reference comparison. Do not infer DCP-enabled parity or operational qualification. Nc is not generally identical to Pc. Native SDMC is not requested in this bounded run; do not label 159 planned runs a complete four-method CARA benchmark. Official tolerance classes (including very loose absolute tolerances) are retained separately from absolute, relative and log10 errors; neither constitutes physical truth. Runtime is wrapper-inclusive and cannot support cross-machine speed-superiority claims. These 53 exposed fixtures are regression/reference tests, not blind validation or the much larger historical conjunction corpus.

## Official documentation

- https://github.com/nasa/CARA_Analysis_Tools/tree/43f0160f94d76a91805d86521c3e8fa0d09ecd68
- https://github.com/matlab-actions/setup-matlab
- https://github.com/matlab-actions/run-command
- https://docs.github.com/en/actions/concepts/billing-and-usage

Research only. No operational use. No release or deployment approval.
