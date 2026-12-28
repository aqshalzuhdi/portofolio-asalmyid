const UNAUTHORIZED_REGEX = /unauthorized|unauthenticated|session.*(expired|invalid|habis|tidak valid|not found)|token.*(expired|invalid)/i
const NO_REFRESH_PATHS = new Set(['auth/login', 'login', 'auth/refresh', 'refresh', 'auth/logout', 'logout'])
const SESSION_MAX_AGE = 60 * 60 * 2
const REFRESH_MAX_AGE = 60 * 60 * 24 * 30

export default defineEventHandler(async (event): Promise<Record<string, any>> => {
    const config = useRuntimeConfig(event)
    const method = event.method
    const path = (getRouterParam(event, 'path') || '').replace(/^\/+/, '')
    const rawSearch = getRequestURL(event).search
    const baseUrl = String(config.apiBase || config.public.apiBase || '').replace(/\/$/, '')
    const isSecure = getRequestProtocol(event) === 'https'

    const sessionKey = getHeader(event, 'x-session-key') || getCookie(event, 'session') || ''
    const refreshToken = getCookie(event, 'refresh_token') || ''
    const canRefresh = Boolean(refreshToken) && !NO_REFRESH_PATHS.has(path)

    const hasBody = !['GET', 'HEAD'].includes(method)
    const rawBody = hasBody ? await readBody(event).catch(() => undefined) : undefined

    const callUpstream = async (activeSession: string) => {
        const headers: Record<string, string> = {
            Accept: 'application/json'
        }
        if (activeSession) {
            headers['X-SESSION-KEY'] = activeSession
        }

        let targetUrl = `${baseUrl}/${path}${rawSearch}`
        if (method === 'GET' && activeSession && !/[?&]session=/.test(rawSearch)) {
            const separator = rawSearch ? '&' : '?'
            targetUrl += `${separator}session=${encodeURIComponent(activeSession)}`
        } else if (method === 'GET' && activeSession && /[?&]session=/.test(rawSearch)) {
            targetUrl = targetUrl.replace(/([?&]session=)[^&]*/, `$1${encodeURIComponent(activeSession)}`)
        }

        const body = hasBody
            ? {
                ...(rawBody && typeof rawBody === 'object' ? rawBody : {}),
                ...(activeSession ? { session: activeSession } : {})
            }
            : undefined

        return await $fetch<Record<string, any>>(targetUrl, {
            method: method as any,
            headers,
            ...(hasBody && body && Object.keys(body).length > 0 ? { body } : {})
        })
    }

    const tryRefreshAndUpdateCookies = async (): Promise<string | null> => {
        if (!canRefresh) return null
        try {
            const refreshed = await $fetch<Record<string, any>>(`${baseUrl}/auth/refresh`, {
                method: 'POST',
                headers: { Accept: 'application/json' },
                body: {
                    refresh_token: refreshToken,
                    device_name: 'backoffice-web'
                }
            })

            if (refreshed?.status && refreshed?.session) {
                const newSession = String(refreshed.session).trim()
                setCookie(event, 'session', newSession, {
                    maxAge: SESSION_MAX_AGE,
                    path: '/',
                    sameSite: 'lax',
                    secure: isSecure
                })
                if (typeof refreshed.refresh_token === 'string' && refreshed.refresh_token.trim() !== '') {
                    setCookie(event, 'refresh_token', refreshed.refresh_token.trim(), {
                        maxAge: REFRESH_MAX_AGE,
                        path: '/',
                        sameSite: 'lax',
                        secure: isSecure
                    })
                }
                return newSession
            }
            return null
        } catch (refreshError: any) {
            const refreshStatus = refreshError?.response?.status || refreshError?.statusCode
            if (refreshStatus === 401) {
                return null
            }
            // Error transient (5xx / timeout / 429): jangan lempar 401 agar browser tidak auto-logout
            throw createError({
                statusCode: 503,
                statusMessage: 'Session Refresh Temporarily Unavailable',
                data: { status: false, message: 'Koneksi sedang lambat, silakan coba muat ulang.' }
            })
        }
    }

    try {
        const result = await callUpstream(sessionKey)

        if (result?.status === false && UNAUTHORIZED_REGEX.test(String(result?.message || ''))) {
            const newSession = await tryRefreshAndUpdateCookies()
            if (newSession) {
                return await callUpstream(newSession)
            }
            throw createError({
                statusCode: 401,
                statusMessage: 'Unauthorized',
                data: result
            })
        }

        return result
    } catch (error: any) {
        const status = error?.response?.status || error?.statusCode
        if (status === 503) {
            throw error
        }

        if (status === 401) {
            const newSession = await tryRefreshAndUpdateCookies()
            if (newSession) {
                try {
                    return await callUpstream(newSession)
                } catch (retryError: any) {
                    throw createError({
                        statusCode: retryError?.response?.status || retryError?.statusCode || 502,
                        statusMessage: retryError?.statusMessage || 'Upstream API Error',
                        data: retryError?.data || { message: 'Terjadi kesalahan pada server API.' }
                    })
                }
            }
            throw createError({
                statusCode: 401,
                statusMessage: 'Unauthorized',
                data: error?.data || { status: false, message: 'Session expired.' }
            })
        }

        throw createError({
            statusCode: status || 502,
            statusMessage: error?.statusMessage || 'Upstream API Error',
            data: error?.data || { message: 'Terjadi kesalahan pada server API.' }
        })
    }
})
