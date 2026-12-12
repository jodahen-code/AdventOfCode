# Lua — Quick Introduction & Links

A short, practical intro to Lua for solving Advent of Code puzzles.

## What is Lua?

- **Name:** *Lua* means "moon" in Portuguese.
- **Origin:** Created in 1993 in Brazil at PUC-Rio (Rio de Janeiro) by Roberto Ierusalimschy, Luiz Henrique de Figueiredo, and Waldemar Celes.
- **Kind of language:** A small, fast, lightweight **scripting** language designed to be **embedded** in other programs.
- **Typing:** Dynamically typed.
- **Paradigm:** Multi-paradigm — procedural by default, with first-class functions (so functional style works well), and simple object-oriented patterns via tables/metatables.
- **Execution model:** Lua source is **compiled to bytecode** and then run by the **Lua virtual machine (VM)**. When you run `lua script.lua`, compilation happens automatically before execution (so it feels like an interpreted scripting language, but it is bytecode-compiled under the hood).
- **Core data structure:** The **table** — Lua's only built-in compound data structure. It serves as array, map/dictionary, object, module namespace, and more.
- **Memory:** Automatic garbage collection.
- **Where you've seen it:** Neovim configuration/plugins, game scripting (World of Warcraft, Roblox, Love2D), embedded systems, Nginx/OpenResty, Redis scripting, and many C/C++ applications.

## Lua versions (quick note)

- **Lua 5.4** — current mainline release (integers, const/close variables, generational GC).
- **Lua 5.1 / LuaJIT** — still very common (LuaJIT is a fast JIT compiler; Neovim's Lua runtime is LuaJIT-compatible/5.1-style).

For Advent of Code, Lua 5.4 (or whatever `lua` on your system provides) is perfect.

## Install / Run (Arch Linux)

```bash
# Lua interpreter
sudo pacman -S lua

# Optional: LuaJIT (fast JIT implementation, Lua 5.1 compatible)
sudo pacman -S luajit

# Optional: LuaRocks (package manager for Lua modules)
sudo pacman -S luarocks
```

Run a script:

```bash
lua solution.lua
luajit solution.lua   # if using LuaJIT
```

Start an interactive REPL:

```bash
lua
```

## A tiny taste of Lua

```lua
-- variables (local is preferred)
local name = "Advent of Code"
local year = 2024
local ready = true

-- a table used as a list (arrays are 1-indexed!)
local nums = {10, 20, 30}
print(nums[1]) -- 10

-- a table used as a map
local point = {x = 3, y = 4}
print(point.x, point["y"])

-- function
local function add(a, b)
  return a + b
end

-- loop
for i = 1, #nums do
  print(i, nums[i])
end

-- iterate a map
for k, v in pairs(point) do
  print(k, v)
end

-- string formatting
print(string.format("Hello %s %d", name, year))
```

Things to keep in mind coming from other languages:
- **1-based indexing** for arrays/lists.
- `nil` means "no value" (and missing table keys return `nil`).
- Only `false` and `nil` are falsy; `0` and `""` are truthy.
- Variables are **global by default** — use `local` almost always.
- Strings are immutable; concatenate with `..` (e.g. `"a" .. "b"`).
- No built-in `continue`; use patterns like `goto` (Lua 5.2+) or structure the loop differently.
- Tables are passed by reference.

## Helpful links

### Official
- [Lua official website](https://www.lua.org/) — home of the language.
- [Lua 5.4 Reference Manual](https://www.lua.org/manual/5.4/) — the definitive reference (dense but precise).
- [Lua documentation page](https://www.lua.org/docs.html) — manuals, books, papers.
- [About Lua](https://www.lua.org/about.html) — history and design philosophy.

### Learn
- [Programming in Lua (1st edition, free online)](https://www.lua.org/pil/contents.html) — by Roberto Ierusalimschy; written for Lua 5.0 but the fundamentals are excellent. (Later editions are books for newer Lua versions.)
- [Learn Lua in Y Minutes](https://learnxinyminutes.com/lua/) — fast syntax/feature tour.
- [Lua Users Wiki](http://lua-users.org/wiki/) — tutorials, snippets, patterns.
- [Lua Tutorial (lua-users wiki)](http://lua-users.org/wiki/LuaTutorial) — beginner-friendly tutorial.

### Practice / reference
- [Exercism — Lua track](https://exercism.org/tracks/lua) — practice exercises with mentoring/community solutions.
- [LuaRocks](https://luarocks.org/) — package manager / module repository.
- [Awesome Lua](https://github.com/LewisJEllis/awesome-lua) — curated list of Lua packages and resources.

### Neovim-adjacent (familiar territory)
- [Lua-guide (Neovim)](https://neovim.io/doc/user/lua-guide.html) — useful if you already know Lua from nvim configs (`:help lua-guide` inside Neovim).
- [Lua standard library quick ref (lua-users)](http://lua-users.org/wiki/StringLibraryTutorial) — handy string library tutorial (strings are very useful for AoC parsing).

### Advent of Code
- [Advent of Code](https://adventofcode.com/) — the puzzles themselves.
- [Advent of Code — About / FAQ](https://adventofcode.com/about) — rules, tips (including "don't publish inputs").

## Useful Lua stdlib for AoC

- `io.open` / `file:read("*a")` / `file:lines()` — reading input files.
- `string.match`, `string.gmatch`, `string.find`, `string.sub`, `string.format` — parsing.
- `string.gmatch` is great for extracting numbers: `for n in line:gmatch("%-?%d+") do ... end`.
- `table.insert`, `table.remove`, `table.sort`, `table.concat` — list operations.
- `math.floor`, `math.abs`, `math.min`, `math.max`, `math.huge` — math helpers.
- `tonumber`, `tostring`, `type` — conversions/checks.

## Tips for AoC in Lua

- Keep a small `template/` and copy it per day (see this workspace's `template/`).
- Use `local` everywhere to avoid accidental globals.
- For sets/maps, use tables: `seen[key] = true`.
- For queues, a simple `{}` with head/tail indices is easy and fast enough.
- Lua has no built-in `split`; a small helper using `string.gmatch` goes a long way.
- When performance matters (rare in AoC with Lua), prefer LuaJIT or rethink the algorithm first.

Happy hacking — and enjoy Lua. 🌙
