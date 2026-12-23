<script setup lang="ts">
import { ref, computed, watch, onBeforeUnmount, nextTick } from 'vue'
import { type CareerOpsRecord, useCareerOps } from '~/composables/useCareerOps'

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

const formatModuleLabel = (mod?: string): string => {
    const val = String(mod || '').toLowerCase()
    if (val === 'application_kit') return 'Application Kit'
    if (val === 'cover_letter') return 'Cover Letter'
    return 'Tailored CV'
}

const formatGapsList = computed<string[]>(() => {
    const gaps = record.value?.gaps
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
})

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
                            {{ record.error_message }}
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
                                        <div class="text-muted small">Match Score</div>
                                        <div class="fw-semibold">{{ record.match_score ?? '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Status</div>
                                        <div class="fw-semibold text-capitalize">{{ record.status || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Model</div>
                                        <div class="fw-semibold">{{ record.model || 'Default' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Format</div>
                                        <div class="fw-semibold text-uppercase">{{ record.reference_format || '-' }}</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div v-if="record.cv_pdf_url || record.cover_letter_pdf_url" class="d-flex flex-wrap gap-2">
                            <a
                                v-if="record.cv_pdf_url"
                                :href="record.cv_pdf_url"
                                target="_blank"
                                rel="noopener noreferrer"
                                class="btn btn-sm btn-primary"
                            >
                                <i class="mdi mdi-file-pdf-box me-1"></i>Buka CV PDF
                            </a>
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

                        <div v-if="record.fit_summary" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Fit Summary</div>
                            <div class="card-body">
                                <p class="mb-0 text-secondary small">{{ record.fit_summary }}</p>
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

                        <div v-if="record.tailored_cv_markdown" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Tailored CV (Markdown)</div>
                            <div class="card-body p-0">
                                <pre class="cod-pre">{{ record.tailored_cv_markdown }}</pre>
                            </div>
                        </div>

                        <div v-if="record.cover_letter" class="card mb-0">
                            <div class="card-header bg-white fw-semibold py-2">Cover Letter</div>
                            <div class="card-body p-0">
                                <pre class="cod-pre">{{ record.cover_letter }}</pre>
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
</style>
