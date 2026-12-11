package demo_command_palette

import ui "alicorn:ui"
import palette "alikit:command_palette"

SAMPLE_ITEMS :: [2]palette.Item{
	{id=palette.Item_ID(1), title="Open File", description="Browse the workspace"},
	{id=palette.Item_ID(2), title="Build Project", keywords="compile"},
}

// Generated from the page's copyable implementation by scripts/gen-palette-demo.mjs.
App :: struct {
	palette_state: palette.State,
	items:   [2]palette.Item,
}

// Package-level, not a local of main: in the browser ui.run returns before the
// application runs, so the state must outlive main (it is harmless on native).
app: App

render :: proc(app: ^App, ctx: ^ui.UI) {
	_ = ui.text(ctx, "AliKit · Command Palette", size=24)
}

render_overlays :: proc(app: ^App, ctx: ^ui.UI) {
	if !app.palette_state.open { return }
	event := palette.build(ctx, &app.palette_state, app.items[:],
		ui.key_string("app-palette"),
		palette.Options{title="Example Actions"})
	if event.kind == .Activated {
		// Dispatch the stable ID in application code.
	}
}

on_key :: proc(app: ^App, rt: ^ui.Runtime, key: ui.Application_Key) -> bool {
	if !app.palette_state.open && key == .Open_Command_Palette {
		return palette.open_palette(&app.palette_state, rt)
	}
	return false
}

// The host calls on_stop once for a session that started, on native and in the
// browser. Release here; do not `defer` after ui.run, which the browser runs first.
stop :: proc(app: ^App) {
	palette.destroy(&app.palette_state)
}

run :: proc() {
	app = App{items=SAMPLE_ITEMS}
	if !palette.init(&app.palette_state) { return }
	ui.run(&app, render,
		title="AliKit Command Palette",
		width=760,
		height=520,
		on_stop=stop,
		on_key=on_key,
		render_overlays=render_overlays,
	)
}
