export default defineNuxtPlugin((nuxtApp) => {
    const { verifySession, sessionCookie, refreshTokenCookie } = useAuth()

    nuxtApp.hook('page:start', () => {
        cleanupOverlays();
    });

    nuxtApp.hook('page:finish', async () => {
        if (sessionCookie.value || refreshTokenCookie.value) {
            await verifySession()
        }
    })

    // Cek ulang sesi saat user kembali membuka tab yang sempat ditinggal lama
    document.addEventListener('visibilitychange', () => {
        if (document.visibilityState === 'visible' && (sessionCookie.value || refreshTokenCookie.value)) {
            verifySession()
        }
    })
})
