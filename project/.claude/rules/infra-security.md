---
paths:
  - "**/cdk.json"
  - "**/app.py"
  - "**/stacks/**"
  - "**/*_stack.py"
  - "**/iam/**"
  - "**/policies/**/*.json"
---

# Infrastructure & IAM security

`paths`-scoped: these constraints load only when Claude reads a CDK/IAM/infra file
matching the globs above — so the policy travels with the *files*, across every
package, regardless of which directory's CLAUDE.md is active. This is the
auto-injected counterpart to the `safe-aws-change` skill (which is the procedure
you run on demand).

- **Least privilege.** No wildcard (`*`) IAM actions or resources. Scope every
  statement to specific actions and specific ARNs.
- **No inline secrets.** Pull credentials from Secrets Manager / SSM Parameter
  Store at runtime; never hard-code them or bake them into env defaults.
- **Encryption is non-negotiable.** Encrypt at rest (KMS) and in transit; never
  downgrade an existing encryption setting.
- **Tag every resource** with owner, environment, and data-classification tags.
- **Cross-account access is a review gate.** Any trust-policy or cross-account
  grant must be called out explicitly in the change summary.
- Default to `RemovalPolicy.RETAIN` for stateful resources (data stores, logs).
