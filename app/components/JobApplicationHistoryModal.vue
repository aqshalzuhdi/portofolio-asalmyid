<script setup lang="ts">
import { ref, computed, watch } from 'vue'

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
const { jobApplicationStatusToHtml } = useJobApplicationStatus()

const isLoading = ref(false)
const errorMessage = ref('')
const detail = ref<Record<string, any> | null>(null)

const company = computed<Record<string, any>>(() => detail.value?.company || {})

const activities = computed<any[]>(() => {
    const raw = detail.value?.job_application_activities || detail.value?.activities || []
    if (!Array.isArray(raw)) return []
    return [...raw].sort((a, b) => {
        const da = new Date(a?.activity_date || a?.created_at || 0).getTime()
        const db = new Date(b?.activity_date || b?.created_at || 0).getTime()
        return db - da
    })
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

const statusBadgeHtml = (status: any): string => {
    if (status === undefined || status === null || status === '') return '-'
    return jobApplicationStatusToHtml(Number(status))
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

watch(
    () => [props.open, props.jobApplicationId],
    ([isOpen]) => {
        if (isOpen && props.jobApplicationId) {
            fetchDetail()
        }
    }
)
</script>

<template>
    <div
        v-if="open"
        class="modal fade show d-block"
        tabindex="-1"
        role="dialog"
        style="background: rgba(0, 0, 0, 0.5); z-index: 1080;"
    >
        <div class="modal-dialog modal-xl modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title mb-0">Job Application Detail</h5>
                        <small v-if="jobApplicationId" class="text-muted">ID #{{ jobApplicationId }}</small>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <button
                            type="button"
                            class="btn btn-sm btn-light"
                            :disabled="isLoading"
                            @click="fetchDetail"
                        >
                            <i class="mdi mdi-refresh me-1"></i>Refresh
                        </button>
                        <button type="button" class="btn-close" aria-label="Close" @click="emit('close')"></button>
                    </div>
                </div>

                <div class="modal-body bg-light">
                    <div v-if="isLoading" class="text-center py-5">
                        <div class="spinner-border text-primary" role="status"></div>
                        <p class="text-muted mt-2 mb-0">Memuat detail lamaran kerja...</p>
                    </div>

                    <div v-else-if="errorMessage" class="alert alert-danger mb-0">
                        {{ errorMessage }}
                    </div>

                    <div v-else-if="detail" class="d-flex flex-column gap-3">
                        <div class="card mb-0">
                            <div class="card-body">
                                <div class="d-flex align-items-center justify-content-between flex-wrap gap-3">
                                    <div class="d-flex align-items-center gap-3">
                                        <img
                                            v-if="company.logo"
                                            :src="company.logo"
                                            alt="Company Logo"
                                            class="rounded-circle border"
                                            width="48"
                                            height="48"
                                            style="object-fit: cover;"
                                        />
                                        <div
                                            v-else
                                            class="rounded-circle border bg-light d-flex align-items-center justify-content-center"
                                            style="width: 48px; height: 48px;"
                                        >
                                            <i class="uil-building font-20 text-muted"></i>
                                        </div>
                                        <div>
                                            <div class="text-muted small">{{ company.name || '-' }}</div>
                                            <h5 class="mb-0 fw-bold">{{ detail.position || '-' }}</h5>
                                            <div class="text-muted small">{{ company.industry || '-' }}</div>
                                        </div>
                                    </div>
                                    <span v-if="detail.job_identity" class="badge bg-dark rounded-pill px-3 py-2">
                                        #{{ detail.job_identity }}
                                    </span>
                                </div>

                                <div class="d-flex flex-wrap gap-2 mt-3">
                                    <span v-if="detail.location" class="badge bg-light text-dark border px-2 py-1">
                                        <i class="uil-location-point me-1"></i>{{ detail.location }}
                                    </span>
                                    <span v-if="detail.job_type" class="badge bg-light text-dark border px-2 py-1">
                                        <i class="uil-briefcase-alt me-1"></i>{{ detail.job_type }}
                                    </span>
                                    <span v-if="formatSalary(detail.salary)" class="badge bg-light text-dark border px-2 py-1">
                                        <i class="uil-money-bill me-1"></i>{{ formatSalary(detail.salary) }}
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="card mb-0">
                            <div class="card-header bg-white d-flex align-items-center gap-2">
                                <span class="bg-primary rounded" style="width: 4px; height: 16px;"></span>
                                <h6 class="mb-0 fw-bold">Recruitment Pipeline</h6>
                                <span class="badge bg-secondary ms-auto">{{ activities.length }}</span>
                            </div>
                            <div class="card-body">
                                <div v-if="activities.length === 0" class="text-muted small text-center py-3">
                                    Belum ada riwayat aktivitas pada lamaran ini.
                                </div>
                                <div v-else class="d-flex flex-column gap-3">
                                    <div
                                        v-for="(act, idx) in activities"
                                        :key="act.id || idx"
                                        class="d-flex gap-3 pb-3"
                                        :class="{ 'border-bottom': idx < activities.length - 1 }"
                                    >
                                        <div class="d-flex flex-column align-items-center pt-1">
                                            <span
                                                class="rounded-circle"
                                                :class="idx === 0 ? 'bg-primary' : 'bg-secondary'"
                                                style="width: 10px; height: 10px;"
                                            ></span>
                                        </div>
                                        <div class="flex-grow-1">
                                            <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-1">
                                                <div class="d-flex align-items-center gap-2">
                                                    <span v-html="statusBadgeHtml(act.status)"></span>
                                                    <span class="fw-semibold small">{{ act.activity_type || 'ACTIVITY' }}</span>
                                                </div>
                                                <small class="text-muted">{{ formatDate(act.activity_date || act.created_at) }}</small>
                                            </div>
                                            <p v-if="act.notes" class="mb-0 text-secondary small">{{ act.notes }}</p>
                                            <div v-else class="text-muted small fst-italic">Tidak ada catatan</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="card mb-0">
                            <div class="card-header bg-white d-flex align-items-center gap-2">
                                <span class="bg-primary rounded" style="width: 4px; height: 16px;"></span>
                                <h6 class="mb-0 fw-bold">Application Detail</h6>
                            </div>
                            <div class="card-body">
                                <div class="row g-3">
                                    <div class="col-md-4">
                                        <div class="text-muted small">Source</div>
                                        <div class="fw-semibold">{{ detail.source || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Apply In</div>
                                        <div class="fw-semibold">{{ detail.apply_in || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Applied At</div>
                                        <div class="fw-semibold">{{ formatDate(detail.applied_at) }}</div>
                                    </div>
                                    <div class="col-12">
                                        <div class="text-muted small">Notes</div>
                                        <div class="text-secondary">{{ detail.notes || '-' }}</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="card mb-0">
                            <div class="card-header bg-white d-flex align-items-center gap-2">
                                <span class="bg-primary rounded" style="width: 4px; height: 16px;"></span>
                                <h6 class="mb-0 fw-bold">Company Profile</h6>
                            </div>
                            <div class="card-body">
                                <div class="row g-3">
                                    <div class="col-md-4">
                                        <div class="text-muted small">Company Name</div>
                                        <div class="fw-semibold">{{ company.name || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Industry</div>
                                        <div class="fw-semibold">{{ company.industry || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Email</div>
                                        <div class="fw-semibold">{{ company.email || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Phone</div>
                                        <div class="fw-semibold">{{ company.phone || '-' }}</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Website</div>
                                        <a
                                            v-if="company.website"
                                            :href="company.website"
                                            target="_blank"
                                            rel="noopener noreferrer"
                                            class="fw-semibold text-primary"
                                        >
                                            {{ company.website }}
                                        </a>
                                        <div v-else class="fw-semibold">-</div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="text-muted small">Address</div>
                                        <div class="fw-semibold">{{ company.address || '-' }}</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="card mb-0">
                            <div class="card-header bg-white d-flex align-items-center gap-2">
                                <span class="bg-primary rounded" style="width: 4px; height: 16px;"></span>
                                <h6 class="mb-0 fw-bold">Job Description Sections</h6>
                                <span class="badge bg-secondary ms-auto">{{ sections.length }}</span>
                            </div>
                            <div class="card-body">
                                <div v-if="sections.length === 0" class="text-muted small text-center py-3">
                                    Belum ada section deskripsi pekerjaan.
                                </div>
                                <div v-else class="d-flex flex-column gap-3">
                                    <div
                                        v-for="section in sections"
                                        :key="section.id"
                                        class="border rounded p-3 bg-white"
                                    >
                                        <div class="d-flex align-items-center justify-content-between mb-2">
                                            <h6 class="mb-0 fw-bold">{{ section.title || 'Section' }}</h6>
                                            <span v-if="section.section_type" class="badge bg-light text-dark border">
                                                {{ section.section_type }}
                                            </span>
                                        </div>
                                        <ul v-if="getSectionItems(section).length > 0" class="mb-0 ps-3 small text-secondary">
                                            <li v-for="item in getSectionItems(section)" :key="item.id" class="mb-1">
                                                {{ item.content }}
                                            </li>
                                        </ul>
                                        <div v-else class="text-muted small fst-italic">Belum ada item pada section ini.</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light" @click="emit('close')">Tutup</button>
                </div>
            </div>
        </div>
    </div>
</template>
