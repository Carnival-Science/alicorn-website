package demo_command_palette

import ui "alicorn:ui"
import palette "alikit:command_palette"

// Generated from the page's copyable implementation by scripts/gen-palette-demo.mjs.
App :: struct {
	commands: palette.State,
	items:    [2]palette.Item,
}

render :: proc(app: ^App, ctx: ^ui.UI) {
	_ = ui.text(ctx, "Command Palette", size=24)
}

// Overlays describe after the ordinary root closes.
render_overlays :: proc(app: ^App, ctx: ^ui.UI) {
	if !app.commands.open { return }
	event := palette.build(ctx, &app.commands, app.items[:], ui.key_string("commands"))
	if event.kind == .Activated {
		// Dispatch event.item_id in application code.
	}
}

// Open the palette at start so the example shows it; Ctrl+Shift+P reopens it.
initialize :: proc(app: ^App, rt: ^ui.Runtime) {
	_ = palette.open_palette(&app.commands, rt)
}

on_key :: proc(app: ^App, rt: ^ui.Runtime, key: ui.Application_Key) -> bool {
	if key == .Open_Command_Palette && !app.commands.open {
		return palette.open_palette(&app.commands, rt)
	}
	return false
}

// Package-level: the browser host returns from ui.run before the app stops.
app: App

run :: proc() {
	app = App{
		items = {
			{id=1, title="Open File", description="Browse the workspace"},
			{id=2, title="Build Project", keywords="compile"},
		},
	}
	if !palette.init(&app.commands) { return }
	ui.run(&app, render, title="Command Palette", on_initialize=initialize,
		on_key=on_key, render_overlays=render_overlays)
}
