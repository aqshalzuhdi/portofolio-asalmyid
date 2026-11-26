export default defineEventHandler(async (event): Promise<Record<string, any>> => {
    const config = useRuntimeConfig(event)
    const method = event.method
    const path = getRouterParam(event, 'path') || ''
    const query = getQuery(event)

    const baseUrl = String(config.apiBase || config.public.apiBase || '').replace(/\/$/, '')
    const targetUrl = `${baseUrl}/${path}`

    const authHeader = getHeader(event, 'authorization')
    const headers: Record<string, string> = {
        Accept: 'application/json'
    }
    if (authHeader) {
        headers.Authorization = authHeader
    }

    // Jika proxy API_URL memvalidasi secret key dari server Nuxt
    // if (config.apiSecret) headers['x-api-secret'] = String(config.apiSecret)

    const hasBody = !['GET', 'HEAD'].includes(method)
    const body = hasBody ? await readBody(event).catch(() => undefined) : undefined

    try {
        return await $fetch<Record<string, any>>(targetUrl, {
            method: method as any,
            headers,
            query,
            ...(hasBody && body !== undefined ? { body } : {})
        })
    } catch (error: any) {
        throw createError({
            statusCode: error?.response?.status || error?.statusCode || 502,
            statusMessage: error?.statusMessage || 'Upstream API Error',
            data: error?.data || { message: 'Terjadi kesalahan pada server API.' }
        })
    }
})