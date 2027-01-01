# Crescent language reference

This page covers the whole language as it stands today. For a gentler
introduction, start with [Getting started](getting-started.md).

## Program shape

A program is one or more `.cres` files. At the top level a file holds only:

- `fn` functions,
- `type` record definitions,
- `let` global variables,
- `on` chat handlers.

Execution starts at `fn main()`. Statements end at the end of a line; use `;`
to put several on one line. Comments start with `//`.

## Types

| Type | Meaning |
| --- | --- |
| `num` | 64-bit signed integer |
| `bool` | `true` or `false` |
| `text` | A string of bytes |
| `list[T]` | A growable list of `T` |
| `map[T]` | A map from `text` keys to `T` values |
| record types | Made with `type` |
| `user`, `room`, `message` | Built-in chat records |

There is no `null`. Integer division truncates toward zero: `7 / 2` is `3` and
`-7 % 3` is `-1`.

Time literals are numbers of seconds: `30s`, `10m` (600), `2h` (7200).

## Variables

```crescent
let count = 0              // type taken from the value
let names: list[text] = [] // an empty list or map needs its type
count += 1                 // also -=
```

## Text

```crescent
let who = "world"
print("hello {who}, 1 + 1 = {1 + 1}")   // interpolation
print("braces \{like this\}")           // literal braces
let s = "ab" + "cd"
print(s[0])                              // "a" (indexing text gives text)
```

Text compares with `==`, `!=`, `<` and friends. The operators
`starts with`, `ends with` and `contains` read like English:

```crescent
if msg starts with "!" and not (msg contains "spam") { ... }
```

`contains` also works on lists: `[1, 2, 3] contains 2`.

## Functions

```crescent
fn area(w: num, h: num) -> num {
    return w * h
}

fn greet(name: text) {
    print("hi {name}")
}
```

Parameters and return types are written out. A function without `-> type`
returns nothing.

## Control flow

```crescent
if x > 10 { ... } else if x > 5 { ... } else { ... }

while n < 3 { n += 1 }

for i in 0..5 { ... }        // 0, 1, 2, 3, 4
for item in some_list { ... }
for key in some_map { ... }  // map keys

break
continue
```

Logic uses words: `and`, `or`, `not`.

## Records

```crescent
type Point { x: num, y: num }

let p = Point { x: 3, y: 4 }
p.x = 5
print(p)          // Point {x: 5, y: 4}
```

## Lists and maps

```crescent
let xs = [3, 1, 2]
push(xs, 9)
print(xs[0])
print(pop(xs))

let m = {"a": 1, "b": 2}
m["c"] = 3
print(has(m, "b"))
remove(m, "b")
print(keys(m))
```

Reading a list index that does not exist, or a map key that is not there,
stops the program with a runtime error that names the line.

## Chat handlers

Handlers run when a chat event arrives.

```crescent
on message(msg) { ... }                 // every message
on message(msg) in "lobby" { ... }      // only in one room
on command "roll" (msg, args) { ... }   // messages starting with !roll
on join(u, r) { ... }
on leave(u, r) in "lobby" { ... }
```

- `msg` is a `message`: `msg.text`, `msg.user`, `msg.room`, `msg.mention`
  (the first `@name` in the text).
- `user` has `name`, `rank` and `id`. `room` has `name` and `id`.
- `args` in a command handler is a `list[text]` of the words after the command.

Actions inside handlers:

| Call | Does |
| --- | --- |
| `reply(text)` | Send to the room the message came from |
| `send(room_name, text)` | Send to a named room |
| `mute(user_name, seconds)` | Mute a user |
| `kick(user_name)` | Kick a user |

Acting out a conversation (for testing handlers):

| Call | Does |
| --- | --- |
| `new_user(name, rank)` | Make a `user` |
| `new_room(name)` | Make a `room` |
| `enter(user, room)` / `exit(user, room)` | Fire `join` / `leave` |
| `deliver(user, room, text)` | Fire `message` and `command` handlers |

In this version the chat actions print what they do (for example
`[lobby] bot: hi ada`), so handlers can be written and tested with the built-in
conversation calls. Connecting handlers to a live chat server is up to the
program.

## Memory: arenas

There is no garbage collector. Long-running programs can wrap each unit of
work in an arena:

```crescent
for i in 0..30000 {
    arena_begin()
    handle_one(i)
    arena_end()
}
```

Everything made between `arena_begin()` and `arena_end()` is freed in one go,
except values stored into longer-lived places (globals and what they hold),
which are copied out automatically. Loop bodies that build text already get
this treatment on their own. Handlers run in their own arena too.

## Built-in functions

**Output and the program**

| Function | Returns | Notes |
| --- | --- | --- |
| `print(value)` | | Any value, followed by a newline |
| `eprint(value)` | | Same, to stderr |
| `args()` | `list[text]` | Command-line arguments, without the program name |
| `quit(code)` | | Exit with a status code |
| `assert(cond)` / `assert(cond, text)` | | Stop with a message if `cond` is false |
| `clock()` | `num` | Monotonic time in microseconds |

**Text**

| Function | Returns |
| --- | --- |
| `len(t)` | length in bytes |
| `upper(t)`, `lower(t)`, `trim(t)` | `text` |
| `split(t, sep)` | `list[text]` (with `""` as `sep`, splits on runs of spaces) |
| `join(list, sep)` | `text` |
| `slice(t, start, end)` | `text` |
| `find(t, part)`, `find(t, part, from)` | position, or `-1` |
| `replace(t, old, new)` | `text` |
| `repeat(t, n)` | `text` |
| `html(t)` | `text` with `< > & " '` escaped |
| `str(value)` | `text` |
| `to_num(t)` | `num` (`0` when it is not a number) |
| `code(t, i)` | byte value at position `i` |
| `chr(n)` | one-byte `text` |

**Numbers**

`abs(n)`, `min(a, b)`, `max(a, b)`, and bit operations `shl(a, n)`,
`shr(a, n)`, `band(a, b)`, `bor(a, b)`, `bxor(a, b)`.

**Lists and maps**

`len`, `push(list, item)`, `pop(list)`, `has(map, key)`, `remove(map, key)`,
`keys(map)`.

**Files**

`read_file(path)` returns `text`; `write_file(path, text)` writes it. For more
(checking if a file exists, listing folders) use `lib/fs.cres`.

**Unix sockets**

`sock_listen(path)`, `sock_connect(path)`, `sock_accept(fd)`,
`sock_read(fd, max)`, `sock_write(fd, text)`, `sock_close(fd)`.

## Standard library

Files in `lib/` are compiled together with your program:

```sh
crescentc app.cres lib/fs.cres -o app
```

| File | Contents |
| --- | --- |
| `lib/fs.cres` | `file_exists`, `is_file`, `is_dir`, `fs_is_symlink`, `fs_size`, `fs_mtime`, `writable`, `file_read`, `list_dir`, `sort_texts`, `glob_dirs` |
| `lib/net.cres` | TCP (`tcp_listen`, `tcp_connect`, ...; listens on 127.0.0.1 unless `CR_BIND` is set), `env`, `now_unix`, `random_bytes`, `hex` |
| `lib/crypto.cres` | `sha256`, `sha1`, `blake2b`, `argon2id_hash`, `argon2id_verify`, `b64_encode`, `b64_decode`, `ct_eq` (needs `lib/crypto_consts.cres`) |

## Unsafe code

A file whose first line is exactly `// crescent: unsafe` may use the low-level
memory and system-call built-ins that the runtime and standard library are
written with. Ordinary programs never need this.

## Compiler usage

```
crescentc FILE.cres... [-o OUT] [--rt RUNTIME.cres] [--map SYMBOLS.txt]
```

- `-o OUT` names the executable (default `a.out`).
- `--rt` builds with a different copy of the runtime instead of the one built
  into the compiler.
- `--map FILE` also writes a list of the program's symbols to FILE.
