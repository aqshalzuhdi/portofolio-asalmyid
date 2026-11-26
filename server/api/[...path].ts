const UNAUTHORIZED_REGEX = /unauthorized|unauthenticated|session.*(expired|invalid|habis|tidak valid|not found)|token.*(expired|invalid)/i

export default defineEventHandler(async (event): Promise<Record<string, any>> => {
    const config = useRuntimeConfig(event)
    const method = event.method
    const path = getRouterParam(event, 'path') || ''
    const rawSearch = getRequestURL(event).search

    const baseUrl = String(config.apiBase || config.public.apiBase || '').replace(/\/$/, '')
    
    const sessionKey = getHeader(event, 'x-session-key') || getCookie(event, 'session') || ''
    const headers: Record<string, string> = {
        Accept: 'application/json'
    }
    if (sessionKey) {
        headers['X-SESSION-KEY'] = sessionKey;
    }
    
    let targetUrl = `${baseUrl}/${path}${rawSearch}`
    if(method === 'GET' && sessionKey && !/[?&]session=/.test(rawSearch)) {
        const separator = rawSearch ? '&' : '?';
        targetUrl += `${separator}session=${encodeURIComponent(sessionKey)}`;
    }

    const hasBody = !['GET', 'HEAD'].includes(method)
    const rawBody = hasBody ? await readBody(event).catch(() => undefined) : undefined

    const body = hasBody
        ? {
            ...(sessionKey ? { session: sessionKey } : {}),
            ...(rawBody && typeof rawBody === 'object' ? rawBody : {})
        }
        : undefined;

    try {
        const result = await $fetch<Record<string, any>>(targetUrl, {
            method: method as any,
            headers,
            ...(hasBody && body && Object.keys(body).length > 0 ? { body } : {})
        })

        if (result?.status === false && UNAUTHORIZED_REGEX.test(String(result?.message || ''))) {
            throw createError({
                statusCode: 401,
                statusMessage: 'Unauthorized',
                data: result
            })
        }

        return result
    } catch (error: any) {
        if (error?.statusCode === 401) {
            throw error
        }

        throw createError({
            statusCode: error?.response?.status || error?.statusCode || 502,
            statusMessage: error?.statusMessage || 'Upstream API Error',
            data: error?.data || { message: 'Terjadi kesalahan pada server API.' }
        })
    }
})