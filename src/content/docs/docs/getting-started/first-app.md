---
title: Your first native app
description: Obtain the reduced Alicorn source package, build an external Odin application, and open a native window.
---

Build an application against Alicorn's **reduced consumer source package**. You do not need a full Alicorn development checkout.

## Obtain Alicorn

Open the [Consumer source distribution workflow](https://github.com/Carnival-Science/Alicorn/actions/workflows/consumer-distribution.yml?query=branch%3Amaster) and download the `alicorn-consumer-source-<revision>.tar.gz` artifact and its `.sha256` sidecar from the latest successful run on `master`. Workflow artifacts are temporary (currently retained for 30 days). A published release with consumer assets is available from the [Alicorn releases page](https://github.com/Carnival-Science/Alicorn/releases); v0.2.4 predates this archive workflow and has no consumer asset.

Verify the archive before extracting it:

~~~sh
shasum -a 256 -c alicorn-consumer-source-<revision>.tar.gz.sha256
~~~

On Linux, use `sha256sum -c`. On Windows PowerShell, compare `(Get-FileHash -Algorithm SHA256 <archive>).Hash` with the digest in the sidecar.

Extract the archive. It creates an `alicorn/` directory:

~~~sh
mkdir alicorn-source
tar -xzf alicorn-consumer-source-<revision>.tar.gz -C alicorn-source
~~~

The archive manifest records the exact source revision and hashes of its contents. Read the [consumer guide](https://github.com/Carnival-Science/Alicorn/blob/master/docs/consumer.md) for dependency, optional-package, offline-build, and packaging details.

## Create an application

Keep your application in its own directory. This small example uses ordinary Odin state and Alicorn's `ui.run` host:

~~~odin
package main

import "core:fmt"
import ui "alicorn:ui"

App :: struct { count: int }

render :: proc(app: ^App, ctx: ^ui.UI) {
    if ui.column(ctx, padding=24, gap=12) {
        ui.text(ctx, "Hello, Alicorn", size=24)
        if ui.button(ctx, fmt.tprintf("Count: %d", app.count),
            key=ui.key_string("hello.increment")) {
            app.count += 1
        }
    }
}

main :: proc() {
    app := App{}
    ui.run(&app, render, title="Hello, Alicorn", width=720, height=480)
}
~~~

The stable Button key preserves its identity when the displayed count changes.

## Build and run

Set `ALICORN` to the extracted source directory and build from any working directory:

~~~sh
ALICORN=/path/to/alicorn-source/alicorn
mkdir -p my-app
# Save the Odin example above as my-app/main.odin.
sh "$ALICORN/tools/build_consumer.sh" --app "$PWD/my-app"
./my-app/build/my-app
~~~

The helper writes the executable to `my-app/build/my-app`. On Windows PowerShell:

~~~powershell
$Alicorn = 'C:\src\alicorn-source\alicorn'
New-Item -ItemType Directory -Force my-app | Out-Null
# Save the Odin example above as my-app/main.odin.
& (Join-Path $Alicorn 'tools\build_consumer.ps1') -App (Resolve-Path my-app)
.\my-app\build\my-app.exe
~~~

Install the native prerequisites first; see [system requirements](/docs/getting-started/requirements/). The first build downloads and verifies the pinned AccessKit dependency. Keeping the dependency cache makes subsequent builds work offline.

## Where to go next

- [Consumer guide and packaging](https://github.com/Carnival-Science/Alicorn/blob/master/docs/consumer.md)
- [Copyable components and authoring contract](https://github.com/Carnival-Science/Alicorn/blob/master/docs/consumer-component-authoring.md)
- [Consumer recipes](https://github.com/Carnival-Science/Alicorn/blob/master/docs/consumer-recipes.md)
- [Layout by constraints](/docs/guides/layout/)
- [Contribute to Alicorn](https://github.com/Carnival-Science/Alicorn/blob/master/docs/development.md)
