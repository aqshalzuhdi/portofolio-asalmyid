export default defineNuxtRouteMiddleware(async (to, from) => {
    const start = performance.now()

    const session = useCookie('session')
    const account = useCookie('account')
    const config = useRuntimeConfig()

    const isVerified = useState('session-verified', () => false)

    const EXPIRY_KEY = 'sess_expired'

    if (!import.meta.client) return

    const setExpiredTime = () => {
        const duration = 2 * 60 * 1000; //2menit
        const expiredTime = Date.now() + duration;

        localStorage.setItem(EXPIRY_KEY, expiredTime);
        if(config.public.appEnv != 'production') console.log('Expired time saved: ', new Date(expiredTime).toLocaleDateString());
    }

    const checkExpiredTime = () => {
        const expiredTime = localStorage.getItem(EXPIRY_KEY)

        // Belum ada waktu expired
        if (!expiredTime) {
            if(config.public.appEnv != 'production') console.log('[AUTH] Expiry time tidak ditemukan')
            return false
        }

        const expiresAt = Number(expiredTime)

        // Validasi timestamp
        if (!Number.isFinite(expiresAt)) {
            if(config.public.appEnv != 'production') console.log('[AUTH] Expiry time tidak valid')
            localStorage.removeItem(EXPIRY_KEY)
            return false
        }

        const remainingTime = expiresAt - Date.now()

        if(config.public.appEnv != 'production') console.log('[AUTH] Expired at:', new Date(expiresAt).toLocaleString())

        if (remainingTime <= 0) {
            if(config.public.appEnv != 'production') console.log('[AUTH] SESSION EXPIRED')
            localStorage.removeItem(EXPIRY_KEY)
            return false
        }

        if(config.public.appEnv != 'production') {
            console.log(
                '[AUTH] SESSION ACTIVE:',
                Math.ceil(remainingTime / 1000),
                'seconds remaining'
            )
        }

        return true
    }

    // Jika session expired, arahkan ke login
    if (!checkExpiredTime()) {
        setExpiredTime();

        isVerified.value = false;
    }else{
        isVerified.value = true;
    }

    if (!session.value) {
        account.value = null
        isVerified.value = false
        return navigateTo('/auth/login')
    }

    if (isVerified.value) {
        return;
    }

    try {
        const response = await $fetch(
            `${config.public.apiBase}/auth/verify-session`,
            {
                method: 'POST',
                body: { session: session.value }
            }
        )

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
})