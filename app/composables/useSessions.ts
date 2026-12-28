export interface ActiveSessionItem {
    id: number | string
    user_id: number | string
    device_name: string
    is_current: boolean
    access_expires_at: string
    expires_at: string
    last_used_at: string
    created_at: string
}

export const useSessions = () => {
    const apiFetch = useApiFetch()

    const fetchActiveSessions = async () => {
        return await apiFetch<{
            status: boolean
            code?: number
            data?: ActiveSessionItem[]
            message?: string
        }>('/sessions', {
            method: 'GET'
        })
    }

    const revokeSession = async (id: number | string) => {
        return await apiFetch<{
            status: boolean
            revoked?: number
            message?: string
        }>(`/sessions/${encodeURIComponent(String(id))}`, {
            method: 'POST'
        })
    }

    const revokeOtherSessions = async () => {
        return await apiFetch<{
            status: boolean
            revoked?: number
            message?: string
        }>('/sessions/revoke-others', {
            method: 'POST'
        })
    }

    return {
        fetchActiveSessions,
        revokeSession,
        revokeOtherSessions
    }
}
