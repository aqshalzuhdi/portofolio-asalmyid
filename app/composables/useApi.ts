import { unref } from 'vue'

type CsrfFetchOptions = NonNullable<Parameters<typeof $fetch>[1]>
type AllowedResponseType = NonNullable<CsrfFetchOptions['responseType']>

export const useApiFetch = () => {
    const { $csrfFetch } = useNuxtApp()
    const { csrf, headerName } = useCsrf()
    const { sessionCookie, touchSession, clearSessionAndRedirect } = useAuth()

    return <T = any, R extends AllowedResponseType = 'json'>(
        endpoint: string,
        options?: Omit<CsrfFetchOptions, 'responseType'> & { responseType?: R }
    ) => {
        const cleanEndpoint = endpoint.startsWith('/') ? endpoint : `/${endpoint}`

        return $csrfFetch<T, R>(`/api${cleanEndpoint}`, {
            ...(options as any),

            onRequest({ options: reqOptions }) {
                const headers = new Headers(reqOptions.headers || {})

                const csrfToken = unref(csrf)
                const csrfHeader = unref(headerName) || 'csrf-token'
                if (csrfToken && !headers.has(csrfHeader)) {
                    headers.set(csrfHeader, csrfToken)
                }

                if(sessionCookie.value && !headers.has('X-SESSION-KEY')) {
                    headers.set('X-SESSION-KEY', sessionCookie.value);
                }

                reqOptions.headers = headers
            },

            onResponse({ response }) {
                if (response.ok) {
                    touchSession()
                }
            },

            async onResponseError({ response }) {
                if (response.status === 401) {
                    await clearSessionAndRedirect()
                }
            }
        })
    }
}