// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
    modules: [
        '@nuxt/eslint',
        '@nuxt/ui',
        'nuxt-csurf'
        // '@primevue/nuxt-module'
    ],

    csurf: {
        encryptSecret: process.env.NUXT_CSRF_SECRET,
        cookie: {
            path: '/',
            httpOnly: true,
            sameSite: 'strict',
        },
    },

    // primevue: {
    //     options: {
    //         // theme: 'none' // Gunakan 'none' jika ingin murni di-style pakai Bootstrap bawaan template, atau hapus baris ini untuk pakai tema PrimeVue
    //     }
    // },

    devtools: {
        enabled: true
    },

    css: [
        // '~/assets/css/main.css',
        // '~/assets/css/app-saas.min.css',
        // '~/assets/css/icons.min.css',
    ],

    nitro: {
        preset: 'cloudflare_pages'
    },

    runtimeConfig: {
        public: {
            apiBase: process.env.NUXT_PUBLIC_API_BASE ?? '',
            appEnv: process.env.NUXT_PUBLIC_APP_ENV ?? '', //production, testing, development
        }
    },

    app: {
        head: {
            title: 'Asal.My.ID',
            meta: [
                { name: 'viewport', content: 'width=device-width, initial-scale=1.0' },
            ],
            link: [
                { rel: 'shortcut icon', href: '/images/icon-asalmyid.ico' },
                { rel: 'stylesheet', href: '/css/app-saas.min.css', id: 'app-style' },
                { rel: 'stylesheet', href: '/css/icons.min.css' },
                { rel: 'stylesheet', href: '/vendor/datatables.net-bs5/css/dataTables.bootstrap5.min.css' },
                { rel: 'stylesheet', href: '/vendor/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css' },
                { rel: 'stylesheet', href: '/vendor/select2/css/select2.min.css' },
                { rel: 'stylesheet', href: 'https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css' },
                
                { rel: 'stylesheet', href: '/css/app-custom.css' },
            ],
            script: [
                { src: '/js/hyper-config.js', tagPosition: 'head' },
                { src: '/vendor/jquery/jquery.min.js', tagPosition: 'bodyClose' },
                { src: '/js/vendor.min.js', tagPosition: 'bodyClose' },
                
                { src: '/vendor/datatables.net/js/jquery.dataTables.min.js', tagPosition: 'bodyClose' },
                { src: '/vendor/datatables.net-bs5/js/dataTables.bootstrap5.min.js', tagPosition: 'bodyClose' },
                
                { src: '/vendor/datatables.net-responsive/js/dataTables.responsive.min.js', tagPosition: 'bodyClose' },
                { src: '/vendor/datatables.net-responsive-bs5/js/responsive.bootstrap5.min.js', tagPosition: 'bodyClose' },
                { src: '/vendor/select2/js/select2.min.js', tagPosition: 'bodyClose' },
                
                { src: '/js/app.min.js', tagPosition: 'bodyClose' }
            ]
        }
    },

    routeRules: {
        '/': { prerender: false }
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
