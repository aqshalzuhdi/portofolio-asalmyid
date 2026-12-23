<script setup lang="ts">
import { ref, computed, watch } from 'vue'
import Swal from 'sweetalert2'
import {
    CAREER_OPS_DEFAULTS,
    CAREER_OPS_DEFAULT_INCLUDE,
    type CareerOpsIncludeFlags,
    type CareerOpsModule,
    type CareerOpsRecord,
    useCareerOps
} from '~/composables/useCareerOps'

const props = defineProps<{
    open: boolean
    jobApplicationId: number | null
    companyName?: string
    positionTitle?: string
}>()

const emit = defineEmits<{
    (e: 'close'): void
    (e: 'generated'): void
}>()

const careerOps = useCareerOps()

const activeTab = ref<'generate' | 'history'>('generate')
const selectedMode = ref<CareerOpsModule>('application_kit')
const isSubmitting = ref(false)
const submitNotice = ref<{ type: 'success' | 'error'; message: string } | null>(null)

const form = ref({
    language: CAREER_OPS_DEFAULTS.language,
    generate_pdf: CAREER_OPS_DEFAULTS.generate_pdf,
    async: true,
    model: '',
    template: '',
    format: 'a4' as 'a4' | 'letter',
    tone: '',
    maxPages: '' as number | '',
    aiProvider: '',
    presetId: '',
    promptId: ''
})

const includeFlags = ref<CareerOpsIncludeFlags>({ ...CAREER_OPS_DEFAULT_INCLUDE })

const historyItems = ref<CareerOpsRecord[]>([])
const isLoadingHistory = ref(false)
const historyError = ref('')
const historyModuleFilter = ref<CareerOpsModule | ''>('')
const selectedRecord = ref<CareerOpsRecord | null>(null)

const modeOptions: Array<{ value: CareerOpsModule; label: string; endpoint: string }> = [
    { value: 'application_kit', label: 'Application Kit (v2)', endpoint: '/v2/application-kit' },
    { value: 'tailored_cv', label: 'Tailored CV (v2)', endpoint: '/v2/tailored-cv' },
    { value: 'cover_letter', label: 'Cover Letter (v1)', endpoint: '/v1/cover-letter' }
]

const includeOptionList: Array<{ key: keyof CareerOpsIncludeFlags; label: string }> = [
    { key: 'tailoredCv', label: 'Tailored CV' },
    { key: 'coverLetter', label: 'Cover Letter' },
    { key: 'cvIngest', label: 'CV Ingest' },
    { key: 'jobEvaluation', label: 'Job Evaluation' },
    { key: 'formAnswers', label: 'Form Answers' },
    { key: 'applyPrefill', label: 'Apply Prefill' },
    { key: 'cvStudioRewrite', label: 'CV Studio Rewrite' }
]

const isAsyncLocked = computed(() => selectedMode.value === 'application_kit')

const activeEndpointLabel = computed(() => {
    const match = modeOptions.find((item) => item.value === selectedMode.value)
    return match ? match.endpoint : ''
})

const extractErrorMessage = (error: any): string => {
    return (
        error?.data?.message ||
        error?.data?.error ||
        error?.message ||
        'Gagal memproses permintaan Career-Ops.'
    )
}

const formatStatusLabel = (status?: string): string => {
    const normalized = String(status || 'unknown').toLowerCase()
    if (normalized === 'completed') return 'Completed'
    if (normalized === 'processing') return 'Processing'
    if (normalized === 'failed') return 'Failed'
    return normalized
}

const formatGapsList = (gaps: CareerOpsRecord['gaps']): string[] => {
    if (Array.isArray(gaps)) {
        return gaps.map((item) => String(item))
    }
    if (typeof gaps === 'string' && gaps.trim()) {
        try {
            const parsed = JSON.parse(gaps)
            return Array.isArray(parsed) ? parsed.map((item) => String(item)) : [gaps]
        } catch {
            return [gaps]
        }
    }
    return []
}

const fetchHistory = async () => {
    if (!props.jobApplicationId) return
    isLoadingHistory.value = true
    historyError.value = ''
    try {
        const res = await careerOps.listRecords({
            job_application_id: props.jobApplicationId,
            module: historyModuleFilter.value,
            per_page: 25,
            sort: '-id'
        })
        const rows = Array.isArray(res?.data) ? res.data : []
        historyItems.value = rows
    } catch (error: any) {
        historyError.value = extractErrorMessage(error)
    } finally {
        isLoadingHistory.value = false
    }
}

const handleGenerate = async () => {
    if (!props.jobApplicationId) return
    if (!form.value.language.trim()) {
        submitNotice.value = { type: 'error', message: 'Field language wajib diisi.' }
        return
    }

    isSubmitting.value = true
    submitNotice.value = null

    try {
        const payload = {
            ...form.value,
            model: '',
            template: '',
            async: isAsyncLocked.value ? true : form.value.async,
            include: { ...includeFlags.value }
        }
        payload.model = typeof form.value.model === 'string' ? form.value.model.trim() : ''
        payload.template = typeof form.value.template === 'string' ? form.value.template.trim() : ''

        let response: any
        if (selectedMode.value === 'application_kit') {
            response = await careerOps.generateApplicationKit(props.jobApplicationId, payload)
        } else if (selectedMode.value === 'tailored_cv') {
            response = await careerOps.generateTailoredCv(props.jobApplicationId, payload)
        } else {
            response = await careerOps.generateCoverLetter(props.jobApplicationId, payload)
        }

        const msg =
            response?.message ||
            (isAsyncLocked.value || payload.async
                ? 'Permintaan masuk antrean Career-Ops. Pantau hasilnya pada tab Riwayat.'
                : 'Pemrosesan sinkron selesai.')

        submitNotice.value = { type: 'success', message: msg }
        emit('generated')
        await fetchHistory()
        activeTab.value = 'history'
    } catch (error: any) {
        submitNotice.value = { type: 'error', message: extractErrorMessage(error) }
    } finally {
        isSubmitting.value = false
    }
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
    try {
        await careerOps.deleteRecord(item.id)
        if (selectedRecord.value?.id === item.id) {
            selectedRecord.value = null
        }
        await fetchHistory()
    } catch (error: any) {
        historyError.value = extractErrorMessage(error)
    }
}

const handleRestore = async (item: CareerOpsRecord) => {
    try {
        await careerOps.restoreRecord(item.id)
        await fetchHistory()
    } catch (error: any) {
        historyError.value = extractErrorMessage(error)
    }
}

const handleForceDelete = async (item: CareerOpsRecord) => {
    const confirm = await Swal.fire({
        title: 'Hapus permanen?',
        text: `Record #${item.id} akan dihapus permanen dan tidak bisa dipulihkan.`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Hapus Permanen',
        cancelButtonText: 'Batal',
        confirmButtonColor: '#B91C1C'
    })
    if (!confirm.isConfirmed) return
    try {
        await careerOps.forceDeleteRecord(item.id)
        if (selectedRecord.value?.id === item.id) {
            selectedRecord.value = null
        }
        await fetchHistory()
    } catch (error: any) {
        historyError.value = extractErrorMessage(error)
    }
}

watch(
    () => props.open,
    (isOpen) => {
        if (isOpen) {
            submitNotice.value = null
            selectedRecord.value = null
            activeTab.value = 'generate'
            form.value.model = ''
            form.value.template = ''
            fetchHistory()
        }
    }
)

watch(historyModuleFilter, () => {
    if (props.open) {
        fetchHistory()
    }
})
</script>

<template>
    <div v-if="open" class="co-backdrop" role="dialog" aria-modal="true" aria-labelledby="careerOpsModalTitle">
        <div class="co-panel">
            <header class="co-header">
                <div>
                    <h2 id="careerOpsModalTitle" class="co-title">Career-Ops Workspace</h2>
                    <p class="co-subtitle">
                        Job Application <span class="co-mono">#{{ jobApplicationId }}</span>
                        <span v-if="companyName"> / {{ companyName }}</span>
                        <span v-if="positionTitle"> ({{ positionTitle }})</span>
                    </p>
                </div>
                <button type="button" class="co-icon-btn" aria-label="Tutup dialog" @click="emit('close')">
                    <i class="uil-times"></i>
                </button>
            </header>

            <nav class="co-tabs" aria-label="Career-Ops sections">
                <button
                    type="button"
                    class="co-tab"
                    :class="{ 'co-tab-active': activeTab === 'generate' }"
                    @click="activeTab = 'generate'"
                >
                    Generate
                </button>
                <button
                    type="button"
                    class="co-tab"
                    :class="{ 'co-tab-active': activeTab === 'history' }"
                    @click="activeTab = 'history'; fetchHistory()"
                >
                    Riwayat ({{ historyItems.length }})
                </button>
            </nav>

            <div class="co-body">
                <section v-if="activeTab === 'generate'" class="co-section">
                    <div class="co-mode-grid">
                        <button
                            v-for="opt in modeOptions"
                            :key="opt.value"
                            type="button"
                            class="co-mode-card"
                            :class="{ 'co-mode-active': selectedMode === opt.value }"
                            @click="selectedMode = opt.value"
                        >
                            <span class="co-mode-label">{{ opt.label }}</span>
                            <span class="co-mode-path co-mono">{{ opt.endpoint }}</span>
                        </button>
                    </div>

                    <div
                        v-if="submitNotice"
                        class="co-alert"
                        :class="submitNotice.type === 'success' ? 'co-alert-success' : 'co-alert-danger'"
                    >
                        {{ submitNotice.message }}
                    </div>

                    <form class="co-form" @submit.prevent="handleGenerate">
                        <div class="co-grid-2">
                            <div class="co-field">
                                <label class="co-label" for="co-language">Language</label>
                                <select id="co-language" v-model="form.language" class="co-input">
                                    <option value="en">English (en)</option>
                                    <option value="id">Bahasa Indonesia (id)</option>
                                </select>
                            </div>

                            <div class="co-field">
                                <label class="co-label" for="co-format">Format PDF</label>
                                <select id="co-format" v-model="form.format" class="co-input">
                                    <option value="a4">A4</option>
                                    <option value="letter">Letter</option>
                                </select>
                            </div>
                        </div>

                        <div class="co-grid-2">
                            <div class="co-field">
                                <label class="co-label" for="co-model">Model (Opsional)</label>
                                <input
                                    id="co-model"
                                    v-model="form.model"
                                    type="text"
                                    class="co-input"
                                    placeholder="Kosong = default Career-Ops API"
                                />
                                <span class="co-hint">Biarkan kosong untuk pemilihan model otomatis dari server.</span>
                            </div>

                            <div class="co-field">
                                <label class="co-label" for="co-template">Template (Opsional)</label>
                                <input
                                    id="co-template"
                                    v-model="form.template"
                                    type="text"
                                    class="co-input"
                                    placeholder="Kosong = default Career-Ops API"
                                />
                                <span class="co-hint">Biarkan kosong untuk template default dari Career-Ops.</span>
                            </div>
                        </div>

                        <div v-if="selectedMode === 'application_kit'" class="co-field">
                            <label class="co-label" for="co-tone">Tone (Opsional)</label>
                            <input
                                id="co-tone"
                                v-model="form.tone"
                                type="text"
                                class="co-input"
                                placeholder="Contoh: formal professional, technical direct"
                            />
                        </div>

                        <div v-if="selectedMode === 'tailored_cv'" class="co-field">
                            <label class="co-label" for="co-max-pages">Max Pages (Opsional, 1-20)</label>
                            <input
                                id="co-max-pages"
                                v-model="form.maxPages"
                                type="number"
                                min="1"
                                max="20"
                                class="co-input"
                                placeholder="Kosong = default"
                            />
                        </div>

                        <div v-if="selectedMode === 'application_kit'" class="co-field">
                            <span class="co-label">Modul yang disertakan (include)</span>
                            <div class="co-check-grid">
                                <label
                                    v-for="item in includeOptionList"
                                    :key="item.key"
                                    class="co-check"
                                >
                                    <input
                                        v-model="includeFlags[item.key]"
                                        type="checkbox"
                                    />
                                    <span>{{ item.label }}</span>
                                </label>
                            </div>
                        </div>

                        <div class="co-switch-row">
                            <label class="co-check">
                                <input v-model="form.generate_pdf" type="checkbox" />
                                <span>Generate PDF</span>
                            </label>

                            <label class="co-check" :class="{ 'co-disabled': isAsyncLocked }">
                                <input
                                    v-model="form.async"
                                    type="checkbox"
                                    :disabled="isAsyncLocked"
                                />
                                <span>
                                    Async Queue
                                    <span v-if="isAsyncLocked" class="co-hint">(Wajib aktif pada v2 application-kit)</span>
                                </span>
                            </label>
                        </div>

                        <div class="co-footer-actions">
                            <span class="co-endpoint-meta co-mono">Target: {{ activeEndpointLabel }}</span>
                            <div class="co-btn-group">
                                <button type="button" class="co-btn co-btn-secondary" @click="emit('close')">
                                    Batal
                                </button>
                                <button
                                    type="submit"
                                    class="co-btn co-btn-primary"
                                    :disabled="isSubmitting"
                                >
                                    {{ isSubmitting ? 'Memproses...' : 'Jalankan Generate' }}
                                </button>
                            </div>
                        </div>
                    </form>
                </section>

                <section v-else class="co-section">
                    <div class="co-toolbar">
                        <select v-model="historyModuleFilter" class="co-input co-filter-select" aria-label="Filter modul">
                            <option value="">Semua modul</option>
                            <option value="application_kit">application_kit</option>
                            <option value="tailored_cv">tailored_cv</option>
                            <option value="cover_letter">cover_letter</option>
                        </select>
                        <button
                            type="button"
                            class="co-btn co-btn-secondary"
                            :disabled="isLoadingHistory"
                            @click="fetchHistory"
                        >
                            {{ isLoadingHistory ? 'Memuat...' : 'Refresh' }}
                        </button>
                    </div>

                    <div v-if="historyError" class="co-alert co-alert-danger">
                        {{ historyError }}
                    </div>

                    <div v-if="isLoadingHistory" class="co-empty">Memuat riwayat Career-Ops...</div>
                    <div v-else-if="historyItems.length === 0" class="co-empty">
                        Belum ada riwayat generate untuk lamaran ini.
                    </div>
                    <div v-else class="co-table-wrap">
                        <table class="co-table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Modul</th>
                                    <th>Status</th>
                                    <th>Model</th>
                                    <th>Skor</th>
                                    <th>Aksi</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr v-for="item in historyItems" :key="item.id">
                                    <td class="co-mono">#{{ item.id }}</td>
                                    <td class="co-mono">{{ item.module || 'tailored_cv' }}</td>
                                    <td>
                                        <span class="co-badge" :class="`co-badge-${String(item.status || '').toLowerCase()}`">
                                            {{ formatStatusLabel(item.status) }}
                                        </span>
                                    </td>
                                    <td class="co-mono">{{ item.model || 'default' }}</td>
                                    <td class="co-mono">{{ item.match_score ?? '-' }}</td>
                                    <td>
                                        <div class="co-row-actions">
                                            <button type="button" class="co-link-btn" @click="openDetail(item)">
                                                Detail
                                            </button>
                                            <a
                                                v-if="item.cv_pdf_url"
                                                :href="item.cv_pdf_url"
                                                target="_blank"
                                                rel="noopener noreferrer"
                                                class="co-link-btn"
                                            >
                                                CV PDF
                                            </a>
                                            <a
                                                v-if="item.cover_letter_pdf_url"
                                                :href="item.cover_letter_pdf_url"
                                                target="_blank"
                                                rel="noopener noreferrer"
                                                class="co-link-btn"
                                            >
                                                CL PDF
                                            </a>
                                            <button
                                                v-if="!item.deleted_at"
                                                type="button"
                                                class="co-link-btn co-link-danger"
                                                @click="handleDelete(item)"
                                            >
                                                Hapus
                                            </button>
                                            <template v-else>
                                                <button type="button" class="co-link-btn" @click="handleRestore(item)">
                                                    Restore
                                                </button>
                                                <button
                                                    type="button"
                                                    class="co-link-btn co-link-danger"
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

                    <div v-if="selectedRecord" class="co-detail-box">
                        <div class="co-detail-header">
                            <span class="co-detail-title">Detail Record <span class="co-mono">#{{ selectedRecord.id }}</span></span>
                            <button type="button" class="co-link-btn" @click="selectedRecord = null">Tutup</button>
                        </div>

                        <div v-if="selectedRecord.error_message" class="co-alert co-alert-danger">
                            {{ selectedRecord.error_message }}
                        </div>

                        <div v-if="selectedRecord.fit_summary" class="co-detail-block">
                            <div class="co-detail-label">Fit Summary</div>
                            <p class="co-detail-text">{{ selectedRecord.fit_summary }}</p>
                        </div>

                        <div v-if="formatGapsList(selectedRecord.gaps).length > 0" class="co-detail-block">
                            <div class="co-detail-label">Gaps</div>
                            <ul class="co-detail-list">
                                <li v-for="(gap, idx) in formatGapsList(selectedRecord.gaps)" :key="idx">
                                    {{ gap }}
                                </li>
                            </ul>
                        </div>

                        <div v-if="selectedRecord.tailored_cv_markdown" class="co-detail-block">
                            <div class="co-detail-label">Tailored CV (Markdown)</div>
                            <pre class="co-pre">{{ selectedRecord.tailored_cv_markdown }}</pre>
                        </div>

                        <div v-if="selectedRecord.cover_letter" class="co-detail-block">
                            <div class="co-detail-label">Cover Letter</div>
                            <pre class="co-pre">{{ selectedRecord.cover_letter }}</pre>
                        </div>
                    </div>
                </section>
            </div>
        </div>
    </div>
</template>

<style scoped>
.co-backdrop {
    position: fixed;
    inset: 0;
    z-index: 1080;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 20px;
    background: rgba(24, 24, 27, 0.48);
}

.co-panel {
    width: 100%;
    max-width: 820px;
    max-height: 90vh;
    display: flex;
    flex-direction: column;
    background: #FFFFFF;
    color: #18181B;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    overflow: hidden;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    font-size: 14px;
    line-height: 1.5;
}

.co-header {
    display: flex;
    align-items: flex-start;
    justify-content: space-between;
    gap: 16px;
    padding: 16px 20px;
    border-bottom: 1px solid #E4E4E7;
    background: #FAFAFA;
}

.co-title {
    margin: 0;
    font-size: 16px;
    font-weight: 600;
    color: #18181B;
}

.co-subtitle {
    margin: 2px 0 0;
    font-size: 13px;
    color: #71717A;
}

.co-icon-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 32px;
    height: 32px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FFFFFF;
    color: #3F3F46;
    cursor: pointer;
}

.co-icon-btn:focus-visible,
.co-tab:focus-visible,
.co-mode-card:focus-visible,
.co-input:focus-visible,
.co-btn:focus-visible,
.co-link-btn:focus-visible {
    outline: 2px solid #0F766E;
    outline-offset: 1px;
}

.co-tabs {
    display: flex;
    gap: 4px;
    padding: 0 20px;
    border-bottom: 1px solid #E4E4E7;
    background: #FFFFFF;
}

.co-tab {
    padding: 10px 14px;
    border: none;
    border-bottom: 2px solid transparent;
    background: transparent;
    color: #71717A;
    font-size: 13px;
    font-weight: 500;
    cursor: pointer;
}

.co-tab-active {
    color: #0F766E;
    border-bottom-color: #0F766E;
}

.co-body {
    padding: 20px;
    overflow-y: auto;
    flex: 1;
}

.co-section {
    display: flex;
    flex-direction: column;
    gap: 16px;
}

.co-mode-grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 10px;
}

.co-mode-card {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: 4px;
    padding: 12px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
    color: #18181B;
    cursor: pointer;
    text-align: left;
}

.co-mode-active {
    background: #F0FDFA;
    border-color: #0F766E;
}

.co-mode-label {
    font-size: 13px;
    font-weight: 600;
}

.co-mode-path {
    font-size: 12px;
    color: #71717A;
}

.co-form {
    display: flex;
    flex-direction: column;
    gap: 14px;
}

.co-grid-2 {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 14px;
}

.co-field {
    display: flex;
    flex-direction: column;
    gap: 6px;
}

.co-label {
    font-size: 12px;
    font-weight: 600;
    color: #3F3F46;
}

.co-input {
    width: 100%;
    padding: 8px 10px;
    border: 1px solid #D4D4D8;
    border-radius: 6px;
    background: #FFFFFF;
    color: #18181B;
    font-size: 13px;
}

.co-hint {
    font-size: 12px;
    color: #71717A;
}

.co-check-grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 8px;
    padding: 12px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
}

.co-check {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    font-size: 13px;
    color: #3F3F46;
    cursor: pointer;
}

.co-disabled {
    cursor: not-allowed;
    color: #71717A;
}

.co-switch-row {
    display: flex;
    flex-wrap: wrap;
    gap: 20px;
    padding-top: 4px;
}

.co-footer-actions {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding-top: 14px;
    border-top: 1px solid #E4E4E7;
}

.co-endpoint-meta {
    font-size: 12px;
    color: #71717A;
}

.co-btn-group {
    display: flex;
    gap: 8px;
}

.co-btn {
    padding: 8px 14px;
    border-radius: 6px;
    font-size: 13px;
    font-weight: 500;
    cursor: pointer;
    border: 1px solid transparent;
}

.co-btn:disabled {
    cursor: not-allowed;
    opacity: 0.65;
}

.co-btn-primary {
    background: #0F766E;
    color: #FFFFFF;
}

.co-btn-primary:hover:not(:disabled) {
    background: #115E59;
}

.co-btn-secondary {
    background: #FFFFFF;
    color: #18181B;
    border-color: #D4D4D8;
}

.co-alert {
    padding: 10px 12px;
    border-radius: 6px;
    font-size: 13px;
    border: 1px solid #E4E4E7;
}

.co-alert-success {
    background: #F0FDFA;
    border-color: #99F6E4;
    color: #0F766E;
}

.co-alert-danger {
    background: #FEF2F2;
    border-color: #FECACA;
    color: #B91C1C;
}

.co-toolbar {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
}

.co-filter-select {
    max-width: 220px;
}

.co-empty {
    padding: 28px 16px;
    text-align: center;
    color: #71717A;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
}

.co-table-wrap {
    overflow-x: auto;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
}

.co-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 13px;
}

.co-table th {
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

.co-table td {
    padding: 10px 12px;
    border-bottom: 1px solid #E4E4E7;
    color: #18181B;
    vertical-align: middle;
}

.co-table tr:last-child td {
    border-bottom: none;
}

.co-badge {
    display: inline-flex;
    align-items: center;
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 11px;
    font-weight: 600;
    border: 1px solid #E4E4E7;
    background: #F4F4F5;
    color: #3F3F46;
}

.co-badge-completed {
    background: #F0FDFA;
    border-color: #99F6E4;
    color: #0F766E;
}

.co-badge-failed {
    background: #FEF2F2;
    border-color: #FECACA;
    color: #B91C1C;
}

.co-row-actions {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
}

.co-link-btn {
    border: none;
    background: transparent;
    padding: 0;
    color: #0F766E;
    font-size: 12px;
    font-weight: 500;
    text-decoration: none;
    cursor: pointer;
}

.co-link-danger {
    color: #B91C1C;
}

.co-detail-box {
    display: flex;
    flex-direction: column;
    gap: 12px;
    padding: 16px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
}

.co-detail-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
}

.co-detail-title {
    font-weight: 600;
    color: #18181B;
}

.co-detail-block {
    display: flex;
    flex-direction: column;
    gap: 4px;
}

.co-detail-label {
    font-size: 11px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    color: #71717A;
}

.co-detail-text {
    margin: 0;
    color: #3F3F46;
    font-size: 13px;
}

.co-detail-list {
    margin: 0;
    padding-left: 18px;
    font-size: 13px;
    color: #3F3F46;
}

.co-pre {
    margin: 0;
    padding: 12px;
    max-height: 220px;
    overflow: auto;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FFFFFF;
    color: #18181B;
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-size: 12px;
    white-space: pre-wrap;
}

.co-mono {
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-variant-numeric: tabular-nums;
}

@media (max-width: 720px) {
    .co-mode-grid,
    .co-grid-2,
    .co-check-grid {
        grid-template-columns: 1fr;
    }

    .co-footer-actions {
        flex-direction: column;
        align-items: flex-start;
    }
}
</style>
