import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'en-US',
  title: 'MojoTUI',
  description: 'Composable, typed and testable terminal interfaces built natively for Mojo.',
  cleanUrls: true,
  lastUpdated: true,
  base: '/mojotui/',
  head: [
    ['meta', { name: 'theme-color', content: '#080c16' }],
    ['meta', { property: 'og:type', content: 'website' }],
    ['meta', { property: 'og:title', content: 'MojoTUI — Terminal interfaces, reimagined for Mojo' }],
    ['meta', { property: 'og:description', content: 'A typed, immediate-mode toolkit for building capable, responsive and testable terminal applications.' }],
    ['link', { rel: 'icon', type: 'image/svg+xml', href: '/mojotui-mark.svg' }]
  ],
  themeConfig: {
    logo: '/mojotui-mark.svg',
    siteTitle: 'MojoTUI',
    outline: { label: 'On this page', level: [2, 3] },
    search: { provider: 'local' },
    socialLinks: [
      { icon: 'github', link: 'https://github.com/zharia/mojotui' }
    ],
    nav: [
      { text: 'Explore', link: '/guide/why-mojotui' },
      { text: 'Guide', link: '/guide/quickstart' },
      { text: 'Architecture', link: '/architecture/overview' },
      { text: 'Reference', link: '/reference/widgets' },
      { text: 'Project', link: '/project/roadmap' }
    ],
    sidebar: {
      '/guide/': [
        { text: 'Start here', items: [
          { text: 'Why MojoTUI', link: '/guide/why-mojotui' },
          { text: 'Quickstart', link: '/guide/quickstart' },
          { text: 'First application', link: '/guide/first-application' },
          { text: 'Examples', link: '/guide/examples' }
        ]},
        { text: 'Build interfaces', items: [
          { text: 'Rendering model', link: '/guide/rendering' },
          { text: 'Widgets and layout', link: '/guide/widgets' },
          { text: 'Themes and colour', link: '/guide/themes' },
          { text: 'Input and events', link: '/guide/input-events' }
        ]}
      ],
      '/architecture/': [
        { text: 'System design', items: [
          { text: 'Architecture overview', link: '/architecture/overview' },
          { text: 'Ontology', link: '/architecture/ontology' },
          { text: 'Rendering pipeline', link: '/architecture/rendering-pipeline' },
          { text: 'Application model', link: '/architecture/application-model' },
          { text: 'Terminal and backends', link: '/architecture/terminal-backends' },
          { text: 'Ownership and safety', link: '/architecture/ownership-safety' },
          { text: 'Runtime integration', link: '/architecture/runtime-integration' }
        ]}
      ],
      '/reference/': [
        { text: 'API reference guides', items: [
          { text: 'API map', link: '/reference/api-map' },
          { text: 'API by package', collapsed: false, items: [
            { text: 'Core', link: '/reference/api/core' },
            { text: 'Text and Unicode', link: '/reference/api/text' },
            { text: 'Widgets', link: '/reference/api/widgets' },
            { text: 'Terminal', link: '/reference/api/terminal' },
            { text: 'Events and input', link: '/reference/api/events' },
            { text: 'Application and runtime', link: '/reference/api/application' },
            { text: 'Editor', link: '/reference/api/editor' },
            { text: 'Forms', link: '/reference/api/forms' }
          ]},
          { text: 'Widgets', link: '/reference/widgets' },
          { text: 'Text and Unicode', link: '/reference/text-unicode' },
          { text: 'Layout and styling', link: '/reference/layout-styling' },
          { text: 'Editor engine', link: '/reference/editor' },
          { text: 'Backends and capabilities', link: '/reference/backends' }
        ]}
      ],
      '/quality/': [
        { text: 'Engineering quality', items: [
          { text: 'Testing strategy', link: '/quality/testing' },
          { text: 'Performance', link: '/quality/performance' },
          { text: 'API stability', link: '/quality/api-stability' },
          { text: 'Compatibility', link: '/quality/compatibility' },
          { text: 'Known limitations', link: '/quality/limitations' },
          { text: 'Accessibility', link: '/quality/accessibility' }
        ]}
      ],
      '/project/': [
        { text: 'Project', items: [
          { text: 'Roadmap', link: '/project/roadmap' },
          { text: 'Contributing', link: '/project/contributing' },
          { text: 'Nix development', link: '/project/nix' },
          { text: 'Release policy', link: '/project/releases' },
          { text: 'Acknowledgements', link: '/project/acknowledgements' }
        ]}
      ]
    },
    footer: {
      message: 'Built with care for the Mojo ecosystem.',
      copyright: 'Copyright © MojoTUI contributors'
    },
    editLink: {
      pattern: 'https://github.com/zharia/mojotui/edit/main/website/:path',
      text: 'Edit this page on GitHub'
    }
  }
})
