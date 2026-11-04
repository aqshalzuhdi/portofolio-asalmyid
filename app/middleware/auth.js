export default defineNuxtRouteMiddleware(() => {
    const session = useCookie('session')

    if (!import.meta.client) return

    if (!session.value) {
        return navigateTo('/auth/login')
    }
})