# Repository Guidelines

## Project Structure & Module Organization

This repository is a small macOS command-line image generator. The main implementation is `source_to_zhuyin_image.m`, an Objective-C source file that uses AppKit to render Chinese text with zhuyin annotations into a JPEG. `source.txt` is the default input sample, and `output-*.jpg` files are generated image artifacts. `Makefile` contains the build, run, and cleanup targets.

Keep new source files at the repository root unless the project grows enough to justify directories such as `src/`, `tests/`, or `fixtures/`. Do not commit generated binaries or generated images unless they are intentional examples. `examples/example.jpg` is the committed reference output image and may be updated when rendering changes intentionally.

## Build, Test, and Development Commands

- `make`: builds the `source_to_zhuyin_image` executable from `source_to_zhuyin_image.m`.
- `make run`: builds if needed, then runs `./source_to_zhuyin_image source.txt`.
- `./source_to_zhuyin_image input.txt`: runs the generator with an explicit input path and creates `output-yyyymmdd-random.jpg`.
- `make test`: runs the shell smoke tests in `tests/run_tests.sh`.
- `make clean`: removes the compiled executable, `output-*.jpg`, and legacy `output.jpg`.

The build depends on `clang`, Objective-C ARC, and the macOS AppKit framework, so it is intended for macOS.

## Coding Style & Naming Conventions

Use Objective-C conventions already present in `source_to_zhuyin_image.m`: 4-space indentation, braces on the same line, `static` helper functions, and descriptive PascalCase function names such as `ZhuyinForCharacter` and `DrawRuby`. Prefer Foundation/AppKit APIs over ad hoc parsing where appropriate.

Keep constants close to the rendering logic they affect unless reuse becomes clear. Use concise comments only for non-obvious rendering or transliteration behavior.

## Testing Guidelines

Run `make test` before committing changes. The current shell tests cover argument validation, helpful error output, generated filename format, and non-empty image generation. For transliteration changes, add or update sample lines in a temporary input file and run:

```sh
./source_to_zhuyin_image sample.txt
```

If tests are added later, prefer focused fixtures for pinyin-to-zhuyin conversion and smoke tests that verify image generation succeeds.

## Commit & Pull Request Guidelines

This directory does not include Git history, so no local commit convention can be inferred. Use short imperative commit subjects, for example `Fix neutral tone placement` or `Add sample input fixture`.

Pull requests should include a brief description, the commands run for verification, and before/after images or screenshots when rendering changes. Link related issues when available and call out any macOS or font assumptions.

## Agent-Specific Instructions

Keep edits scoped. Avoid rewriting the renderer unless the requested change requires it. Preserve the default `source.txt` to generated `output-*.jpg` workflow so `make run` remains a reliable smoke test.
