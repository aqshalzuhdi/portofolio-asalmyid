// middleware/auth.js
export default defineNuxtRouteMiddleware(async (to, from) => {
    const session = useCookie('session')
    const account = useCookie('account');
    
    const config = useRuntimeConfig()
    // const isLoading = useState('auth_loading')

    // 1. Jika cookie sesi sama sekali tidak ada, langsung lempar ke login
    if (!session.value) {
        account.value = null;
        return navigateTo('/auth/login')
    }

    // isLoading.value = true;

    try {
        // 2. Validasi token ke API backend (sesuaikan endpoint verifikasi token di backend-mu)
        const response = $fetch(`${config.public.apiBase}/auth/verify-session`, {
            method: 'POST',
            body: {
                session: session.value
            }
        }).then(e => {
            console.log(e);

            if (!e || !e.status) {
                session.value = null // Hapus cookie yang invalid
                account.value = null;
                return navigateTo('/auth/login')
            }

            account.value = e.data;
        });
    } catch (error) {
        // Jika terjadi error 401 Unauthorized atau koneksi gagal
        console.error('Token verification failed:', error)
        session.value = null;
        account.value = null;
        return navigateTo('/auth/login')
    }finally{
        // isLoading.value = false;
    }
})