# Safe AWS change checklist

Work top to bottom. Stop at the first item you can't satisfy and report it.

## Scope

- [ ] I know which stack(s) and account(s) this touches.
- [ ] The change is the minimum needed — no unrelated edits bundled in.

## IAM & blast radius

- [ ] No new wildcard (`*`) actions or resources in IAM policies.
- [ ] New permissions are scoped to specific ARNs.
- [ ] Any cross-account access change is called out explicitly.

## Data handling

- [ ] No PHI/PII added to logs, metrics, or exported events.
- [ ] Encryption at rest/in transit is unchanged or strengthened — never weakened.

## Verification

- [ ] `cdk synth` succeeds.
- [ ] `cdk diff` reviewed and the output summarized for the human.
- [ ] Tests added/updated and passing.

## Sign-off

- [ ] Diff + blast radius summarized for human approval.
- [ ] No `cdk deploy` or `aws` mutation run without an explicit go-ahead.
