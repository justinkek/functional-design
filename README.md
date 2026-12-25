<h1 align="center">functional-design</h1>

<p align="center">what a person does and sees, in one format</p>

## 1. What it is

`rules/functional-page.md` states one format for a functional design: the value to the person, what they do and see, and the open questions. It goes to `.functional-design/<name>.md`, one file per piece of work.

`hooks/guard-functional-design.sh` keeps how it is built out of it. It reads the text a session is about to write and denies the write when a line names a file path, a code file, a call or a name written as code, or opens a block of code, naming each line it refused.

## 2. How it works

| File                               | When it runs              | What it does                                                            |
| ---------------------------------- | ------------------------- | ----------------------------------------------------------------------- |
| `rules/functional-design.md`       | session start             | points the session at `rules/functional-page.md`, by its installed path |
| `hooks/guard-functional-design.sh` | before an edit or a write | denies a write to a functional design that names how the work is built  |

The guard reads every line of a file under `.functional-design/`, and elsewhere the lines under `## Value to Business`, `## Functional Design` and `## Question Log`. Sketches and `mermaid`, `xml` and `text` blocks are not read, and neither is a link's address. It cannot see a step of building written in plain words, such as "the list is saved in a table". That stays a rule in the file.

## 3. Install

<!-- ai-plugin-sdk install -->

Copy/paste into your CLI prompt:

```text
Install the functional-design plugin from https://github.com/justinkek/functional-design, refer to the repo's INSTALL.md for instructions.
```

Or 🔗 [check the installation instructions](INSTALL.md).

See 🔗 [product compatibility](COMPATIBILITY.md) for what installation,
hooks and reloads support on each product and surface.

<!-- ai-plugin-sdk install end -->

## 4. Tests

    tests/run-tests

The plugin's own behaviour is above. The SDK's suite runs against it too:

    ../ai-plugin-sdk/tests/run-tests "$PWD"
