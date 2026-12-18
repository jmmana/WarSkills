# Approved verbs

Function names are an approved verb plus an object: `parseConfig`, `validate_tax_id`, `BuildReport`. `scripts/check-names.sh` reads the first table below, so keep one verb per row in the form `| `verb` | meaning |`.

## Approved verbs

| Verb | Meaning |
|---|---|
| `get` | Return a value that already exists, cheaply and without side effects |
| `set` | Assign a value to a known place |
| `find` | Search; may return nothing |
| `search` | Query a larger collection with criteria |
| `list` | Return several items of one kind |
| `fetch` | Retrieve from a remote source (network, database) |
| `load` | Read from storage into memory |
| `read` | Read raw data from a file or stream |
| `write` | Write raw data to a file or stream |
| `save` | Persist domain data |
| `store` | Put into a cache or store |
| `create` | Make a new entity or resource |
| `build` | Assemble a value from parts |
| `generate` | Produce output from rules or a template |
| `add` | Append to a collection |
| `remove` | Take out of a collection |
| `delete` | Destroy permanently |
| `update` | Change an existing entity |
| `apply` | Put a change or rule into effect |
| `parse` | Turn text into structured data |
| `format` | Turn data into text for people |
| `serialize` | Turn an object into a transport format |
| `deserialize` | Turn a transport format into an object |
| `encode` | Convert to an encoded form |
| `decode` | Convert from an encoded form |
| `convert` | Change one type or unit into another |
| `transform` | Reshape data |
| `normalize` | Bring data to a canonical form |
| `sanitize` | Strip unsafe content |
| `escape` | Make text safe for a target syntax |
| `validate` | Check input and report problems |
| `verify` | Confirm a claim (signature, checksum) |
| `check` | Inspect and return a result |
| `assert` | Fail loudly when a condition is false |
| `ensure` | Make a condition true, or fail |
| `compute` | Calculate a derived value |
| `calculate` | Compute from numbers |
| `count` | Return how many |
| `compare` | Order or diff two values |
| `match` | Test against a pattern |
| `filter` | Keep items that satisfy a rule |
| `select` | Pick items or fields |
| `sort` | Order items |
| `group` | Bucket items by key |
| `merge` | Combine several values into one |
| `split` | Divide one value into parts |
| `join` | Concatenate with a separator |
| `map` | Apply a function to each item |
| `extract` | Pull a part out of a whole |
| `collect` | Gather items from many places |
| `resolve` | Turn a reference into the real thing |
| `register` | Add to a registry |
| `unregister` | Remove from a registry |
| `render` | Produce visible output |
| `show` | Make visible |
| `hide` | Make not visible |
| `open` | Begin using a resource |
| `close` | Finish using a resource |
| `start` | Begin a process |
| `stop` | End a process |
| `run` | Execute a task |
| `execute` | Execute a command or plan |
| `send` | Transmit a message |
| `receive` | Accept a message |
| `publish` | Make available to others |
| `subscribe` | Listen for events |
| `emit` | Raise an event |
| `dispatch` | Route an action to a handler |
| `connect` | Open a link |
| `disconnect` | Close a link |
| `copy` | Duplicate |
| `move` | Relocate |
| `rename` | Change a name |
| `sync` | Make two places agree |
| `refresh` | Reload a stale value |
| `retry` | Repeat after failure |
| `wait` | Pause until a condition |
| `log` | Record a diagnostic message |
| `track` | Record an analytics event |
| `measure` | Take a metric |
| `initialize` | Prepare for first use |
| `reset` | Return to the initial state |
| `clear` | Empty |
| `toggle` | Flip between two states |
| `enable` | Turn on |
| `disable` | Turn off |
| `to` | Conversion, as in `toJson` (object is the target type) |
| `from` | Conversion, as in `fromJson` (object is the source type) |
| `is` | Boolean question about state |
| `has` | Boolean question about ownership |
| `can` | Boolean question about permission or ability |
| `should` | Boolean question about a decision |

## Verbs to avoid

| Verb | Why | Use instead |
|---|---|---|
| `do` | Says nothing | The real action |
| `process` | Hides what happens | `parse`, `transform`, `apply` |
| `manage` | Hides what happens | Split into specific verbs |
| `handle` (alone) | No object, no meaning | `handleLoginError`, or `dispatch`, `resolve` |
| `perform` | Filler | `run`, `execute` |
| `make` | Vague | `create`, `build` |
| `change` | Vague | `update`, `rename`, `convert` |
| `fix` | Names the intent, not the action | The action that fixes |
| `stuff`, `thing`, `data` as the object | Says nothing | The real noun |

Add a verb only when none above fits, and add it to the first table so the script accepts it.
