---
layout: home
title: MojoTUI — Terminal interfaces, reimagined for Mojo
titleTemplate: false
hero:
  name: MojoTUI
  text: Terminal interfaces, reimagined for Mojo.
  tagline: A typed, immediate-mode toolkit for building capable, responsive and testable terminal applications. Native in spirit. Explicit by design.
  image:
    src: /mojotui/mojotui-mark.svg
    alt: MojoTUI mark
  actions:
    - theme: brand
      text: Explore the framework
      link: /guide/why-mojotui
    - theme: alt
      text: Get started
      link: /guide/quickstart
    - theme: alt
      text: View on GitHub
      link: https://github.com/zharia/mojotui
features:
  - icon: ⚡
    title: Immediate-mode, without the mess
    details: Widgets render into a cell buffer. The terminal owns frame history, resize, diffing and cursor intent.
    link: /architecture/rendering-pipeline
  - icon: ◈
    title: Mojo-native composition
    details: Typed values, static generics and explicit ownership—not a Rust API transplanted into another language.
    link: /architecture/ownership-safety
  - icon: ◉
    title: Headless by design
    details: Deterministic rendering and snapshots without a live terminal. Test the interface as data.
    link: /quality/testing
  - icon: ▤
    title: Rich, practical widgets
    details: Lists, tables, forms, charts, adaptive colour, lazy virtualisation and a real editor engine.
    link: /reference/widgets
  - icon: ⌘
    title: Application architecture
    details: An explicit model, message, update and view loop. Effects stay outside state transitions.
    link: /architecture/application-model
  - icon: ⛨
    title: Lifecycle-conscious
    details: Terminal restoration, bounded event handling and a deliberately narrow unsafe boundary.
    link: /architecture/terminal-backends
---

<section class="mt-section">
  <div class="mt-eyebrow">The terminal is still a frontier</div>
  <h2>Powerful interfaces.<br/>Without the heavyweight machinery.</h2>
  <p>Terminals are scriptable, remote-friendly, automatable and astonishingly economical. MojoTUI makes it easier to build serious applications for that environment—with a rendering model you can reason about and an application architecture you can test.</p>
  <div class="mt-grid">
    <div class="mt-card"><span class="mt-index">01 / RENDER</span><h3>Deterministic frames</h3><p>Pure rendering, terminal-owned frame transactions and changed-cell presentation.</p></div>
    <div class="mt-card"><span class="mt-index">02 / COMPOSE</span><h3>Explicit state</h3><p>Typed application messages and effects, with state transitions kept visible.</p></div>
    <div class="mt-card"><span class="mt-index">03 / VERIFY</span><h3>Test beyond the terminal</h3><p>Headless backends, compile-time contracts and PTY lifecycle coverage.</p></div>
  </div>
</section>

<section class="mt-section">
  <div class="mt-band">
    <div class="mt-eyebrow">The design philosophy</div>
    <h2>Make the machinery legible.</h2>
    <p>MojoTUI is built around a simple proposition: terminal software deserves the same architectural care as graphical software. Rendering should be deterministic. Ownership should be explicit. Effects should be visible. Large datasets should cost only what the viewport needs.</p>
    <p><strong>Less accidental complexity. More useful software.</strong></p>
  </div>
</section>

<section class="mt-section">
  <div class="mt-eyebrow">A coherent system, not a widget grab-bag</div>
  <h2>Explore the framework</h2>
  <div class="mt-grid">
    <div class="mt-card"><span class="mt-index">GUIDES</span><h3>Build your first interface</h3><p>Move from a reproducible environment to a working interactive application.</p><p><a href="/mojotui/guide/quickstart">Start building →</a></p></div>
    <div class="mt-card"><span class="mt-index">ARCHITECTURE</span><h3>Understand the design</h3><p>Follow the rendering pipeline, application model, backends and ownership boundaries.</p><p><a href="/mojotui/architecture/overview">Explore architecture →</a></p></div>
    <div class="mt-card"><span class="mt-index">REFERENCE</span><h3>Use the building blocks</h3><p>Discover widgets, layout, text, themes, editor and backend capabilities.</p><p><a href="/mojotui/reference/widgets">Browse reference →</a></p></div>
  </div>
</section>

<section class="mt-section">
  <div class="mt-eyebrow">Visual system</div>
  <h2>Midnight, with a signal.</h2>
  <p>The documentation site uses a deliberate dark palette: deep midnight surfaces, cool blue structure, cyan interaction accents and restrained violet highlights. Contrast and hierarchy—not gratuitous glow—do the work.</p>
  <div class="mt-palette">
    <div class="mt-swatch"><i style="background:#080c16"></i><span>Void<br/>#080C16</span></div>
    <div class="mt-swatch"><i style="background:#0e1626"></i><span>Surface<br/>#0E1626</span></div>
    <div class="mt-swatch"><i style="background:#263751"></i><span>Structure<br/>#263751</span></div>
    <div class="mt-swatch"><i style="background:#70d9f2"></i><span>Signal<br/>#70D9F2</span></div>
    <div class="mt-swatch"><i style="background:#9a9cff"></i><span>Accent<br/>#9A9CFF</span></div>
  </div>
</section>

<section class="mt-section">
  <div class="mt-band">
    <div class="mt-eyebrow">Open source · Mojo · Terminal</div>
    <h2>Build thoughtful interfaces for the terminal.</h2>
    <p>Read the architecture, try the examples, inspect the code and help shape a native terminal-UI ecosystem for Mojo.</p>
    <p><a href="https://github.com/zharia/mojotui">Explore the repository →</a></p>
  </div>
</section>
