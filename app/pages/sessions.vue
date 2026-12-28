<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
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

const toTimestamp = (value?: string) => {
    if (!value) return 0
    const ms = new Date(value).getTime()
    return Number.isNaN(ms) ? 0 : ms
}

const sortedSessions = computed(() => {
    return [...sessions.value].sort((a, b) => {
        if (a.is_current && !b.is_current) return -1
        if (!a.is_current && b.is_current) return 1
        const aTime = toTimestamp(a.last_used_at) || toTimestamp(a.created_at)
        const bTime = toTimestamp(b.last_used_at) || toTimestamp(b.created_at)
        return bTime - aTime
    })
})

const otherSessionsCount = computed(() => {
    return sessions.value.filter(s => !s.is_current).length
})

const formatDateTime = (value?: string) => {
    if (!value) return '-'
    const parsed = new Date(value)
    if (Number.isNaN(parsed.getTime())) return value
    return parsed.toLocaleString('id-ID')
}

const loadSessions = async () => {
    isLoading.value = true
    errorMessage.value = ''
    try {
        const res = await fetchActiveSessions()
        if (res?.status) {
            sessions.value = Array.isArray(res.data) ? res.data : []
        } else {
            errorMessage.value = res?.message || 'Gagal memuat daftar session aktif.'
        }
    } catch (error: any) {
        errorMessage.value = error?.data?.message || 'Gagal memuat daftar session aktif.'
    } finally {
        isLoading.value = false
    }
}

const handleRevoke = async (item: ActiveSessionItem) => {
    if (revokingId.value !== null || item.is_current) return
    const deviceLabel = item.device_name || 'device ini'
    if (typeof window !== 'undefined' && !window.confirm(`Putuskan session untuk "${deviceLabel}"?`)) {
        return
    }
    revokingId.value = item.id
    errorMessage.value = ''
    successMessage.value = ''
    try {
        const res = await revokeSession(item.id)
        if (res?.status) {
            successMessage.value = `Session untuk "${deviceLabel}" berhasil diputuskan.`
            await loadSessions()
        } else {
            errorMessage.value = res?.message || 'Gagal memutuskan session device.'
        }
    } catch (error: any) {
        errorMessage.value = error?.data?.message || 'Gagal memutuskan session device.'
    } finally {
        revokingId.value = null
    }
}

const handleRevokeOthers = async () => {
    if (isRevokingAll.value || otherSessionsCount.value === 0) return
    if (typeof window !== 'undefined' && !window.confirm(`Putuskan ${otherSessionsCount.value} session device lain? Device saat ini tetap login.`)) {
        return
    }
    isRevokingAll.value = true
    errorMessage.value = ''
    successMessage.value = ''
    try {
        const res = await revokeOtherSessions()
        if (res?.status) {
            successMessage.value = `${res.revoked ?? 0} session device lain berhasil diputuskan.`
            await loadSessions()
        } else {
            errorMessage.value = res?.message || 'Gagal memutuskan session device lain.'
        }
    } catch (error: any) {
        errorMessage.value = error?.data?.message || 'Gagal memutuskan session device lain.'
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
                <div class="page-title-box d-flex flex-wrap align-items-center justify-content-between gap-2">
                    <div>
                        <h4 class="page-title mb-0">Manage Session & Device Aktif</h4>
                        <small class="text-muted">
                            Pantau dan putuskan session akun ini di berbagai device ({{ sessions.length }} device aktif).
                        </small>
                    </div>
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
                            :disabled="isRevokingAll || isLoading || otherSessionsCount === 0"
                            @click="handleRevokeOthers"
                        >
                            {{ isRevokingAll ? 'Memutuskan...' : `Putuskan Device Lain (${otherSessionsCount})` }}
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
                                <th>Terakhir Aktif</th>
                                <th>Mulai Login</th>
                                <th>Access Expires</th>
                                <th>Refresh Expires</th>
                                <th class="text-end">Aksi</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr v-if="isLoading">
                                <td colspan="7" class="text-center text-muted py-4">Memuat daftar session aktif...</td>
                            </tr>
                            <tr v-else-if="sortedSessions.length === 0">
                                <td colspan="7" class="text-center text-muted py-4">Belum ada session aktif ditemukan.</td>
                            </tr>
                            <tr
                                v-for="item in sortedSessions"
                                :key="item.id"
                                :class="{ 'table-success bg-opacity-10': item.is_current }"
                            >
                                <td class="fw-medium">{{ item.device_name || 'Unknown device' }}</td>
                                <td>
                                    <span
                                        class="badge"
                                        :class="item.is_current ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'"
                                    >
                                        {{ item.is_current ? 'Device saat ini' : 'Aktif' }}
                                    </span>
                                </td>
                                <td>{{ formatDateTime(item.last_used_at) }}</td>
                                <td>{{ formatDateTime(item.created_at) }}</td>
                                <td>{{ formatDateTime(item.access_expires_at) }}</td>
                                <td>{{ formatDateTime(item.expires_at) }}</td>
                                <td class="text-end">
                                    <button
                                        v-if="!item.is_current"
                                        type="button"
                                        class="btn btn-outline-danger btn-sm"
                                        :disabled="revokingId === item.id"
                                        @click="handleRevoke(item)"
                                    >
                                        {{ revokingId === item.id ? 'Memutuskan...' : 'Putuskan' }}
                                    </button>
                                    <span v-else class="text-muted small">Sedang dipakai</span>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</template>
