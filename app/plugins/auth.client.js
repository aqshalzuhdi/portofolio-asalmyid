
export default defineNuxtPlugin((nuxtApp) => {
    const session = useCookie('session')
    const account = useCookie('account')
    const config = useRuntimeConfig()

    const isVerified = useState('session-verified', () => false)

    const EXPIRY_KEY = 'sess_expired'

    const setExpiredTime = () => {
        const duration = 2 * 60 * 1000
        const expiredTime = Date.now() + duration

        localStorage.setItem(EXPIRY_KEY, expiredTime)

        if (config.public.appEnv != 'production') {
            console.log('[AUTH] Expired time saved:', new Date(expiredTime).toLocaleString())
        }
    }

    const checkExpiredTime = () => {
        const expiredTime = localStorage.getItem(EXPIRY_KEY)

        if (!expiredTime) {
            if (config.public.appEnv != 'production') {
                console.log('[AUTH] Expiry time tidak ditemukan')
            }

            return false
        }

        const expiresAt = Number(expiredTime)

        if (!Number.isFinite(expiresAt)) {
            if (config.public.appEnv != 'production') {
                console.log('[AUTH] Expiry time tidak valid')
            }

            localStorage.removeItem(EXPIRY_KEY)
            return false
        }

        const remainingTime = expiresAt - Date.now()

        if (config.public.appEnv != 'production') {
            console.log('[AUTH] Expired at:', new Date(expiresAt).toLocaleString())
        }

        if (remainingTime <= 0) {
            if (config.public.appEnv != 'production') {
                console.log('[AUTH] SESSION EXPIRED')
            }

            localStorage.removeItem(EXPIRY_KEY)
            return false
        }

        if (config.public.appEnv != 'production') {
            console.log(
                '[AUTH] SESSION ACTIVE:',
                Math.ceil(remainingTime / 1000),
                'seconds remaining'
            )
        }

        return true
    }

    const verifySession = async () => {
        const start = performance.now()

        if (config.public.appEnv != 'production') {
            console.log('[AUTH] Starting session verification...')
        }

        if (!session.value) {
            account.value = null
            isVerified.value = false

            if (config.public.appEnv != 'production') {
                console.log('[AUTH] Session tidak ditemukan')
            }

            return navigateTo('/auth/login')
        }

        const isSessionActive = checkExpiredTime()

        if (isSessionActive && isVerified.value) {
            if (config.public.appEnv != 'production') {
                console.log('[AUTH] Session already verified. Skipping API request.')
                console.log('[AUTH] Execution time:', (performance.now() - start).toFixed(2), 'ms')
            }

            return
        }

        if (!isSessionActive) {
            setExpiredTime()
            isVerified.value = false
        }

        try {
            const response = await $fetch(
                `${config.public.apiBase}/auth/verify-session`,
                {
                    method: 'POST',
                    body: {
                        session: session.value
                    }
                }
            )

            if (!response?.status) {
                session.value = null
                account.value = null
                isVerified.value = false

                if (config.public.appEnv != 'production') {
                    console.log('[AUTH] SESSION INVALID')
                }

                return navigateTo('/auth/login')
            }

            account.value = response.data
            isVerified.value = true

            if (config.public.appEnv != 'production') {
                console.log('[AUTH] SESSION VERIFIED')
                console.log('[AUTH] Account:', response.data)
                console.log('[AUTH] Execution time:', (performance.now() - start).toFixed(2), 'ms')
            }

        } catch (error) {
            if (config.public.appEnv != 'production') {
                console.error('[AUTH] Error:', error);
            }else{
                console.error('[AUTH] Internal server error, contact team!');
            }
        }
    }

    nuxtApp.hook('page:finish', async () => {
        if (config.public.appEnv != 'production') {
            console.log('[AUTH] Page finished. Starting verification...')
        }

        await verifySession()
    })
})
