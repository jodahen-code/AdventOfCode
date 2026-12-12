# Advent of Code (Lua)

A workspace for solving [Advent of Code](https://adventofcode.com/) puzzles in **Lua**.

## Structure

```text
.
├── README.md            # This file
├── lua-intro.md         # Short Lua intro + useful links
├── template/            # Copy this for a new day
│   ├── solution.lua     # Starter solution script
│   ├── input.txt        # Your puzzle input (do not commit/share)
│   └── example.txt      # Example input from the puzzle description
├── 2015/                # Puzzles by year (create more years as needed)
│   └── day01/
│       ├── solution.lua
│       ├── input.txt
│       └── example.txt
└── 2024/
    └── day01/
        └── ...
```

## Workflow

1. Create a day folder (copy the template):

   ```bash
   cp -r template 2024/day01
   ```

2. Paste the puzzle input into `2024/day01/input.txt` and the example into `example.txt`.

3. Run the solution:

   ```bash
   cd 2024/day01
   lua solution.lua
   ```

4. Iterate on `parse`, `part1`, and `part2`.

## Conventions

- **One folder per day:** `YYYY/dayNN/` (zero-padded day number, e.g. `day01`).
- **Keep inputs local:** AoC asks that you don't publish your personal puzzle inputs.
- **No solutions in the template:** `template/` stays generic.
- **Prefer `local`:** avoid accidental globals in Lua.

## Useful commands

```bash
# run a solution
lua solution.lua

# run with LuaJIT (if installed)
luajit solution.lua

# interactive REPL
lua
```

## Notes

- See [`lua-intro.md`](./lua-intro.md) for a quick language intro and learning links.
- You can add more year folders anytime (`2016/`, `2023/`, etc.).
