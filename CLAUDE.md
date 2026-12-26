# Engineering standards

- **Comments:** only for what code cannot say: the reason behind a surprising choice, a system interface's quirk, a hidden constraint.
- **Tests:** keep the suite small and fast. Test only logic with real branching, through the module's interface, one test per behaviour. Read the existing tests first and add only a scenario they miss. Glue code, views and accessors go untested.
- **Modules:** deep, meeting through protocols and plain value types.
- **Layers:** import only along the arrows in `README.md`'s architecture diagram; `scripts/check.sh` fails otherwise. Interface code knows nothing about how readings are collected.
- **Extension:** a new reading, page or theme is a new module registered in one place. If it needs edits elsewhere, fix the boundary.
- **Files:** one primary type per file, named after it. Folders go by layer, then feature.
- **Names:** use the domain's words. Wanting `Manager`, `Helper` or `Utils` means the type's responsibility is still unidentified; find it and name that.
- **Upkeep:** every abstraction has a present use. Delete what your change orphans, unused parameters included.
