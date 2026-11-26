type CsrfFetchOptions = NonNullable<Parameters<typeof $fetch>[1]>
type AllowedResponseType = NonNullable<CsrfFetchOptions['responseType']>

export const useApiFetch = () => {
    const { $csrfFetch } = useNuxtApp()

    return <T = any, R extends AllowedResponseType = 'json'>(
        endpoint: string,
        options?: Omit<CsrfFetchOptions, 'responseType'> & { responseType?: R }
    ) => {
        const cleanEndpoint = endpoint.startsWith('/') ? endpoint : `/${endpoint}`
        return $csrfFetch<T, R>(`/api${cleanEndpoint}`, options as any)
    }
}