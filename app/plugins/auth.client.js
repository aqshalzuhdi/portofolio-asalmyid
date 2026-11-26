export default defineNuxtPlugin((nuxtApp) => {
    const { verifySession, sessionCookie } = useAuth()

    nuxtApp.hook('page:start', () => {
        cleanupOverlays();
    });

    nuxtApp.hook('page:finish', async () => {
        await verifySession()
    })

    // Cek ulang sesi saat user kembali membuka tab yang sempat ditinggal lama
    document.addEventListener('visibilitychange', () => {
        if (document.visibilityState === 'visible' && sessionCookie.value) {
            verifySession()
        }
    })
})