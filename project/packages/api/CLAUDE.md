# packages/api/ — Python conventions

- Manage envs/deps with **uv**. Modern typing as standard — builtin generics
  (`list[str]`), `X | None` unions, `Self`, `Protocol`/`TypedDict` over loose
  dicts. No `typing.List`/`Optional` in new code.
