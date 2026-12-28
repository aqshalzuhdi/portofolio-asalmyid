<script setup lang="ts">
import { ref, computed, watch, onBeforeUnmount } from 'vue'

const props = defineProps<{
    open: boolean
    jobApplicationId: number | null
}>()

const emit = defineEmits<{
    (e: 'close'): void
}>()

const apiFetch = useApiFetch()
const { fullDateTimeFormat } = useDateFormat()
const { currencyFormat } = useCurrencyFormat()
const { jobApplicationStatusOptions } = useJobApplicationStatus()

const isLoading = ref(false)
const errorMessage = ref('')
const detail = ref<Record<string, any> | null>(null)
const activeTab = ref<'overview' | 'documents' | 'pipeline' | 'company' | 'sections'>('overview')
const copiedKey = ref('')

const company = computed<Record<string, any>>(() => detail.value?.company || {})

const documentItems = computed(() => {
    const d = detail.value || {}
    return [
        {
            key: 'cv_origin',
            label: 'CV Origin',
            source: 'Generate Origin',
            filename: d.cv_origin_filename ? String(d.cv_origin_filename).trim() : '',
            url: d.cv_url ? String(d.cv_url).trim() : ''
        },
        {
            key: 'cv_ai',
            label: 'Tailored CV',
            source: 'Career-Ops AI',
            filename: d.cv_ai_filename ? String(d.cv_ai_filename).trim() : '',
            url: d.cv_ai_url ? String(d.cv_ai_url).trim() : ''
        },
        {
            key: 'cover_letter_ai',
            label: 'Cover Letter',
            source: 'Career-Ops AI',
            filename: d.cover_letter_ai_filename ? String(d.cover_letter_ai_filename).trim() : '',
            url: d.cover_letter_ai_url ? String(d.cover_letter_ai_url).trim() : ''
        }
    ]
})

const availableDocumentsCount = computed(() => {
    return documentItems.value.filter((item) => Boolean(item.url || item.filename)).length
})

const jobIdentityLabel = computed<string>(() => {
    const val = detail.value?.job_identity
    if (val === undefined || val === null || String(val).trim() === '') return ''
    return String(val).trim()
})

const sourcePortalKeyLabel = computed<string>(() => {
    const val = detail.value?.source_portal_key
    if (val === undefined || val === null || String(val).trim() === '') return ''
    return String(val).trim()
})

const gateScoreLabel = computed<string>(() => {
    const val = detail.value?.gate_score
    if (val === undefined || val === null || String(val).trim() === '') return ''
    return String(val).trim()
})

const safeSourceApplyUrl = computed<string>(() => {
    const raw = String(detail.value?.source_apply_url || '').trim()
    if (!raw) return ''
    try {
        const parsed = new URL(raw)
        if (parsed.protocol === 'http:' || parsed.protocol === 'https:') return parsed.toString()
        return ''
    } catch {
        return ''
    }
})

const activities = computed<any[]>(() => {
    const raw = detail.value?.job_application_activities || detail.value?.activities || []
    if (!Array.isArray(raw)) return []
    return [...raw].sort((a, b) => {
        const da = new Date(a?.activity_date || a?.created_at || 0).getTime()
        const db = new Date(b?.activity_date || b?.created_at || 0).getTime()
        return db - da
    })
})

const latestActivity = computed<Record<string, any> | null>(() => {
    return activities.value.length > 0 ? activities.value[0] : null
})

const sections = computed<any[]>(() => {
    const raw = detail.value?.job_application_sections || detail.value?.sections || []
    if (!Array.isArray(raw)) return []
    return [...raw].sort((a, b) => Number(a?.display_order || 0) - Number(b?.display_order || 0))
})

const getSectionItems = (section: any): any[] => {
    const raw = section?.job_application_section_items || section?.items || []
    if (!Array.isArray(raw)) return []
    return [...raw].sort((a, b) => Number(a?.display_order || 0) - Number(b?.display_order || 0))
}

const formatSalary = (value: any): string => {
    const num = Number(value)
    if (!value || isNaN(num) || num === 0) return ''
    return currencyFormat(num)
}

const formatDate = (value: any): string => {
    if (!value) return '-'
    return fullDateTimeFormat(value)
}

const statusBadgeMeta = (status: any): { text: string; style: Record<string, string>; isEmpty: boolean; isUnknown: boolean } => {
    if (status === undefined || status === null || status === '') {
        return { text: '-', style: {}, isEmpty: true, isUnknown: false }
    }
    const found = jobApplicationStatusOptions.find((item: any) => Number(item.id) === Number(status))
    if (!found) {
        return { text: 'Status Not Available', style: {}, isEmpty: false, isUnknown: true }
    }
    return {
        text: found.text,
        style: { backgroundColor: `${found.primary}33`, color: found.textColor },
        isEmpty: false,
        isUnknown: false,
    }
}

const copyText = async (value: string, key: string) => {
    if (!value || typeof navigator === 'undefined' || !navigator.clipboard) return
    try {
        await navigator.clipboard.writeText(value)
        copiedKey.value = key
        setTimeout(() => {
            if (copiedKey.value === key) copiedKey.value = ''
        }, 1500)
    } catch {
        copiedKey.value = ''
    }
}

const fetchDetail = async () => {
    if (!props.jobApplicationId) return
    isLoading.value = true
    errorMessage.value = ''
    detail.value = null
    try {
        const res = await apiFetch(`/job-application/${props.jobApplicationId}`, {
            method: 'GET'
        })
        detail.value = res?.data && typeof res.data === 'object' ? res.data : res
    } catch (error: any) {
        errorMessage.value =
            error?.data?.message || error?.message || 'Gagal memuat detail lamaran kerja.'
    } finally {
        isLoading.value = false
    }
}


const lockBodyScroll = () => {
    if (typeof document === 'undefined') return
    document.documentElement.classList.add('modal-open')
    document.body.classList.add('modal-open')
}

const unlockBodyScroll = () => {
    if (typeof document === 'undefined') return
    if (document.querySelectorAll('.modal.show.d-block').length === 0) {
        document.documentElement.classList.remove('modal-open')
        document.body.classList.remove('modal-open')
    }
}

watch(
    () => [props.open, props.jobApplicationId],
    ([isOpen]) => {
        if (isOpen) {
            lockBodyScroll()
            if (props.jobApplicationId) {
                activeTab.value = 'overview'
                copiedKey.value = ''
                fetchDetail()
            }
        } else {
            unlockBodyScroll()
        }
    },
    { immediate: true }
)

onBeforeUnmount(() => {
    unlockBodyScroll()
})
</script>

<template>
    <div
        v-if="open"
        class="modal fade show d-block jad-backdrop"
        tabindex="-1"
        role="dialog"
        @click.self="emit('close')"
    >
        <div class="modal-dialog modal-xl modal-dialog-scrollable" role="document">
            <div class="modal-content jad-modal">
                <div class="modal-header jad-header">
                    <div class="d-flex align-items-center gap-3">
                        <img
                            v-if="company.logo"
                            :src="company.logo"
                            alt="Company Logo"
                            class="jad-logo"
                        />
                        <div v-else class="jad-logo jad-logo-fallback">
                            <i class="uil-building"></i>
                        </div>
                        <div>
                            <div class="d-flex align-items-center flex-wrap gap-2">
                                <h5 class="modal-title mb-0 jad-title">
                                    {{ detail?.position || 'Job Application Detail' }}
                                </h5>
                                <button
                                    v-if="jobIdentityLabel"
                                    type="button"
                                    class="jad-id-pill"
                                    title="Salin Job Identity"
                                    @click="copyText(jobIdentityLabel, 'identity')"
                                >
                                    <span>{{ jobIdentityLabel }}</span>
                                    <i :class="copiedKey === 'identity' ? 'mdi mdi-check' : 'mdi mdi-content-copy'"></i>
                                </button>
                            </div>
                            <div class="jad-subtitle">
                                <span>{{ company.name || '-' }}</span>
                                <span v-if="company.industry" class="jad-dot">/</span>
                                <span v-if="company.industry">{{ company.industry }}</span>
                            </div>
                        </div>
                    </div>

                    <div class="d-flex align-items-center gap-2">
                        <button
                            type="button"
                            class="btn btn-sm btn-light border"
                            :disabled="isLoading"
                            @click="fetchDetail"
                        >
                            <i class="mdi mdi-refresh me-1"></i>Refresh
                        </button>
                        <button type="button" class="btn-close" aria-label="Close" @click="emit('close')"></button>
                    </div>
                </div>

                <div v-if="!isLoading && detail" class="jad-nav-bar">
                    <button
                        type="button"
                        class="jad-nav-btn"
                        :class="{ 'jad-nav-active': activeTab === 'overview' }"
                        @click="activeTab = 'overview'"
                    >
                        <i class="uil-apps me-1"></i>Overview
                    </button>
                    <button
                        type="button"
                        class="jad-nav-btn"
                        :class="{ 'jad-nav-active': activeTab === 'documents' }"
                        @click="activeTab = 'documents'"
                    >
                        <i class="uil-file-download-alt me-1"></i>CV &amp; File
                        <span class="jad-count">{{ availableDocumentsCount }}</span>
                    </button>
                    <button
                        type="button"
                        class="jad-nav-btn"
                        :class="{ 'jad-nav-active': activeTab === 'pipeline' }"
                        @click="activeTab = 'pipeline'"
                    >
                        <i class="uil-history me-1"></i>Pipeline
                        <span class="jad-count">{{ activities.length }}</span>
                    </button>
                    <button
                        type="button"
                        class="jad-nav-btn"
                        :class="{ 'jad-nav-active': activeTab === 'company' }"
                        @click="activeTab = 'company'"
                    >
                        <i class="uil-building me-1"></i>Company
                    </button>
                    <button
                        type="button"
                        class="jad-nav-btn"
                        :class="{ 'jad-nav-active': activeTab === 'sections' }"
                        @click="activeTab = 'sections'"
                    >
                        <i class="uil-file-alt me-1"></i>Job Description
                        <span class="jad-count">{{ sections.length }}</span>
                    </button>
                </div>

                <div class="modal-body jad-body">
                    <div v-if="isLoading" class="text-center py-5">
                        <div class="spinner-border text-primary" role="status"></div>
                        <p class="text-muted mt-2 mb-0 small">Memuat detail lamaran kerja...</p>
                    </div>

                    <div v-else-if="errorMessage" class="alert alert-danger mb-0">
                        {{ errorMessage }}
                    </div>

                    <div v-else-if="detail" class="d-flex flex-column gap-3">
                        <div v-if="activeTab === 'overview'" class="d-flex flex-column gap-3">
                            <div class="jad-kpi-grid">
                                <div class="jad-kpi-card">
                                    <div class="jad-kpi-label">Latest Status</div>
                                    <div class="jad-kpi-value">
                                        <span v-if="statusBadgeMeta(latestActivity?.status ?? detail.status).isEmpty">-</span>
                                        <span v-else-if="statusBadgeMeta(latestActivity?.status ?? detail.status).isUnknown" class="badge bg-danger rounded-pill">{{ statusBadgeMeta(latestActivity?.status ?? detail.status).text }}</span>
                                        <span v-else class="badge rounded-pill" :style="statusBadgeMeta(latestActivity?.status ?? detail.status).style">{{ statusBadgeMeta(latestActivity?.status ?? detail.status).text }}</span>
                                    </div>
                                </div>
                                <div class="jad-kpi-card">
                                    <div class="jad-kpi-label">Total Aktivitas</div>
                                    <div class="jad-kpi-value jad-mono">{{ activities.length }}</div>
                                </div>
                                <div class="jad-kpi-card">
                                    <div class="jad-kpi-label">Salary</div>
                                    <div class="jad-kpi-value jad-mono">{{ formatSalary(detail.salary) || '-' }}</div>
                                </div>
                                <div class="jad-kpi-card">
                                    <div class="jad-kpi-label">Applied At</div>
                                    <div class="jad-kpi-value jad-kpi-sm">{{ formatDate(detail.applied_at) }}</div>
                                </div>
                            </div>

                            <div class="d-flex flex-wrap gap-2">
                                <span v-if="detail.location" class="jad-meta-chip">
                                    <i class="uil-location-point"></i>{{ detail.location }}
                                </span>
                                <span v-if="detail.job_type" class="jad-meta-chip">
                                    <i class="uil-briefcase-alt"></i>{{ detail.job_type }}
                                </span>
                                <span v-if="detail.source" class="jad-meta-chip">
                                    <i class="uil-compass"></i>{{ detail.source }}
                                </span>
                                <span v-if="detail.apply_in" class="jad-meta-chip">
                                    <i class="uil-external-link-alt"></i>{{ detail.apply_in }}
                                </span>
                            </div>

                            <div class="jad-card">
                                <div class="jad-card-head">
                                    <h6 class="jad-card-title">Ringkasan Aktivitas Terbaru</h6>
                                    <button type="button" class="btn btn-sm btn-link p-0 text-decoration-none" @click="activeTab = 'pipeline'">
                                        Lihat semua
                                    </button>
                                </div>
                                <div v-if="latestActivity" class="jad-card-body">
                                    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-2">
                                        <div class="d-flex align-items-center gap-2">
                                            <span v-if="statusBadgeMeta(latestActivity.status).isEmpty">-</span>
                                            <span v-else-if="statusBadgeMeta(latestActivity.status).isUnknown" class="badge bg-danger rounded-pill">{{ statusBadgeMeta(latestActivity.status).text }}</span>
                                            <span v-else class="badge rounded-pill" :style="statusBadgeMeta(latestActivity.status).style">{{ statusBadgeMeta(latestActivity.status).text }}</span>
                                            <span class="fw-semibold">{{ latestActivity.activity_type || 'ACTIVITY' }}</span>
                                        </div>
                                        <small class="text-muted jad-mono">{{ formatDate(latestActivity.activity_date || latestActivity.created_at) }}</small>
                                    </div>
                                    <p class="mb-0 text-secondary small">
                                        {{ latestActivity.notes || 'Tidak ada catatan pada aktivitas terbaru.' }}
                                    </p>
                                </div>
                                <div v-else class="jad-empty">Belum ada aktivitas pada lamaran ini.</div>
                            </div>

                            <div class="jad-card">
                                <div class="jad-card-head">
                                    <h6 class="jad-card-title">Application Detail</h6>
                                </div>
                                <div class="jad-card-body">
                                    <div class="row g-3">
                                        <div class="col-md-4">
                                            <div class="jad-field-label">Job Identity</div>
                                            <div class="jad-field-val jad-mono">{{ jobIdentityLabel || '-' }}</div>
                                        </div>
                                        <div class="col-md-4">
                                            <div class="jad-field-label">Source</div>
                                            <div class="jad-field-val">{{ detail.source || '-' }}</div>
                                        </div>
                                        <div class="col-md-4">
                                            <div class="jad-field-label">Apply In</div>
                                            <div class="jad-field-val">{{ detail.apply_in || '-' }}</div>
                                        </div>
                                        <div v-if="sourcePortalKeyLabel" class="col-md-4">
                                            <div class="jad-field-label">Portal</div>
                                            <div class="jad-field-val">{{ sourcePortalKeyLabel }}</div>
                                        </div>
                                        <div v-if="gateScoreLabel" class="col-md-4">
                                            <div class="jad-field-label">Gate Score</div>
                                            <div class="jad-field-val jad-mono">{{ gateScoreLabel }}</div>
                                        </div>
                                        <div v-if="safeSourceApplyUrl" class="col-md-4 d-flex align-items-end">
                                            <a
                                                :href="safeSourceApplyUrl"
                                                target="_blank"
                                                rel="noopener noreferrer"
                                                class="btn btn-sm w-100"
                                                style="border-radius:6px;background:#F0FDFA;color:#0F766E;border:1px solid #99F6E4;font-weight:600;"
                                            >
                                                Open Apply Link
                                            </a>
                                        </div>
                                        <div class="col-12">
                                            <div class="jad-field-label">Notes</div>
                                            <div class="jad-note-box">{{ detail.notes || 'Tidak ada catatan tambahan.' }}</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="jad-card">
                                <div class="jad-card-head">
                                    <h6 class="jad-card-title">CV &amp; File</h6>
                                    <button type="button" class="btn btn-sm btn-link p-0 text-decoration-none" @click="activeTab = 'documents'">
                                        Kelola tampilan
                                    </button>
                                </div>
                                <div class="jad-card-body">
                                    <div class="jad-doc-mini-grid">
                                        <div
                                            v-for="doc in documentItems"
                                            :key="doc.key"
                                            class="jad-doc-mini"
                                        >
                                            <div class="d-flex align-items-center justify-content-between gap-2">
                                                <span class="jad-doc-name">{{ doc.label }}</span>
                                                <span
                                                    class="jad-doc-badge"
                                                    :class="doc.url || doc.filename ? 'jad-doc-ready' : 'jad-doc-empty'"
                                                >
                                                    {{ doc.url || doc.filename ? 'Tersedia' : 'Kosong' }}
                                                </span>
                                            </div>
                                            <div class="jad-doc-meta">{{ doc.source }}</div>
                                            <a
                                                v-if="doc.url"
                                                :href="doc.url"
                                                target="_blank"
                                                rel="noopener noreferrer"
                                                class="jad-doc-link"
                                            >
                                                <i class="mdi mdi-file-pdf-box"></i>Buka File
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div v-else-if="activeTab === 'documents'" class="d-flex flex-column gap-3">
                            <div
                                v-for="doc in documentItems"
                                :key="doc.key"
                                class="jad-card"
                            >
                                <div class="jad-card-head">
                                    <div class="d-flex align-items-center gap-2">
                                        <h6 class="jad-card-title">{{ doc.label }}</h6>
                                        <span class="badge bg-light text-dark border">{{ doc.source }}</span>
                                    </div>
                                    <span
                                        class="jad-doc-badge"
                                        :class="doc.url || doc.filename ? 'jad-doc-ready' : 'jad-doc-empty'"
                                    >
                                        {{ doc.url || doc.filename ? 'Tersedia' : 'Belum tersedia' }}
                                    </span>
                                </div>
                                <div class="jad-card-body">
                                    <div v-if="doc.url || doc.filename" class="d-flex flex-wrap align-items-center justify-content-between gap-3">
                                        <div>
                                            <div class="jad-field-label">Nama File</div>
                                            <div class="jad-field-val jad-mono">{{ doc.filename || 'File tersimpan' }}</div>
                                        </div>
                                        <div class="d-flex gap-2">
                                            <button
                                                v-if="doc.url"
                                                type="button"
                                                class="btn btn-sm btn-light border"
                                                @click="copyText(doc.url, doc.key)"
                                            >
                                                <i :class="copiedKey === doc.key ? 'mdi mdi-check me-1' : 'mdi mdi-content-copy me-1'"></i>
                                                {{ copiedKey === doc.key ? 'Tersalin' : 'Salin Link' }}
                                            </button>
                                            <a
                                                v-if="doc.url"
                                                :href="doc.url"
                                                target="_blank"
                                                rel="noopener noreferrer"
                                                class="btn btn-sm btn-primary"
                                            >
                                                <i class="mdi mdi-file-pdf-box me-1"></i>Buka File
                                            </a>
                                        </div>
                                    </div>
                                    <div v-else class="jad-empty py-2">
                                        File belum digenerate.
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div v-else-if="activeTab === 'pipeline'" class="jad-card">
                            <div class="jad-card-head">
                                <h6 class="jad-card-title">Recruitment Pipeline</h6>
                                <span class="badge bg-light text-dark border jad-mono">{{ activities.length }}</span>
                            </div>
                            <div class="jad-card-body">
                                <div v-if="activities.length === 0" class="jad-empty">
                                    Belum ada riwayat aktivitas pada lamaran ini.
                                </div>
                                <div v-else class="jad-timeline">
                                    <div
                                        v-for="(act, idx) in activities"
                                        :key="act.id || idx"
                                        class="jad-tl-item"
                                    >
                                        <div class="jad-tl-rail">
                                            <span class="jad-tl-dot" :class="{ 'jad-tl-dot-latest': idx === 0 }"></span>
                                            <span v-if="idx < activities.length - 1" class="jad-tl-line"></span>
                                        </div>
                                        <div class="jad-tl-card" :class="{ 'jad-tl-card-latest': idx === 0 }">
                                            <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-1">
                                                <div class="d-flex align-items-center gap-2">
                                                    <span v-if="statusBadgeMeta(act.status).isEmpty">-</span>
                                                    <span v-else-if="statusBadgeMeta(act.status).isUnknown" class="badge bg-danger rounded-pill">{{ statusBadgeMeta(act.status).text }}</span>
                                                    <span v-else class="badge rounded-pill" :style="statusBadgeMeta(act.status).style">{{ statusBadgeMeta(act.status).text }}</span>
                                                    <span class="fw-semibold small">{{ act.activity_type || 'ACTIVITY' }}</span>
                                                    <span v-if="idx === 0" class="jad-latest-tag">Terbaru</span>
                                                </div>
                                                <small class="text-muted jad-mono">{{ formatDate(act.activity_date || act.created_at) }}</small>
                                            </div>
                                            <p v-if="act.notes" class="mb-0 text-secondary small">{{ act.notes }}</p>
                                            <div v-else class="text-muted small fst-italic">Tidak ada catatan</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div v-else-if="activeTab === 'company'" class="jad-card">
                            <div class="jad-card-head">
                                <h6 class="jad-card-title">Company Profile</h6>
                                <a
                                    v-if="company.website"
                                    :href="company.website"
                                    target="_blank"
                                    rel="noopener noreferrer"
                                    class="btn btn-sm btn-outline-primary"
                                >
                                    <i class="uil-external-link-alt me-1"></i>Kunjungi Website
                                </a>
                            </div>
                            <div class="jad-card-body">
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <div class="jad-field-label">Company Name</div>
                                        <div class="jad-field-val">{{ company.name || '-' }}</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="jad-field-label">Industry</div>
                                        <div class="jad-field-val">{{ company.industry || '-' }}</div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="jad-field-label">Email</div>
                                        <div class="d-flex align-items-center gap-2">
                                            <span class="jad-field-val">{{ company.email || '-' }}</span>
                                            <button
                                                v-if="company.email"
                                                type="button"
                                                class="jad-copy-btn"
                                                title="Salin email"
                                                @click="copyText(company.email, 'email')"
                                            >
                                                <i :class="copiedKey === 'email' ? 'mdi mdi-check' : 'mdi mdi-content-copy'"></i>
                                            </button>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="jad-field-label">Phone</div>
                                        <div class="d-flex align-items-center gap-2">
                                            <span class="jad-field-val jad-mono">{{ company.phone || '-' }}</span>
                                            <button
                                                v-if="company.phone"
                                                type="button"
                                                class="jad-copy-btn"
                                                title="Salin nomor telepon"
                                                @click="copyText(String(company.phone), 'phone')"
                                            >
                                                <i :class="copiedKey === 'phone' ? 'mdi mdi-check' : 'mdi mdi-content-copy'"></i>
                                            </button>
                                        </div>
                                    </div>
                                    <div class="col-12">
                                        <div class="jad-field-label">Address</div>
                                        <div class="jad-note-box">{{ company.address || '-' }}</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div v-else class="d-flex flex-column gap-3">
                            <div v-if="sections.length === 0" class="jad-card">
                                <div class="jad-empty">Belum ada section deskripsi pekerjaan.</div>
                            </div>
                            <div
                                v-for="section in sections"
                                :key="section.id"
                                class="jad-card"
                            >
                                <div class="jad-card-head">
                                    <h6 class="jad-card-title">{{ section.title || 'Section' }}</h6>
                                    <span v-if="section.section_type" class="badge bg-light text-dark border">
                                        {{ section.section_type }}
                                    </span>
                                </div>
                                <div class="jad-card-body">
                                    <ul v-if="getSectionItems(section).length > 0" class="jad-section-list">
                                        <li v-for="item in getSectionItems(section)" :key="item.id">
                                            {{ item.content }}
                                        </li>
                                    </ul>
                                    <div v-else class="text-muted small fst-italic">Belum ada item pada section ini.</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer jad-footer">
                    <span v-if="jobIdentityLabel" class="text-muted small jad-mono me-auto">
                        {{ jobIdentityLabel }}
                    </span>
                    <button type="button" class="btn btn-light border" @click="emit('close')">Tutup</button>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped>
.jad-backdrop {
    background: rgba(24, 24, 27, 0.5);
    z-index: 1055;
}

.jad-modal {
    border: 1px solid #E4E4E7;
    border-radius: 8px;
    overflow: hidden;
    background: #FFFFFF;
}

.jad-header {
    background: #FFFFFF;
    border-bottom: 1px solid #E4E4E7;
    padding: 16px 20px;
}

.jad-logo {
    width: 48px;
    height: 48px;
    border-radius: 8px;
    border: 1px solid #E4E4E7;
    object-fit: cover;
    flex-shrink: 0;
}

.jad-logo-fallback {
    display: flex;
    align-items: center;
    justify-content: center;
    background: #F4F4F5;
    color: #71717A;
    font-size: 20px;
}

.jad-title {
    font-weight: 700;
    color: #18181B;
    font-size: 16px;
}

.jad-subtitle {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 13px;
    color: #71717A;
    margin-top: 2px;
}

.jad-dot {
    color: #D4D4D8;
}

.jad-id-pill {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 2px 10px;
    border-radius: 999px;
    border: 1px solid #E4E4E7;
    background: #F4F4F5;
    color: #18181B;
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-size: 12px;
    font-weight: 600;
    cursor: pointer;
}

.jad-id-pill:hover {
    background: #E4E4E7;
}

.jad-nav-bar {
    display: flex;
    gap: 4px;
    padding: 0 20px;
    background: #FAFAFA;
    border-bottom: 1px solid #E4E4E7;
    overflow-x: auto;
}

.jad-nav-btn {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 10px 14px;
    border: none;
    border-bottom: 2px solid transparent;
    background: transparent;
    color: #71717A;
    font-size: 13px;
    font-weight: 500;
    white-space: nowrap;
    cursor: pointer;
}

.jad-nav-btn:hover {
    color: #18181B;
}

.jad-nav-active {
    color: #0F766E;
    border-bottom-color: #0F766E;
    font-weight: 600;
}

.jad-count {
    padding: 1px 6px;
    border-radius: 4px;
    font-size: 11px;
    background: #E4E4E7;
    color: #3F3F46;
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
}

.jad-body {
    padding: 20px;
    background: #FAFAFA;
}

.jad-kpi-grid {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 12px;
}

.jad-kpi-card {
    padding: 14px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FFFFFF;
}

.jad-kpi-label {
    font-size: 11px;
    font-weight: 600;
    letter-spacing: 0.04em;
    text-transform: uppercase;
    color: #71717A;
    margin-bottom: 6px;
}

.jad-kpi-value {
    font-size: 16px;
    font-weight: 700;
    color: #18181B;
}

.jad-kpi-sm {
    font-size: 13px;
    font-weight: 600;
}

.jad-meta-chip {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 5px 10px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FFFFFF;
    color: #3F3F46;
    font-size: 12px;
    font-weight: 500;
}

.jad-card {
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FFFFFF;
    overflow: hidden;
}

.jad-card-head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding: 12px 16px;
    border-bottom: 1px solid #E4E4E7;
    background: #FFFFFF;
}

.jad-card-title {
    margin: 0;
    font-size: 13px;
    font-weight: 700;
    color: #18181B;
}

.jad-card-body {
    padding: 16px;
}

.jad-empty {
    padding: 28px 16px;
    text-align: center;
    color: #71717A;
    font-size: 13px;
}

.jad-field-label {
    font-size: 11px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    color: #71717A;
    margin-bottom: 4px;
}

.jad-field-val {
    font-size: 13px;
    font-weight: 600;
    color: #18181B;
}

.jad-note-box {
    padding: 10px 12px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
    font-size: 13px;
    color: #3F3F46;
    white-space: pre-wrap;
}

.jad-copy-btn {
    border: 1px solid #E4E4E7;
    background: #FAFAFA;
    color: #52525B;
    border-radius: 4px;
    padding: 2px 6px;
    font-size: 12px;
    cursor: pointer;
}

.jad-copy-btn:hover {
    background: #E4E4E7;
    color: #18181B;
}

.jad-timeline {
    display: flex;
    flex-direction: column;
}

.jad-tl-item {
    display: flex;
    gap: 14px;
}

.jad-tl-rail {
    display: flex;
    flex-direction: column;
    align-items: center;
    width: 14px;
    flex-shrink: 0;
    padding-top: 14px;
}

.jad-tl-dot {
    width: 10px;
    height: 10px;
    border-radius: 50%;
    background: #D4D4D8;
    border: 2px solid #FFFFFF;
    outline: 1px solid #A1A1AA;
}

.jad-tl-dot-latest {
    background: #0F766E;
    outline-color: #0F766E;
}

.jad-tl-line {
    width: 1px;
    flex: 1;
    background: #E4E4E7;
    margin: 4px 0;
}

.jad-tl-card {
    flex: 1;
    padding: 12px 14px;
    margin-bottom: 12px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FFFFFF;
}

.jad-tl-card-latest {
    background: #F0FDFA;
    border-color: #99F6E4;
}

.jad-latest-tag {
    padding: 1px 6px;
    border-radius: 4px;
    font-size: 10px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    background: #0F766E;
    color: #FFFFFF;
}

.jad-section-list {
    margin: 0;
    padding-left: 18px;
    display: flex;
    flex-direction: column;
    gap: 6px;
    font-size: 13px;
    color: #3F3F46;
}

.jad-footer {
    background: #FFFFFF;
    border-top: 1px solid #E4E4E7;
    padding: 12px 20px;
}

.jad-doc-mini-grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 10px;
}

.jad-doc-mini {
    display: flex;
    flex-direction: column;
    gap: 6px;
    padding: 12px;
    border: 1px solid #E4E4E7;
    border-radius: 6px;
    background: #FAFAFA;
}

.jad-doc-name {
    font-size: 13px;
    font-weight: 600;
    color: #18181B;
}

.jad-doc-meta {
    font-size: 11px;
    color: #71717A;
}

.jad-doc-badge {
    padding: 2px 7px;
    border-radius: 4px;
    font-size: 11px;
    font-weight: 600;
    border: 1px solid #E4E4E7;
}

.jad-doc-ready {
    background: #F0FDFA;
    border-color: #99F6E4;
    color: #0F766E;
}

.jad-doc-empty {
    background: #F4F4F5;
    color: #71717A;
}

.jad-doc-link {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    font-size: 12px;
    font-weight: 600;
    color: #0F766E;
    text-decoration: none;
    margin-top: 2px;
}

.jad-doc-link:hover {
    color: #115E59;
    text-decoration: underline;
}

.jad-mono {
    font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
    font-variant-numeric: tabular-nums;
}

@media (max-width: 768px) {
    .jad-kpi-grid {
        grid-template-columns: repeat(2, minmax(0, 1fr));
    }

    .jad-doc-mini-grid {
        grid-template-columns: 1fr;
    }
}
</style>
