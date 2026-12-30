# Wheel of Pain Lua conventions

Apply these rules to new code and modules touched by B12. Keep formatting-only changes separate from structural edits.

## Naming and layout

- Use PascalCase for module files, modules and new public functions, camelCase for locals and parameters,
  and UPPER_SNAKE_CASE for constants. Start boolean names with is, has, can or should.
- Use four spaces, a 120-character line limit, spaces around operators and after commas.
  Expand branches and loops across lines. Choose descriptive English identifiers.
- Preserve existing entry points such as `W.myName()` while migrating callers.

## Module boundaries

- Use Lua 5.1 and the addon table passed through `...`. Keep helpers local and expose only needed operations.
  Load dependencies before consumers in the TOC and test fixtures.
- Prefer simple tables and functions. Use early returns and name domain constants with their units.
- Explain non-obvious decisions in English. Use LuaLS annotations for important arguments, return values
  and shared data structures. Distinguish invalid input, missing values and zero.
- For example, `Group.GetSenderKey` normalizes spelling. The caller still checks roster membership.

## Verification

Run `./Tests/Test.ps1` and `node Tests/preview.cjs` before and after each extraction. Preserve protocol 6,
wheel codes and saved settings. Check the TOC order when moving code. Keep the current release as a reference.

EditorConfig covers indentation. StyLua, Luacheck and Lua Language Server are optional. Evaluate formatting
on individual modules and configure WoW globals before enabling lint checks across the addon.
