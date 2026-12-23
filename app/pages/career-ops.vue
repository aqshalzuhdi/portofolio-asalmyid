<script setup lang="ts">
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, watch } from 'vue'
import Swal from 'sweetalert2'
import {
    type CareerOpsModule,
    type CareerOpsRecord,
    useCareerOps
} from '~/composables/useCareerOps'

const careerOps = useCareerOps()

const records = ref<CareerOpsRecord[]>([])
const isLoading = ref(false)
const errorMessage = ref('')
const filterModule = ref<CareerOpsModule | ''>('')
const filterStatus = ref('')
const filterJobApplicationId = ref('')
const selectedRecord = ref<CareerOpsRecord | null>(null)

const modalOpen = ref(false)
const activeJobAppId = ref<number | null>(null)
const activeCompany = ref('')
const activePosition = ref('')

const formatStatusLabel = (status?: string): string => {
    const normalized = String(status || 'unknown').toLowerCase()
    if (normalized === 'completed') return 'Completed'
    if (normalized === 'processing') return 'Processing'
    if (normalized === 'failed') return 'Failed'
    return normalized
}

const fetchRecords = async () => {
    isLoading.value = true
    errorMessage.value = ''
    try {
        const res = await careerOps.listRecords({
            module: filterModule.value,
            status: filterStatus.value,
            job_application_id: filterJobApplicationId.value.trim(),
            per_page: 50,
            sort: '-id'
        })
        records.value = Array.isArray(res?.data) ? res.data : []
    } catch (error: any) {
        errorMessage.value = error?.data?.message || error?.message || 'Gagal memuat riwayat Career-Ops.'
    } finally {
        isLoading.value = false
    }
}

const openGenerateModal = (jobAppId: number, company?: string, role?: string) => {
    activeJobAppId.value = jobAppId
    activeCompany.value = company || ''
    activePosition.value = role || ''
    modalOpen.value = true
}

const openDetail = async (item: CareerOpsRecord) => {
    selectedRecord.value = item
    try {
        const res = await careerOps.getRecord(item.id)
        if (res?.data && typeof res.data === 'object') {
            selectedRecord.value = res.data
        }
    } catch {
        selectedRecord.value = item
    }
}

const handleDelete = async (item: CareerOpsRecord) => {
    const confirm = await Swal.fire({
        title: 'Hapus record ini?',
        text: `Record #${item.id} akan dipindahkan ke trash.`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Hapus',
        cancelButtonText: 'Batal',
        confirmButtonColor: '#B91C1C'
    })
    if (!confirm.isConfirmed) return
    await careerOps.deleteRecord(item.id)
    if (selectedRecord.value?.id === item.id) {
        selectedRecord.value = null
    }
    await fetchRecords()
}

const handleRestore = async (item: CareerOpsRecord) => {
    await careerOps.restoreRecord(item.id)
    await fetchRecords()
}

const handleForceDelete = async (item: CareerOpsRecord) => {
    const confirm = await Swal.fire({
        title: 'Hapus permanen?',
        text: `Record #${item.id} tidak dapat dipulihkan setelah dihapus permanen.`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Hapus Permanen',
        cancelButtonText: 'Batal',
        confirmButtonColor: '#B91C1C'
    })
    if (!confirm.isConfirmed) return
    await careerOps.forceDeleteRecord(item.id)
    if (selectedRecord.value?.id === item.id) {
        selectedRecord.value = null
    }
    await fetchRecords()
}

watch([filterModule, filterStatus], () => {
    fetchRecords()
})

onMounted(() => {
    fetchRecords()
})
</script>

<template>
    <div class="cop-page">
        <header class="cop-header">
            <div>
                <h1 class="cop-title">Career-Ops</h1>
                <p class="cop-subtitle">
                    Riwayat generate Application Kit (v2), Tailored CV (v2), dan Cover Letter (v1).
                </p>
            </div>
            <button type="button" class="cop-btn cop-btn-secondary" :disabled="isLoading" @click="fetchRecords">
                {{ isLoading ? 'Memuat...' : 'Refresh' }}
            </button>
        </header>

        <section class="cop-filters">
            <input
                v-model="filterJobApplicationId"
                type="number"
                class="cop-input"
                placeholder="Filter Job Application ID"
                @keyup.enter="fetchRecords"
            />
            <select v-model="filterModule" class="cop-input" aria-label="Filter modul">
                <option value="">Semua modul</option>
                <option value="application_kit">application_kit</option>
                <option value="tailored_cv">tailored_cv</option>
                <option value="cover_letter">cover_letter</option>
            </select>
            <select v-model="filterStatus" class="cop-input" aria-label="Filter status">
                <option value="">Semua status</option>
                <option value="completed">completed</option>
                <option value="processing">processing</option>
                <option value="failed">failed</option>
            </select>
            <button type="button" class="cop-btn cop-btn-primary" @click="fetchRecords">
                Terapkan
            </button>
        </section>

        <div v-if="errorMessage" class="cop-alert">{{ errorMessage }}</div>

        <section class="cop-card">
            <div v-if="isLoading" class="cop-empty">Memuat data...</div>
            <div v-else-if="records.length === 0" class="cop-empty">
                Tidak ada record Career-Ops yang sesuai filter.
            </div>
            <div v-else class="cop-table-wrap">
                <table class="cop-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Job App</th>
                            <th>Modul</th>
                            <th>Status</th>
                            <th>Model</th>
                            <th>Skor</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr v-for="item in records" :key="item.id">
                            <td class="cop-mono">#{{ item.id }}</td>
                            <td class="cop-mono">#{{ item.job_application_id }}</td>
                            <td class="cop-mono">{{ item.module || 'tailored_cv' }}</td>
                            <td>
                                <span class="cop-badge" :class="`cop-badge-${String(item.status || '').toLowerCase()}`">
                                    {{ formatStatusLabel(item.status) }}
                                </span>
                            </td>
                            <td class="cop-mono">{{ item.model || 'default' }}</td>
                            <td class="cop-mono">{{ item.match_score ?? '-' }}</td>
                            <td>
                                <div class="cop-actions">
                                    <button
                                        type="button"
                                        class="cop-link"
                                        @click="openGenerateModal(item.job_application_id, item.company, item.role)"
                                    >
                                        Generate Ulang
                                    </button>
                                    <button type="button" class="cop-link" @click="openDetail(item)">
                                        Detail
                                    </button>
                                    <button
                                        v-if="!item.deleted_at"
                                        type="button"
                                        class="cop-link cop-link-danger"
                                        @click="handleDelete(item)"
                                    >
                                        Hapus
                                    </button>
                                    <template v-else>
                                        <button type="button" class="cop-link" @click="handleRestore(item)">
                                            Restore
                                        </button>
                                        <button
                                            type="button"
                                            class="cop-link cop-link-danger"
                                            @click="handleForceDelete(item)"
                                        >
                                            Force Delete
                                        </button>
                                    </template>
                                </div>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </section>

        <section v-if="selectedRecord" class="cop-card cop-detail">
            <div class="cop-detail-head">
                <h2 class="cop-detail-title">Detail Record <span class="cop-mono">#{{ selectedRecord.id }}</span></h2>
                <button type="button" class="cop-link" @click="selectedRecord = null">Tutup</button>
            </div>
            <p v-if="selectedRecord.fit_summary" class="cop-text">{{ selectedRecord.fit_summary }}</p>
            <pre v-if="selectedRecord.tailored_cv_markdown" class="cop-pre">{{ selectedRecord.tailored_cv_markdown }}</pre>
            <pre v-if="selectedRecord.cover_letter" class="cop-pre">{{ selectedRecord.cover_letter }}</pre>
        </section>

        <CareerOpsModal
            :open="modalOpen"
            :job-application-id="activeJobAppId"
            :company-name="activeCompany"
            :position-title="activePosition"
            @close="modalOpen = false"
            @generated="fetchRecords"
        />
    </div>
</template>

<style scoped>
.cop-page {
    max-width: 1120px;
    margin: 0 auto;
    padding: 24px 0;
    display: flex;
    flex-direction: column;
    gap: 16px;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    font-size: 14px;
    line-height: 1.5;
    color: #18181B;
}

.cop-header {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: 16px;
}

.cop-title {
    margin: 0;
    font-size: 20px;
    font-weight: 600;
}

.cop-subtitle {
    margin: 4px 0 0;
    font-size: 13px;
    color: #71717A;
}

.cop-filters {
    display: grid;
    grid-template-columns: 1fr 1fr 1fr auto;
    gap: 10px;
    padding: 14px;
    background: #FFFFFF;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
}

.cop-input {
    width: 100%;
    padding: 8px 10px;
    border: 1px solid #D4D4D8;
    border-radius: 6px;
    background: #FFFFFF;
    color: #18181B;
    font-size: 13px;
}

.cop-card {
    background: #FFFFFF;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    overflow: hidden;
}

.cop-empty {
    padding: 32px 16px;
    text-align: center;
    color: #71717A;
}

.cop-table-wrap {
    overflow-x: auto;
}

.cop-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 13px;
}

.cop-table th {
    padding: 10px 12px;
    text-align: left;
    font-size: 11px;
    font-weight: 600;
    letter-spacing: 0.04em;
    text-transform: uppercase;
    color: #71717A;
    background: #FAFAFA;
    border-bottom: 1px solid #E4E4E7;
}

.cop-table td {
    padding: 10px 12px;
    border-bottom: 1px solid #E4E4E7;
    vertical-align: middle;
}

.cop-table tr:last-child td {
    border-bottom: none;
}

.cop-badge {
    display: inline-flex;
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 11px;
    font-weight: 600;
    border: 1px solid #E4E4E7;
    background: #F4F4F5;
    color: #3F3F46;
}

.cop-badge-completed {
    background: #F0FDFA;
    border-color: #99F6E4;
    color: #0F766E;
}

.cop-badge-failed {
    background: #FEF2F2;
    border-color: #FECACA;
    color: #B91C1C;
}

.cop-actions {
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
}

.cop-btn {
    padding: 8px 14px;
    border-radius: 6px;
    font-size: 13px;
    font-weight: 500;
    border: 1px solid transparent;
    cursor: pointer;
}

.cop-btn:disabled {
    cursor: not-allowed;
    opacity: 0.65;
}

.cop-btn-primary {
    background: #0F766E;
    color: #FFFFFF;
}

.cop-btn-secondary {
    background: #FFFFFF;
    color: #18181B;
    border-color: #D4D4D8;
}

.cop-link {
    padding: 0;
    border: none;
    background: transparent;
    color: #0F766E;
    font-size: 12px;
    font-weight: 500;
    cursor: pointer;
}

.cop-link-danger {
    color: #B91C1C;
}

.cop-alert {
    padding: 10px 12px;
    border: 1px solid #FECACA;
    border-radius: 6px;
    background: #FEF2F2;
    color: #B91C1C;
    font-size: 13px;
}

.cop-detail {
    padding: 16px;
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.cop-detail-head {
    display: flex;
    align-items: center;
    justify-content: space-between;
}

.cop-detail-title {
    margin: 0;
    font-size: 15px;
    font-weight: 600;
}

.cop-text {
    margin: 0;
    color: #3F3F46;
}

.cop-pre {
    margin: 0;
    padding: 12px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-size: 12px;
    max-height: 280px;
    overflow: auto;
    white-space: pre-wrap;
}

.cop-mono {
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-variant-numeric: tabular-nums;
}

@media (max-width: 720px) {
    .cop-filters {
        grid-template-columns: 1fr;
    }
}
</style>
