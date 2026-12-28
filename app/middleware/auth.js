export default defineNuxtRouteMiddleware(async () => {
    if (!import.meta.client) return

    const { sessionCookie, refreshTokenCookie, refreshSession } = useAuth()

    if (!sessionCookie.value && refreshTokenCookie.value) {
        const refreshed = await refreshSession()
        if (refreshed && sessionCookie.value) {
            return
        }
    }

    if (!sessionCookie.value && !refreshTokenCookie.value) {
        return navigateTo('/auth/login')
    }
})
