---
title: Your first native app
description: Vendor Alicorn, build an external Odin application, and open a native window.
---

Your application keeps its own directory and vendors Alicorn at `vendor/alicorn`. Install the [system requirements](/docs/getting-started/requirements/) first, then run every command below from your application directory.

## Obtain Alicorn

Clone it and note the revision you are building against:

~~~sh
git clone https://github.com/Carnival-Science/Alicorn.git vendor/alicorn
git -C vendor/alicorn rev-parse HEAD
~~~

A reduced source archive without the maintainer tree is also available. No release carries it yet: v0.2.4 predates it. See [Getting Started](https://github.com/Carnival-Science/Alicorn/blob/master/docs/getting-started.md#2-obtain-the-source) for downloading, verifying and extracting it to the same path.

## Create an application

Save this as `main.odin`. State is ordinary Odin data, and the render procedure describes the interface:

~~~odin
package main

import "core:fmt"
import ui "alicorn:ui"

App :: struct { count: int }

render :: proc(app: ^App, ctx: ^ui.UI) {
    if ui.column(ctx, padding=24, gap=12) {
        ui.text(ctx, "Hello, Alicorn", size=24)
        // One control at a stable call site needs no explicit key.
        if ui.button(ctx, fmt.tprintf("Count: %d", app.count)) {
            app.count += 1
        }
    }
}

main :: proc() {
    app := App{}
    ui.run(&app, render, title="Hello", width=720, height=480)
}
~~~

One control at a stable call site needs no key, even though its label changes. Repeated helpers and rows that reorder do; see [stable identity](https://github.com/Carnival-Science/Alicorn/blob/master/docs/guide.md#give-repeated-data-stable-identity).

## Build and run

~~~sh
./vendor/alicorn/tools/run.sh main.odin
./vendor/alicorn/tools/build.sh main.odin --release
~~~

~~~powershell
./vendor/alicorn/tools/run.ps1 ./main.odin
./vendor/alicorn/tools/build.ps1 ./main.odin -Release
~~~

The executable goes under `build/`. The first build downloads and verifies the pinned AccessKit dependency; later builds use the local cache and work offline.

## Test what the user can read

Save this as `main_test.odin` and run `./vendor/alicorn/tools/test.sh .`:

~~~odin
package main

import "core:testing"
import testui "alicorn:testui"

@(test)
test_count_is_readable_in_a_small_window :: proc(t: ^testing.T) {
    app := App{}
    h, status := testui.open(&app, render, width=430, height=540)
    defer testui.close(&h)
    if !testing.expect_value(t, status, testui.Status.Ok) { return }

    button := testui.find(&h, {role=.Button, match_role=true})
    defer testui.destroy_find_result(&button)
    testing.expect_value(t, testui.click(&h, &button.element), testui.Status.Ok)

    // Query again after input, then check the glyphs, not only the name.
    counted := testui.find(&h, {name="Count: 1", match_name=true})
    defer testui.destroy_find_result(&counted)
    visible := testui.expect_visible_text(&h, &counted.element, "Count: 1")
    testing.expect(t, visible.ok, testui.visible_text_diagnostic(visible))
}
~~~

A published string can still be clipped or scrolled out of view. Use `expect_visible_text` for anything the user must be able to read, at your smallest window and largest text.

## Where to go next

- [Grow the application](https://github.com/Carnival-Science/Alicorn/blob/master/docs/getting-started.md#5-grow-the-application): which complete example answers each next need
- [Recording Review](https://github.com/Carnival-Science/Alicorn/tree/master/examples/20_responsive_overlays): compact layout, a menu and a confirmation dialog
- [Portable Lifetime](https://github.com/Carnival-Science/Alicorn/tree/master/examples/21_portable_lifetime): async results and the browser
- [Consumer guide and packaging](https://github.com/Carnival-Science/Alicorn/blob/master/docs/consumer.md)
- [Layout by constraints](/docs/guides/layout/)
- [Contribute to Alicorn](https://github.com/Carnival-Science/Alicorn/blob/master/docs/development.md)
