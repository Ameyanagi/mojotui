# MojoTUI documentation site

The public documentation site is built with [VitePress](https://vitepress.dev/) and deployed to GitHub Pages.

## Local development

```sh
cd website
npm install
npm run dev
```

Build and preview:

```sh
npm run build
npm run preview
```

The site is configured for `https://zharia.github.io/mojotui/` with base path `/mojotui/`.

## Design system

The site is intentionally dark by default. Its palette is defined in `.vitepress/theme/custom.css`:

| Token | Hex | Role |
| --- | --- | --- |
| Void | `#080C16` | Global page background |
| Surface | `#0E1626` | Navigation and base surfaces |
| Raised | `#142139` | Cards and elevated panels |
| Structure | `#263751` | Borders and dividers |
| Text | `#EDF3FF` | Primary text |
| Muted | `#9AABC4` | Secondary text |
| Signal | `#70D9F2` | Links and primary accent |
| Blue | `#718FFF` | Secondary accent |
| Violet | `#B49AFF` | Highlight accent |
| Mint | `#78E2BD` | Positive/status accent |
| Amber | `#F4C56B` | Caution/status accent |

VitePress dark mode is the site default. The theme CSS sets `color-scheme: dark` and overrides the core theme tokens so components remain coherent.

## Deployment

The workflow at `.github/workflows/pages.yml` builds the VitePress static output and deploys it using GitHub Pages artifact deployment. In repository settings, configure **Pages → Build and deployment → Source: GitHub Actions**.

The first deployment requires that one-time repository setting. The workflow does not change repository settings automatically.
