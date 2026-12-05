# Accessibility and interaction

A documentation site should remain legible and usable across devices, input methods and visual preferences.

## Visual hierarchy

The site uses a dark-first palette with distinct surface, border, primary-text and muted-text roles. Cyan is reserved for the primary signal; violet and blue are secondary accents. Colour is not intended to be the sole carrier of meaning.

## Motion

The custom theme respects `prefers-reduced-motion` by reducing transitions and disabling smooth scrolling. Motion is decorative, never required to understand content.

## Keyboard and navigation

The site uses VitePress navigation, search, sidebars and semantic document structure. Interactive controls should retain visible focus and native keyboard behaviour.

## Contrast and future review

The palette is designed for clear hierarchy, but theme tokens are not a substitute for measured contrast verification. Contrast should be checked for text, links, badges and code syntax as the design evolves. Contributions that introduce custom controls should include keyboard and focus-state review.
