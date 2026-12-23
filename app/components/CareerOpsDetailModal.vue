<script setup lang="ts">
import { ref, computed, watch, onBeforeUnmount, nextTick } from 'vue'
import { type CareerOpsAnswer, type CareerOpsRecord, useCareerOps } from '~/composables/useCareerOps'

const props = defineProps<{
    open: boolean
    recordId: number | null
    initialRecord?: CareerOpsRecord | null
}>()

const emit = defineEmits<{
    (e: 'close'): void
}>()

const careerOps = useCareerOps()

const isLoading = ref(false)
const errorMessage = ref('')
const record = ref<CareerOpsRecord | null>(null)
const copiedKey = ref('')

const safeParseJson = <T>(raw: unknown, fallback: T): T => {
    if (raw === undefined || raw === null) return fallback
    if (typeof raw === 'string') {
        const trimmed = raw.trim()
        if (!trimmed) return fallback
        try {
            return JSON.parse(trimmed) as T
        } catch {
            return fallback
        }
    }
    return raw as T
}

const formatModuleLabel = (mod?: string): string => {
    const val = String(mod || '').trim().toLowerCase()
    if (val === 'application_kit') return 'Application Kit'
    if (val === 'cover_letter') return 'Cover Letter'
    if (val === 'tailored_cv') return 'Tailored CV'
    return mod ? String(mod) : '-'
}

const formatDateTime = (value?: string | null): string => {
    const raw = String(value || '').trim()
    if (!raw) return '-'
    const parsed = new Date(raw)
    if (Number.isNaN(parsed.getTime())) return raw
    return parsed.toLocaleString('id-ID', {
        year: 'numeric',
        month: 'short',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
    })
}

const formatOutreachLabel = (key: string): string => {
    return key
        .replace(/([A-Z])/g, ' $1')
        .replace(/_/g, ' ')
        .replace(/\s+/g, ' ')
        .trim()
        .replace(/^./, (ch) => ch.toUpperCase())
}

const formatBoolLabel = (val?: boolean | null): string => {
    if (val === true) return 'Ya'
    if (val === false) return 'Tidak'
    return '-'
}

const formatModeLabel = (val?: boolean | null): string => {
    if (val === true) return 'Async'
    if (val === false) return 'Sync'
    return '-'
}

const formatGapsList = computed<string[]>(() => {
    const gaps = record.value?.gaps
    const parsed = safeParseJson<unknown>(gaps, gaps)
    if (Array.isArray(parsed)) {
        return parsed.map((item) => String(item).trim()).filter(Boolean)
    }
    if (typeof gaps === 'string' && gaps.trim()) {
        return [gaps.trim()]
    }
    return []
})

const formatPdfErrors = computed<string[]>(() => {
    const raw = record.value?.pdf_errors
    const parsed = safeParseJson<unknown>(raw, raw)
    if (Array.isArray(parsed)) {
        return parsed.map((item) => String(item).trim()).filter(Boolean)
    }
    if (typeof raw === 'string' && raw.trim()) {
        return [raw.trim()]
    }
    return []
})

const formatAnswers = computed<CareerOpsAnswer[]>(() => {
    const raw = record.value?.answers
    const parsed = safeParseJson<unknown>(raw, [])
    if (!Array.isArray(parsed)) return []
    return parsed
        .filter((item): item is Record<string, unknown> => Boolean(item) && typeof item === 'object')
        .map((item) => ({
            question: item.question !== undefined && item.question !== null ? String(item.question) : '',
            answer: item.answer !== undefined && item.answer !== null ? String(item.answer) : '',
            needsConfirmation: Boolean(item.needsConfirmation)
        }))
        .filter((item) => item.question || item.answer)
})

const formatOutreachEntries = computed<Array<{ key: string; label: string; value: string }>>(() => {
    const raw = record.value?.outreach
    const parsed = safeParseJson<unknown>(raw, null)
    if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) return []
    return Object.entries(parsed as Record<string, unknown>)
        .map(([key, value]) => ({
            key,
            label: formatOutreachLabel(key),
            value: value !== undefined && value !== null ? String(value).trim() : ''
        }))
        .filter((entry) => entry.value !== '')
})

const formattedCvPayload = computed<string>(() => {
    const raw = record.value?.cv_payload
    const parsed = safeParseJson<unknown>(raw, null)
    if (!parsed || typeof parsed !== 'object') return ''
    if (!Array.isArray(parsed) && Object.keys(parsed as Record<string, unknown>).length === 0) return ''
    try {
        return JSON.stringify(parsed, null, 2)
    } catch {
        return ''
    }
})

const hasPdfSection = computed<boolean>(() => {
    const r = record.value
    if (!r) return false
    return Boolean(
        r.cv_pdf_url ||
        r.cv_pdf_file_name ||
        r.cv_pdf_file_id ||
        r.cover_letter_pdf_url ||
        r.cover_letter_pdf_file_name ||
        r.cover_letter_pdf_file_id
    )
})

const copyText = async (key: string, value: string) => {
    if (!value || typeof navigator === 'undefined' || !navigator.clipboard) return
    try {
        await navigator.clipboard.writeText(value)
        copiedKey.value = key
        setTimeout(() => {
            if (copiedKey.value === key) copiedKey.value = ''
        }, 1500)
    } catch {
    }
}

const lockBodyScroll = () => {
    if (typeof document === 'undefined') return
    document.documentElement.classList.add('modal-open')
    document.body.classList.add('modal-open')
}

const unlockBodyScrollIfIdle = async () => {
    if (typeof document === 'undefined') return
    await nextTick()
    if (document.querySelectorAll('.modal.show.d-block').length === 0) {
        document.documentElement.classList.remove('modal-open')
        document.body.classList.remove('modal-open')
    }
}

const fetchDetail = async () => {
    if (!props.recordId) return
    isLoading.value = true
    errorMessage.value = ''
    record.value = props.initialRecord || null
    try {
        const res = await careerOps.getRecord(props.recordId)
        if (res?.data && typeof res.data === 'object') {
            record.value = res.data
        }
    } catch (error: any) {
        if (!record.value) {
            errorMessage.value = error?.data?.message || error?.message || 'Gagal memuat detail record.'
        }
    } finally {
        isLoading.value = false
    }
}

watch(
    () => [props.open, props.recordId],
    ([isOpen]) => {
        if (isOpen) {
            lockBodyScroll()
            if (props.recordId) {
                fetchDetail()
            }
        } else {
            copiedKey.value = ''
            unlockBodyScrollIfIdle()
        }
    },
    { immediate: true }
)

onBeforeUnmount(() => {
    unlockBodyScrollIfIdle()
})
</script>

<template>
    <div
        v-if="open"
        class="modal fade show d-block cod-backdrop"
        tabindex="-1"
        role="dialog"
        @click.self="emit('close')"
    >
        <div class="modal-dialog modal-lg modal-dialog-scrollable" role="document">
            <div class="modal-content cod-modal">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title mb-0">
                            Detail {{ formatModuleLabel(record?.module) }}
                        </h5>
                        <small v-if="record?.id || recordId" class="text-muted">
                            Record #{{ record?.id || recordId }}
                            <span v-if="isLoading && record" class="ms-2">
                                Memperbarui data...
                            </span>
                        </small>
                    </div>
                    <button type="button" class="btn-close" aria-label="Close" @click="emit('close')"></button>
                </div>

                <div class="modal-body bg-light">
                    <div v-if="isLoading && !record" class="text-center py-5">
                        <div class="spinner-border text-primary" role="status"></div>
                        <p class="text-muted mt-2 mb-0 small">Memuat detail...</p>
                    </div>

                    <div v-else-if="errorMessage && !record" class="alert alert-danger mb-0">
                        {{ errorMessage }}
                    </div>

                    <div v-else-if="record" class="d-flex flex-column gap-3">
                        <div v-if="record.error_message" class="alert alert-danger py-2 mb-0">
                            <div class="fw-semibold small mb-1">Error</div>
                            <div class="small">{{ record.error_message }}</div>
                        </div>

                        <div v-if="formatPdfErrors.length > 0" class="alert alert-warning py-2 mb-0">
                            <div class="fw-semibold small mb-1">Peringatan Modul / PDF</div>
                            <ul class="mb-0 ps-3 small">
                                <li v-for="(err, idx) in formatPdfErrors" :key="idx">{{ err }}</li>
                            </ul>
                        </div>

                        <div class="card mb-0">
                            <div class="card-body">
                                <div class="row g-3">
                                    <div class="col-md-4">
                                        <div class="text-muted small">Job App ID</div>
                                        <div class="fw-semibold">#{{ record.job_application_id }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Modul</div>
                                        <div class="fw-semibold">{{ formatModuleLabel(record.module) }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Status</div>
                                        <div class="fw-semibold text-capitalize">{{ record.status || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Company</div>
                                        <div class="fw-semibold">{{ record.company || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Role</div>
                                        <div class="fw-semibold">{{ record.role || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Match Score</div>
                                        <div class="fw-semibold">{{ record.match_score ?? '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Model</div>
                                        <div class="fw-semibold">
                                            {{ record.model || 'Default' }}
                                            <span v-if="record.model_scope" class="text-muted fw-normal small">({{ record.model_scope }})</span>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Format</div>
                                        <div class="fw-semibold text-uppercase">{{ record.reference_format || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Mode / PDF</div>
                                        <div class="fw-semibold">{{ formatModeLabel(record.is_async) }} / {{ formatBoolLabel(record.generate_pdf) }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Request ID</div>
                                        <div class="fw-semibold small text-break cod-mono">{{ record.request_id || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Username</div>
                                        <div class="fw-semibold">{{ record.username || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Generated At</div>
                                        <div class="fw-semibold small">{{ formatDateTime(record.generated_at) }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Created At</div>
                                        <div class="fw-semibold small">{{ formatDateTime(record.created_at) }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Updated At</div>
                                        <div class="fw-semibold small">{{ formatDateTime(record.updated_at) }}</div>
                                    </div>
                                    <div v-if="record.deleted_at" class="col-md-4">
                                        <div class="text-muted small">Deleted At</div>
                                        <div class="fw-semibold small text-danger">{{ formatDateTime(record.deleted_at) }}</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div v-if="hasPdfSection" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Dokumen PDF</div>
                            <div class="card-body d-flex flex-column gap-3">
                                <div v-if="record.cv_pdf_url || record.cv_pdf_file_name || record.cv_pdf_file_id" class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                                    <div>
                                        <div class="fw-semibold small">CV PDF</div>
                                        <div v-if="record.cv_pdf_file_name" class="text-muted small text-break">{{ record.cv_pdf_file_name }}</div>
                                        <div v-if="record.cv_pdf_file_id" class="text-muted small cod-mono">ID: {{ record.cv_pdf_file_id }}</div>
                                    </div>
                                    <a
                                        v-if="record.cv_pdf_url"
                                        :href="record.cv_pdf_url"
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        class="btn btn-sm btn-primary"
                                    >
                                        <i class="mdi mdi-file-pdf-box me-1"></i>Buka CV PDF
                                    </a>
                                </div>

                                <div v-if="record.cover_letter_pdf_url || record.cover_letter_pdf_file_name || record.cover_letter_pdf_file_id" class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                                    <div>
                                        <div class="fw-semibold small">Cover Letter PDF</div>
                                        <div v-if="record.cover_letter_pdf_file_name" class="text-muted small text-break">{{ record.cover_letter_pdf_file_name }}</div>
                                        <div v-if="record.cover_letter_pdf_file_id" class="text-muted small cod-mono">ID: {{ record.cover_letter_pdf_file_id }}</div>
                                    </div>
                                    <a
                                        v-if="record.cover_letter_pdf_url"
                                        :href="record.cover_letter_pdf_url"
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        class="btn btn-sm btn-secondary"
                                    >
                                        <i class="mdi mdi-file-pdf-box me-1"></i>Buka Cover Letter PDF
                                    </a>
                                </div>
                            </div>
                        </div>

                        <div v-if="record.fit_summary" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Fit Summary</div>
                            <div class="card-body">
                                <p class="mb-0 text-secondary small cod-wrap">{{ record.fit_summary }}</p>
                            </div>
                        </div>

                        <div v-if="formatGapsList.length > 0" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Gaps</div>
                            <div class="card-body">
                                <ul class="mb-0 ps-3 small text-secondary">
                                    <li v-for="(gap, idx) in formatGapsList" :key="idx">{{ gap }}</li>
                                </ul>
                            </div>
                        </div>

                        <div v-if="formatAnswers.length > 0" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Form Answers</div>
                            <div class="card-body d-flex flex-column gap-3">
                                <div v-for="(item, idx) in formatAnswers" :key="idx" class="cod-answer-item">
                                    <div class="d-flex align-items-start justify-content-between gap-2 mb-1">
                                        <div class="fw-semibold small">{{ item.question || '-' }}</div>
                                        <span v-if="item.needsConfirmation" class="badge bg-warning text-dark">Perlu Konfirmasi</span>
                                    </div>
                                    <div class="small text-secondary cod-wrap">{{ item.answer || '-' }}</div>
                                </div>
                            </div>
                        </div>

                        <div v-if="formatOutreachEntries.length > 0" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Outreach</div>
                            <div class="card-body d-flex flex-column gap-3">
                                <div v-for="entry in formatOutreachEntries" :key="entry.key" class="cod-answer-item">
                                    <div class="d-flex align-items-center justify-content-between gap-2 mb-1">
                                        <div class="fw-semibold small">{{ entry.label }}</div>
                                        <button
                                            type="button"
                                            class="btn btn-sm btn-light border py-0 px-2"
                                            @click="copyText('outreach-' + entry.key, entry.value)"
                                        >
                                            {{ copiedKey === 'outreach-' + entry.key ? 'Disalin' : 'Salin' }}
                                        </button>
                                    </div>
                                    <pre class="cod-pre cod-pre-compact">{{ entry.value }}</pre>
                                </div>
                            </div>
                        </div>

                        <div v-if="record.tailored_cv_markdown" class="card mb-0">
                            <div class="card-header bg-white d-flex align-items-center justify-content-between py-2">
                                <span class="fw-semibold">Tailored CV (Markdown)</span>
                                <button
                                    type="button"
                                    class="btn btn-sm btn-light border py-0 px-2"
                                    @click="copyText('cv-md', record.tailored_cv_markdown || '')"
                                >
                                    {{ copiedKey === 'cv-md' ? 'Disalin' : 'Salin' }}
                                </button>
                            </div>
                            <div class="card-body p-0">
                                <pre class="cod-pre">{{ record.tailored_cv_markdown }}</pre>
                            </div>
                        </div>

                        <div v-if="record.cover_letter" class="card mb-0">
                            <div class="card-header bg-white d-flex align-items-center justify-content-between py-2">
                                <span class="fw-semibold">Cover Letter</span>
                                <button
                                    type="button"
                                    class="btn btn-sm btn-light border py-0 px-2"
                                    @click="copyText('cover-letter', record.cover_letter || '')"
                                >
                                    {{ copiedKey === 'cover-letter' ? 'Disalin' : 'Salin' }}
                                </button>
                            </div>
                            <div class="card-body p-0">
                                <pre class="cod-pre">{{ record.cover_letter }}</pre>
                            </div>
                        </div>

                        <div v-if="formattedCvPayload" class="card mb-0">
                            <div class="card-body py-2">
                                <details>
                                    <summary class="fw-semibold small cod-summary">CV Payload (JSON)</summary>
                                    <pre class="cod-pre mt-2 border rounded">{{ formattedCvPayload }}</pre>
                                </details>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light border" @click="emit('close')">Tutup</button>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped>
.cod-backdrop {
    background: rgba(0, 0, 0, 0.55);
    z-index: 1065;
}

.cod-modal {
    border: 1px solid #E4E4E7;
    border-radius: 8px;
}

.cod-mono {
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
}

.cod-wrap {
    white-space: pre-wrap;
    word-break: break-word;
}

.cod-answer-item {
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    padding: 10px 12px;
    background: #FFFFFF;
}

.cod-summary {
    cursor: pointer;
}

.cod-pre {
    margin: 0;
    padding: 12px 16px;
    max-height: 260px;
    overflow: auto;
    white-space: pre-wrap;
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-size: 12px;
    background: #FFFFFF;
}

.cod-pre-compact {
    padding: 8px 10px;
    max-height: 180px;
    border: 1px solid #E4E4E7;
    border-radius: 4px;
}
</style>
