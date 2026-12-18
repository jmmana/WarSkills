# Example: reviewing a diff for naming

## Before

`src/utils.ts` (new in the pull request):

```ts
export const MAX = 5;

export function process(cfg: Config, usr: User) {
  const tmp = load(cfg);
  const active = usr.isOnline;
  return tmp;
}
```

## Run the check

```
$ scripts/check-names.sh --base main
src/utils.ts:3: banned-abbreviation: error: "cfg" in ... (and "usr", "tmp")
src/utils.ts:3: verb-list: warning: "process" is a bare vague verb; use approved verb + object
src/utils.ts:5: boolean-name: error: boolean "active" must read as a question: is/has/can/should
src/utils.ts:3: doc-comment: warning: function "process" has no one-line doc comment
```

(Output is illustrative and shortened.)

## After

`src/load-user-settings.ts`:

```ts
const MAX_RETRIES = 5;

/** Loads the settings of a user and retries on failure. */
export function loadUserSettings(config: Config, user: User) {
  const settings = load(config, MAX_RETRIES);
  const isActive = user.isOnline;
  return isActive ? settings : undefined;
}
```

What changed and why:

| Before | After | Rule |
|---|---|---|
| `utils.ts` | `load-user-settings.ts` | One function per file, file named after it |
| `process` | `loadUserSettings` | Approved verb plus object |
| `cfg`, `usr`, `tmp` | `config`, `user`, `settings` | Full words |
| `active` | `isActive` | Boolean reads as a question |
| `MAX` | `MAX_RETRIES` | Constant says what it limits |
| (none) | JSDoc line | One-line doc comment |

If `process` had been part of the public API, keep it as a deprecated alias that calls `loadUserSettings` and remove it only in the next major version.
