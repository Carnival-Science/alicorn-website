---
title: System requirements
description: Native toolchain prerequisites for building Alicorn applications.
---

Alicorn applications are Odin programs. Install the native toolchain for your operating system, then obtain the reduced source package in [Your first native app](/docs/getting-started/first-app/).

## Odin

Install the complete Odin distribution from the [official Odin installation guide](https://odin-lang.org/docs/install/). Use the compiler baseline documented by the Alicorn source package (currently `dev-2026-12`), and keep Odin together with its `base`, `core`, and `vendor` directories.

~~~sh
odin version
~~~

## Native build tools

- **Windows:** Visual Studio or Build Tools with Desktop development with C++, MSVC, and a Windows SDK. Use an Odin distribution that includes `vendor/sdl3/SDL3.dll`.
- **macOS:** Xcode Command Line Tools and SDL3 3.4.20 development files (`brew install sdl3`).
- **Linux:** SDL3 development files, a C compiler, Fontconfig, Vulkan development files, and Wayland development files when building for a Wayland session.

The ordinary native path uses SDL_GPU. It does not require wgpu-native; WebGPU is optional. The native AccessKit bridge is currently supported on Windows and macOS.

The first build downloads the pinned Odin AccessKit binding and the AccessKit C 0.23.1 release archive. The complete archive is SHA-256 checked; only the current platform library, ABI header, and required notices are expanded. The verified archive stays cached so warm rebuilds work offline. See the [consumer guide](https://github.com/Carnival-Science/Alicorn/blob/master/docs/consumer.md) for exact dependency and packaging behavior.

## Verify the setup

Follow [Your first native app](/docs/getting-started/first-app/) to build an external Hello application from the reduced source package. The helper resolves Alicorn from the extracted package, so the application does not need a neighboring Alicorn checkout.

To develop Alicorn itself or run its complete maintainer checks, use the separate [contributor guide](https://github.com/Carnival-Science/Alicorn/blob/master/docs/development.md).
