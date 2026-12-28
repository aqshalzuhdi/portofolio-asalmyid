import { unref } from 'vue'

type CsrfFetchOptions = NonNullable<Parameters<typeof $fetch>[1]>
type AllowedResponseType = NonNullable<CsrfFetchOptions['responseType']>

const NO_REFRESH_PATHS = ['/auth/login', '/login', '/auth/refresh', '/refresh', '/auth/logout', '/logout']

export const useApiFetch = () => {
    const { $csrfFetch } = useNuxtApp()
    const { csrf, headerName } = useCsrf()
    const { sessionCookie, refreshTokenCookie, touchSession, refreshSession, clearSessionAndRedirect } = useAuth()

    return async <T = any, R extends AllowedResponseType = 'json'>(
        endpoint: string,
        options?: Omit<CsrfFetchOptions, 'responseType'> & { responseType?: R }
    ): Promise<T> => {
        const cleanEndpoint = endpoint.startsWith('/') ? endpoint : `/${endpoint}`
        const skipRefresh = NO_REFRESH_PATHS.some((p) => cleanEndpoint === p || cleanEndpoint.startsWith(`${p}?`))

        const execute = (overrideSession?: string | null) => {
            const nextOptions: any = { ...(options as any) }
            if (overrideSession && nextOptions.body && typeof nextOptions.body === 'object' && 'session' in nextOptions.body) {
                nextOptions.body = { ...nextOptions.body, session: overrideSession }
            }

            return $csrfFetch<T, R>(`/api${cleanEndpoint}`, {
                ...nextOptions,

                onRequest({ options: reqOptions }) {
                    const headers = new Headers(reqOptions.headers || {})

                    const csrfToken = unref(csrf)
                    const csrfHeader = unref(headerName) || 'csrf-token'
                    if (csrfToken && !headers.has(csrfHeader)) {
                        headers.set(csrfHeader, csrfToken)
                    }

                    const activeSession = overrideSession || sessionCookie.value
                    if (activeSession && !headers.has('X-SESSION-KEY')) {
                        headers.set('X-SESSION-KEY', activeSession)
                    } else if (overrideSession) {
                        headers.set('X-SESSION-KEY', overrideSession)
                    }

                    reqOptions.headers = headers
                },

                onResponse({ response }) {
                    if (response.ok) {
                        touchSession()
                    }
                }
            })
        }

        try {
            return await execute() as T
        } catch (error: any) {
            const status = error?.response?.status || error?.statusCode
            if (status === 401 && !skipRefresh) {
                if (refreshTokenCookie.value) {
                    const refreshed = await refreshSession()
                    if (refreshed && sessionCookie.value) {
                        return await execute(sessionCookie.value) as T
                    }
                } else {
                    await clearSessionAndRedirect()
                }
            }
            throw error
        }
    }
}