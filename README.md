# Crescent

Crescent is a small, statically typed programming language that compiles
straight to Linux x86-64 executables. The compiler, `crescentc`, is written in
Crescent itself and builds itself. It writes ELF files byte by byte and talks
to the kernel with raw system calls, so there is no C, no Rust, no LLVM, no
assembler, no linker and no libc anywhere in the chain.

Crescent was made with chat servers in mind. Chat handlers (`on message`,
`on command`, `on join`) are part of the language, and memory is managed with
arenas instead of a garbage collector.

```crescent
fn main() {
    print("Hello, world!")
}
```

```
$ bin/crescentc examples/hello.cres -o hello
$ ./hello
Hello, world!
```

## What you need

- Linux on an x86-64 (64-bit Intel or AMD) machine.
- Nothing else. `crescentc` is a single static executable with its runtime
  built in.

Crescent does not run on macOS, Windows or ARM (such as a Raspberry Pi or an
Apple Silicon Mac). On Windows, WSL works.

## Install

```sh
git clone https://github.com/nocturnaugust/Crescent.git
cd crescent
bin/crescentc examples/hello.cres -o hello && ./hello
```

To run `crescentc` from anywhere, copy it into a folder on your `PATH`:

```sh
mkdir -p ~/.local/bin
cp bin/crescentc ~/.local/bin/
crescentc           # with no arguments it prints its usage line
```

## Build and run

```sh
crescentc program.cres -o program     # compile
./program                             # run
crescentc a.cres b.cres -o app        # several files make one program
```

The standard library lives in `lib/` as plain Crescent files. To use one, list
it next to your own file:

```sh
crescentc examples/sha256.cres lib/crypto.cres lib/crypto_consts.cres lib/net.cres -o sha256
./sha256 abc
```

## A taste of the language

```crescent
type Book { title: text, pages: num }

fn main() {
    let shelf: list[Book] = []
    push(shelf, Book { title: "Dune", pages: 412 })
    push(shelf, Book { title: "Hyperion", pages: 482 })

    let total = 0
    for b in shelf { total += b.pages }
    print("{len(shelf)} books, {total} pages")
}
```

Chat handlers are built in:

```crescent
on command "roll" (msg, args) {
    reply("{msg.user.name} rolled the dice")
}
```

## Documentation

- [Getting started](docs/getting-started.md): install, your first programs and
  how the pieces fit together.
- [Language reference](docs/language.md): types, syntax and every built-in
  function.
- [Examples](examples/): small programs you can build and run.

## Repository layout

| Path | What it is |
| --- | --- |
| `bin/crescentc` | The compiler, ready to run |
| `compiler/` | The compiler's source, in Crescent |
| `lib/rt.cres` | The runtime (built into the compiler) |
| `lib/` | Standard library: files, sockets, crypto |
| `examples/` | Small example programs with their expected output |
| `tests/` | The language test suite |
| `tools/` | Helper scripts |

## Tests

```sh
sh tests/run.sh         # every language test
sh examples/run.sh      # every example, checked against its .out file
sh tests/selfhost.sh    # rebuild the compiler with itself and check it is stable
```

## How it builds itself

`bin/crescentc` is a seed: a copy of the compiler that was built by the
compiler. `tests/selfhost.sh` rebuilds the compiler from `compiler/` and
`lib/rt.cres` several times and checks that two builds in a row come out byte
for byte the same. The seed in this repository is that fixed point, so the
binary matches the source you can read.

After changing `compiler/` or `lib/rt.cres`, install your new compiler with:

```sh
sh tests/selfhost.sh --install
```

## Status

Crescent is young and experimental. It works, it builds itself and it has a
test suite, but expect rough edges and missing features. Error messages point
at a file and line, and programs stop with a clear message on runtime errors
such as division by zero or an index out of range.

## License

Crescent is released under the [MIT License](LICENSE).
