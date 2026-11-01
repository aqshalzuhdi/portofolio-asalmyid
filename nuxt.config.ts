// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
    modules: [
        '@nuxt/eslint',
        '@nuxt/ui'
    ],

    devtools: {
        enabled: true
    },

    nitro: {
        preset: 'cloudflare_pages'
    },

    css: [
        // '~/assets/css/bootstrap.min.css',
        '~/assets/css/style.css',
        '~/assets/css/loader.css',
        '~/assets/css/error.css'
    ],

    runtimeConfig: {
        public: {
            apiBase: '', // Masukkan URL utama API Anda di sini
            appEnv: '', //production, testing, development
        }
    },

    app: {
        head: {
            title: 'Asal.My.ID',
            link: [
                { rel: 'shortcut icon', href: '/icon-asalmyid.ico' },
                { rel: 'preconnect', href: 'https://fonts.googleapis.com' },
                { rel: 'preconnect', href: 'https://fonts.gstatic.com', crossorigin: '' },
                { rel: 'stylesheet', href: 'https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap' },
                { rel: 'stylesheet', href: '/assets/css/style.css' } // Pastikan folder assets ada di dalam folder 'public'
            ],
            script: [
                {
                    type: 'module',
                    src: 'https://unpkg.com/ionicons@5.5.2/dist/ionicons/ionicons.esm.js',
                    tagPosition: 'bodyClose'
                },
                {
                    nomodule: true,
                    src: 'https://unpkg.com/ionicons@5.5.2/dist/ionicons/ionicons.js',
                    tagPosition: 'bodyClose'
                },
                {
                    src: '/assets/js/script.js',
                    defer: true,
                    tagPosition: 'bodyClose'
                }
            ]
        }
    },

    routeRules: {
        '/': { prerender: true }
    },

    compatibilityDate: '2026-06-30',

    eslint: {
        config: {
            stylistic: {
                commaDangle: 'never',
                braceStyle: '1tbs'
            }
        }
    }
})
