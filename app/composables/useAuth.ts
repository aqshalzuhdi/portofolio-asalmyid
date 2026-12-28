const SESSION_MAX_AGE = 60 * 60 * 2 // 2 jam (sliding window, otomatis reset tiap ada aktivitas)
const REFRESH_MAX_AGE = 60 * 60 * 24 * 30 // 30 hari
const VERIFY_INTERVAL_MS = 2 * 60 * 1000 // Cek ulang ke backend tiap 2 menit
const EXPIRY_KEY = 'sess_expired'

export const isUnauthorizedError = (error: any): boolean => {
    return (error?.response?.status || error?.statusCode) === 401
}

let inFlightVerify: Promise<boolean> | null = null
let inFlightRefresh: Promise<boolean> | null = null

export const useAuth = () => {
    const { $csrfFetch } = useNuxtApp()
    const config = useRuntimeConfig()

    const sessionCookie = useCookie<string | null>('session', {
        maxAge: SESSION_MAX_AGE,
        path: '/',
        sameSite: 'lax'
    })

    const refreshTokenCookie = useCookie<string | null>('refresh_token', {
        maxAge: REFRESH_MAX_AGE,
        path: '/',
        sameSite: 'lax'
    })

    const accountCookie = useCookie<Record<string, any> | null>('account', {
        maxAge: SESSION_MAX_AGE,
        path: '/',
        sameSite: 'lax'
    })

    const isVerified = useState<boolean>('session-verified', () => false)

    // Memaksa browser memperbarui Max-Age cookie meski nilainya tidak berubah
    const refreshCookieTTL = (name: string, rawValue: unknown, maxAge = SESSION_MAX_AGE) => {
        if (!import.meta.client || rawValue === null || rawValue === undefined || rawValue === '') return
        const serialized = typeof rawValue === 'string' ? rawValue : JSON.stringify(rawValue)
        const secure = window.location.protocol === 'https:' ? '; Secure' : ''
        document.cookie = `${name}=${encodeURIComponent(serialized)}; Max-Age=${maxAge}; Path=/; SameSite=Lax${secure}`
    }

    const touchSession = () => {
        if (!import.meta.client || !sessionCookie.value) return
        refreshCookieTTL('session', sessionCookie.value, SESSION_MAX_AGE)
        if (refreshTokenCookie.value) {
            refreshCookieTTL('refresh_token', refreshTokenCookie.value, REFRESH_MAX_AGE)
        }
        if (accountCookie.value) {
            refreshCookieTTL('account', accountCookie.value, SESSION_MAX_AGE)
        }
        localStorage.setItem(EXPIRY_KEY, String(Date.now() + VERIFY_INTERVAL_MS))
    }

    const setSession = (session: string, account: Record<string, any> = {}, refreshToken?: string | null) => {
        sessionCookie.value = session
        accountCookie.value = account
        if (typeof refreshToken === 'string' && refreshToken.trim() !== '') {
            refreshTokenCookie.value = refreshToken.trim()
        }
        isVerified.value = true
        if (import.meta.client) {
            localStorage.setItem(EXPIRY_KEY, String(Date.now() + VERIFY_INTERVAL_MS))
        }
    }

    const clearSessionAndRedirect = async () => {
        sessionCookie.value = null
        refreshTokenCookie.value = null
        accountCookie.value = null
        isVerified.value = false

        if (import.meta.client) {
            localStorage.removeItem(EXPIRY_KEY);
            cleanupOverlays();
            
            if (!window.location.pathname.startsWith('/auth/login')) {
                await navigateTo('/auth/login');
            }
        }
    }

    const refreshSession = async (): Promise<boolean> => {
        if (!refreshTokenCookie.value) {
            await clearSessionAndRedirect()
            return false
        }

        if (inFlightRefresh) {
            return inFlightRefresh
        }

        inFlightRefresh = (async () => {
            try {
                const response = await $csrfFetch<{
                    status?: boolean
                    session?: string
                    refresh_token?: string
                    data?: Record<string, any>
                }>('/api/auth/refresh', {
                    method: 'POST',
                    body: {
                        refresh_token: refreshTokenCookie.value,
                        device_name: 'backoffice-web'
                    }
                })

                if (!response?.status || !response?.session) {
                    await clearSessionAndRedirect()
                    return false
                }

                setSession(
                    response.session,
                    response.data || accountCookie.value || {},
                    response.refresh_token || null
                )
                return true
            } catch (error: any) {
                if (config.public.appEnv !== 'production') {
                    console.error('[AUTH] Refresh token error:', error)
                }
                await clearSessionAndRedirect()
                return false
            } finally {
                inFlightRefresh = null
            }
        })()

        return inFlightRefresh
    }

    const isLocalCheckFresh = () => {
        if (!import.meta.client) return false
        const expiresAt = Number(localStorage.getItem(EXPIRY_KEY))
        if (!Number.isFinite(expiresAt) || expiresAt <= Date.now()) {
            localStorage.removeItem(EXPIRY_KEY)
            return false
        }
        return true
    }

    const verifySession = async (force = false): Promise<boolean> => {
        if (!sessionCookie.value) {
            if (refreshTokenCookie.value) {
                return await refreshSession()
            }
            await clearSessionAndRedirect()
            return false
        }

        if (!force && isLocalCheckFresh() && isVerified.value) {
            return true
        }

        // Cegah pemanggilan ganda jika dipicu bersamaan oleh hook & visibilitychange
        if (inFlightVerify) {
            return inFlightVerify
        }

        inFlightVerify = (async () => {
            try {
                const response = await $csrfFetch<{ status?: boolean; data?: Record<string, any> }>(
                    '/api/auth/verify-session',
                    {
                        method: 'POST',
                        body: {
                            session: sessionCookie.value
                        }
                    }
                )

                if (!response?.status) {
                    if (refreshTokenCookie.value) {
                        return await refreshSession()
                    }
                    await clearSessionAndRedirect()
                    return false
                }

                accountCookie.value = response.data || accountCookie.value
                isVerified.value = true
                touchSession()
                return true
            } catch (error: any) {
                if (config.public.appEnv !== 'production') {
                    console.error('[AUTH] Verify session error:', error)
                }
                if (isUnauthorizedError(error)) {
                    if (refreshTokenCookie.value) {
                        return await refreshSession()
                    }
                    await clearSessionAndRedirect()
                    return false
                }
                return isVerified.value
            } finally {
                inFlightVerify = null
            }
        })()

        return inFlightVerify
    }

    return {
        sessionCookie,
        refreshTokenCookie,
        accountCookie,
        isVerified,
        touchSession,
        setSession,
        refreshSession,
        clearSessionAndRedirect,
        verifySession
    }
}

export const cleanupOverlays = () => {
    if (!import.meta.client) return

    if (typeof window !== 'undefined' && (window as any).bootstrap?.Modal) {
        document.querySelectorAll('.modal.show').forEach((el) => {
            ; (window as any).bootstrap.Modal.getInstance(el)?.hide()
        })
    }

    document.querySelectorAll('.modal-backdrop, .offcanvas-backdrop').forEach((el) => {
        el.remove()
    })

    document.body.classList.remove('modal-open')
    document.body.style.removeProperty('overflow')
    document.body.style.removeProperty('padding-right')

    document.querySelectorAll('.swal2-container').forEach((el) => {
        el.remove()
    })
    document.body.classList.remove('swal2-shown', 'swal2-height-auto')
}