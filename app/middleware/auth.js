export default defineNuxtRouteMiddleware(async (to, from) => {
    const start = performance.now()

    const session = useCookie('session')
    const account = useCookie('account')
    const config = useRuntimeConfig()

    const isVerified = useState('session-verified', () => false)

    console.log('[AUTH] Navigation:', from.path, '->', to.path)
    console.log('[AUTH] Verified:', isVerified.value)

    if (!session.value) {
        account.value = null
        isVerified.value = false
        return navigateTo('/auth/login')
    }

    if (isVerified.value) {
        console.log('[AUTH] Cached:', performance.now() - start, 'ms')
        return
    }

    console.time('[AUTH] Verify API')

    try {
        const response = await $fetch(
            `${config.public.apiBase}/auth/verify-session`,
            {
                method: 'POST',
                body: { session: session.value }
            }
        )

        console.timeEnd('[AUTH] Verify API')

        if (!response?.status) {
            session.value = null
            account.value = null
            isVerified.value = false

            return navigateTo('/auth/login')
        }

        account.value = response.data
        isVerified.value = true

    } catch (error) {
        console.error('[AUTH] Error:', error)
    }

    console.log('[AUTH] Total:', performance.now() - start, 'ms')
})