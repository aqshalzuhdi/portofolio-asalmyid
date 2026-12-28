<script setup lang="ts">
import { ref, onMounted } from 'vue'
import type { ActiveSessionItem } from '~/composables/useSessions'

definePageMeta({
    middleware: ['auth']
})

const { fetchActiveSessions, revokeSession, revokeOtherSessions } = useSessions()

const sessions = ref<ActiveSessionItem[]>([])
const isLoading = ref(false)
const isRevokingAll = ref(false)
const revokingId = ref<string | number | null>(null)
const errorMessage = ref('')
const successMessage = ref('')

const formatDateTime = (value?: string) => {
    if (!value) return '-'
    const parsed = new Date(value)
    if (Number.isNaN(parsed.getTime())) return value
    return parsed.toLocaleString()
}

const loadSessions = async () => {
    isLoading.value = true
    errorMessage.value = ''
    try {
        const res = await fetchActiveSessions()
        if (res?.status) {
            sessions.value = Array.isArray(res.data) ? res.data : []
        } else {
            errorMessage.value = res?.message || 'Unable to load active sessions.'
        }
    } catch (error: any) {
        errorMessage.value = error?.data?.message || 'Unable to load active sessions.'
    } finally {
        isLoading.value = false
    }
}

const handleRevoke = async (item: ActiveSessionItem) => {
    if (revokingId.value !== null) return
    revokingId.value = item.id
    errorMessage.value = ''
    successMessage.value = ''
    try {
        const res = await revokeSession(item.id)
        if (res?.status) {
            successMessage.value = 'Device session revoked.'
            await loadSessions()
        } else {
            errorMessage.value = res?.message || 'Unable to revoke session.'
        }
    } catch (error: any) {
        errorMessage.value = error?.data?.message || 'Unable to revoke session.'
    } finally {
        revokingId.value = null
    }
}

const handleRevokeOthers = async () => {
    if (isRevokingAll.value) return
    isRevokingAll.value = true
    errorMessage.value = ''
    successMessage.value = ''
    try {
        const res = await revokeOtherSessions()
        if (res?.status) {
            successMessage.value = `Revoked ${res.revoked ?? 0} other session(s).`
            await loadSessions()
        } else {
            errorMessage.value = res?.message || 'Unable to revoke other sessions.'
        }
    } catch (error: any) {
        errorMessage.value = error?.data?.message || 'Unable to revoke other sessions.'
    } finally {
        isRevokingAll.value = false
    }
}

onMounted(() => {
    loadSessions()
})
</script>

<template>
    <div class="container-fluid">
        <div class="row">
            <div class="col-12">
                <div class="page-title-box d-flex align-items-center justify-content-between">
                    <h4 class="page-title mb-0">Active Sessions</h4>
                    <div class="d-flex gap-2">
                        <button
                            type="button"
                            class="btn btn-light btn-sm"
                            :disabled="isLoading"
                            @click="loadSessions"
                        >
                            Refresh
                        </button>
                        <button
                            type="button"
                            class="btn btn-danger btn-sm"
                            :disabled="isRevokingAll || isLoading || sessions.filter(s => !s.is_current).length === 0"
                            @click="handleRevokeOthers"
                        >
                            {{ isRevokingAll ? 'Revoking...' : 'Revoke Other Devices' }}
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <div v-if="successMessage" class="alert alert-success py-2">{{ successMessage }}</div>
        <div v-if="errorMessage" class="alert alert-danger py-2">{{ errorMessage }}</div>

        <div class="card">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover table-centered mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>Device</th>
                                <th>Status</th>
                                <th>Access Expires</th>
                                <th>Refresh Expires</th>
                                <th class="text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr v-if="isLoading">
                                <td colspan="5" class="text-center text-muted py-4">Loading active sessions...</td>
                            </tr>
                            <tr v-else-if="sessions.length === 0">
                                <td colspan="5" class="text-center text-muted py-4">No active sessions found.</td>
                            </tr>
                            <tr v-for="item in sessions" :key="item.id">
                                <td class="fw-medium">{{ item.device_name || 'Unknown device' }}</td>
                                <td>
                                    <span
                                        class="badge"
                                        :class="item.is_current ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'"
                                    >
                                        {{ item.is_current ? 'Current' : 'Active' }}
                                    </span>
                                </td>
                                <td>{{ formatDateTime(item.access_expires_at) }}</td>
                                <td>{{ formatDateTime(item.expires_at) }}</td>
                                <td class="text-end">
                                    <button
                                        type="button"
                                        class="btn btn-outline-danger btn-sm"
                                        :disabled="revokingId === item.id || item.is_current"
                                        @click="handleRevoke(item)"
                                    >
                                        {{ revokingId === item.id ? 'Revoking...' : 'Revoke' }}
                                    </button>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</template>
