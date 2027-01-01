# Getting started with Crescent

This guide takes you from a fresh download to writing your own programs. It
assumes you can open a terminal on Linux. You do not need to know assembly or
how compilers work.

## 1. Check your machine

Crescent makes programs for Linux on x86-64 (64-bit Intel or AMD). Check with:

```sh
uname -sm
```

You should see `Linux x86_64`. On Windows, use WSL. macOS and ARM machines are
not supported yet.

## 2. Get Crescent

```sh
git clone https://github.com/nocturnaugust/Crescent.git
cd crescent
```

There is nothing to build and nothing else to install. The compiler is ready
in `bin/crescentc`.

Optionally, put it on your `PATH` so you can type `crescentc` anywhere:

```sh
mkdir -p ~/.local/bin
cp bin/crescentc ~/.local/bin/
```

(If `crescentc` is still "not found", add `export PATH="$HOME/.local/bin:$PATH"`
to your `~/.bashrc` and open a new terminal.)

The rest of this guide runs commands from inside the `crescent` folder and
uses `bin/crescentc`.

## 3. Hello, world

Make a file called `hello.cres`:

```crescent
fn main() {
    print("Hello, world!")
}
```

Compile it and run it:

```sh
bin/crescentc hello.cres -o hello
./hello
```

```
Hello, world!
```

`hello` is a normal Linux program. You can copy it to another x86-64 Linux
machine and run it there; it needs nothing installed.

Every program starts at `fn main()`. If you leave out `-o`, the program is
written to `a.out`.

## 4. Variables and text

```crescent
fn main() {
    let name = "Ada"
    let year = 1843
    print("{name} wrote the first program in {year}")
    year += 1
    print(year)
}
```

- `let` makes a variable. Its type comes from the value.
- Put any expression inside `{ }` in text and it is turned into text for you.
- `print` prints any value: numbers, text, lists, maps and records.

## 5. Functions, conditions and loops

```crescent
fn fizzbuzz(n: num) -> text {
    if n % 15 == 0 { return "FizzBuzz" }
    if n % 3 == 0 { return "Fizz" }
    if n % 5 == 0 { return "Buzz" }
    return "{n}"
}

fn main() {
    for i in 1..16 {
        print(fizzbuzz(i))
    }
}
```

- Parameters and return values have types: `num`, `text`, `bool`, and so on.
- `for i in 1..16` counts from 1 up to 15 (the end is not included).
- `while`, `break` and `continue` work the way you would expect.
- `and`, `or` and `not` are words, not symbols.

## 6. Lists, maps and records

```crescent
type Book { title: text, pages: num }

fn main() {
    let shelf: list[Book] = []
    push(shelf, Book { title: "Dune", pages: 412 })
    push(shelf, Book { title: "Neuromancer", pages: 271 })

    let total = 0
    for b in shelf { total += b.pages }
    print("{len(shelf)} books, {total} pages")

    let ages: map[num] = {}
    ages["ada"] = 36
    print(has(ages, "ada"))
}
```

- An empty list or map needs its type written out, like `list[Book]`.
- Map keys are always text. `map[num]` means "text keys, number values".
- `type` makes a record. Fields are read and changed with a dot.

## 7. Chat handlers

Crescent was built for chat servers, so handlers are part of the language:

```crescent
on message(msg) {
    if msg.text contains "hello" {
        reply("hi {msg.user.name}")
    }
}

on command "roll" (msg, args) {
    reply("{msg.user.name} rolled the dice")
}

fn main() {
    let ada = new_user("ada", 10)
    let lobby = new_room("lobby")
    enter(ada, lobby)
    deliver(ada, lobby, "hello everyone")
    deliver(ada, lobby, "!roll")
}
```

```
[lobby] bot: hi ada
[lobby] bot: ada rolled the dice
```

`new_user`, `new_room`, `enter` and `deliver` let a program act out a
conversation, which is how you test handlers. See
[examples/chatbot.cres](../examples/chatbot.cres) for more.

## 8. Using the standard library

Library files in `lib/` are ordinary Crescent source. List the ones you need
when you compile:

```sh
bin/crescentc examples/sha256.cres lib/crypto.cres lib/crypto_consts.cres lib/net.cres -o sha256
./sha256 abc
```

| File | Gives you |
| --- | --- |
| `lib/fs.cres` | `file_exists`, `is_file`, `is_dir`, `fs_size`, `fs_mtime`, `file_read`, `list_dir` |
| `lib/net.cres` | TCP (127.0.0.1 unless `CR_BIND` is set), `env`, `now_unix`, `random_bytes`, `hex` |
| `lib/crypto.cres` + `lib/crypto_consts.cres` | `sha256`, `sha1`, `blake2b`, Argon2id, base64, constant-time compare |

## 9. When something goes wrong

Compile errors name the file and line:

```
hello.cres:2: error: unknown name 'nope'
```

Runtime errors stop the program with the line that failed:

```
runtime error (line 3): list index 5 out of range (len 2)
```

## 10. Next steps

- Read the [language reference](language.md) for every type and built-in.
- Build and run everything in [examples/](../examples/): `sh examples/run.sh`.
- Read the tests in `tests/` to see more of the language in action.
