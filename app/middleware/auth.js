export default defineNuxtRouteMiddleware(() => {
    if (!import.meta.client) return

    const { sessionCookie } = useAuth()

    if (!sessionCookie.value) {
        return navigateTo('/auth/login')
    }
})