<script setup lang="ts">
import { ref, computed, watch, nextTick, onBeforeUnmount } from 'vue'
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
const { touchSession, clearSessionAndRedirect } = useAuth()

const activeTab = ref<'generate' | 'history'>('generate')
const selectedMode = ref<CareerOpsModule>('application_kit')
const isSubmitting = ref(false)
const submitNotice = ref<{ type: 'success' | 'error'; message: string } | null>(null)

const historyTableRef = ref<HTMLTableElement | null>(null)
let historyDtInstance: any = null
const historyModuleFilter = ref<CareerOpsModule | ''>('')
const selectedRecord = ref<CareerOpsRecord | null>(null)
const detailModalOpen = ref(false)
const detailRecordId = ref<number | null>(null)

const form = ref({
    language: CAREER_OPS_DEFAULTS.language,
    generate_pdf: CAREER_OPS_DEFAULTS.generate_pdf,
    async: true,
    model: '',
    template: '',
    format: 'a4' as 'a4' | 'letter',
    tone: '',
    maxPages: '' as number | ''
})

const includeFlags = ref<CareerOpsIncludeFlags>({ ...CAREER_OPS_DEFAULT_INCLUDE })

const modeOptions: Array<{ value: CareerOpsModule; label: string; caption: string }> = [
    { value: 'application_kit', label: 'Application Kit', caption: 'Paket lengkap CV & Cover Letter' },
    { value: 'tailored_cv', label: 'Tailored CV', caption: 'Khusus penyesuaian CV ATS' },
    { value: 'cover_letter', label: 'Cover Letter', caption: 'Khusus surat lamaran & outreach' }
]

const includeOptionList: Array<{ key: keyof CareerOpsIncludeFlags; label: string }> = [
    { key: 'tailoredCv', label: 'Tailored CV' },
    { key: 'coverLetter', label: 'Cover Letter' },
    { key: 'cvIngest', label: 'CV Ingest' },
    { key: 'jobEvaluation', label: 'Job Evaluation' },
    { key: 'formAnswers', label: 'Form Answers' }
]

const cvOverride = ref<{ template: string; tone: string; format: '' | 'a4' | 'letter'; language: string }>({
    template: '',
    tone: '',
    format: '',
    language: ''
})

const clOverride = ref<{ template: string; tone: string; format: '' | 'a4' | 'letter'; language: string }>({
    template: '',
    tone: '',
    format: '',
    language: ''
})

const moduleLangs = ref<{ cvIngest: string; jobEvaluation: string; formAnswers: string }>({
    cvIngest: '',
    jobEvaluation: '',
    formAnswers: ''
})

const formQuestionsText = ref('')

const buildModuleOverride = (raw: { template: string; tone: string; format: '' | 'a4' | 'letter'; language: string }, fallbackLang: string) => {
    const out: Record<string, string> = {
        language: raw.language.trim() || fallbackLang
    }
    if (raw.template.trim()) out.template = raw.template.trim()
    if (raw.tone.trim()) out.tone = raw.tone.trim()
    if (raw.format) out.format = raw.format
    return out
}

const isAsyncLocked = computed(() => selectedMode.value === 'application_kit')

const extractErrorMessage = (error: any): string => {
    return (
        error?.data?.message ||
        error?.data?.error ||
        error?.message ||
        'Gagal memproses permintaan Career-Ops.'
    )
}

const formatModuleLabel = (mod?: string): string => {
    const val = String(mod || '').toLowerCase()
    if (val === 'application_kit') return 'Application Kit'
    if (val === 'cover_letter') return 'Cover Letter'
    return 'Tailored CV'
}

const renderStatusBadge = (status?: string): string => {
    const val = String(status || '').toLowerCase()
    if (val === 'completed') return '<span class="badge bg-success">Completed</span>'
    if (val === 'processing') return '<span class="badge bg-warning text-dark">Processing</span>'
    if (val === 'failed') return '<span class="badge bg-danger">Failed</span>'
    return `<span class="badge bg-secondary">${val || '-'}</span>`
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

const destroyHistoryTable = () => {
    if (typeof window === 'undefined') {
        historyDtInstance = null
        return
    }
    const $ = (window as any).$
    if (!$ || !historyTableRef.value) {
        historyDtInstance = null
        return
    }
    try {
        if ($.fn.DataTable.isDataTable(historyTableRef.value)) {
            $(historyTableRef.value).off('.dt-co')
            if (historyTableRef.value.isConnected) {
                $(historyTableRef.value).DataTable().destroy()
            }
        }
    } catch {
        historyDtInstance = null
    }
    historyDtInstance = null
}

const initHistoryTable = async () => {
    if (typeof window === 'undefined') return
    await nextTick()
    const $ = (window as any).$
    if (!$ || !historyTableRef.value || !props.jobApplicationId) return

    destroyHistoryTable()

    historyDtInstance = $(historyTableRef.value).DataTable({
        responsive: true,
        pageLength: 5,
        lengthMenu: [5, 10, 25],
        serverSide: true,
        processing: true,
        ajax: {
            url: '/api/job-application/tailored-cv',
            type: 'GET',
            cache: true,
            data: function (d: any) {
                const params: Record<string, any> = {
                    draw: d.draw,
                    page: Math.floor(d.start / d.length) + 1,
                    per_page: d.length,
                    search: d.search.value,
                    sort: '-id',
                    job_application_id: props.jobApplicationId
                }
                if (historyModuleFilter.value) {
                    params.module = historyModuleFilter.value
                }
                return params
            },
            dataSrc: function (json: any) {
                touchSession()
                const rows = Array.isArray(json?.data) ? json.data : []
                if (!Number.isFinite(Number(json?.recordsTotal))) {
                    json.recordsTotal = Number(json?.meta?.total ?? rows.length)
                }
                if (!Number.isFinite(Number(json?.recordsFiltered))) {
                    json.recordsFiltered = Number(json?.meta?.total ?? json.recordsTotal ?? rows.length)
                }
                return rows
            },
            error: function (xhr: any) {
                if (xhr.status === 401) {
                    clearSessionAndRedirect()
                }
            }
        },
        columns: [
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center',
                render: function (_data: any, _type: any, _row: any, meta: any) {
                    return meta.row + meta.settings._iDisplayStart + 1
                }
            },
            {
                data: 'module',
                render: (data: string) => formatModuleLabel(data)
            },
            {
                data: 'status',
                className: 'text-center',
                render: (data: string) => renderStatusBadge(data)
            },
            {
                data: 'model',
                render: (data: string) => data || 'Default'
            },
            {
                data: 'match_score',
                className: 'text-center',
                render: (data: any) => (data !== null && data !== undefined && data !== '' ? data : '-')
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center',
                render: function (_data: any, _type: any, row: any) {
                    let btns = `<button type="button" title="Detail" class="btn btn-sm btn-info btn-co-detail me-1" data-id="${row.id}"><i class="mdi mdi-eye-outline"></i></button>`
                    if (row.cv_pdf_url) {
                        btns += `<a href="${row.cv_pdf_url}" target="_blank" rel="noopener noreferrer" title="CV PDF" class="btn btn-sm btn-secondary me-1"><i class="mdi mdi-file-pdf-box"></i></a>`
                    }
                    if (!row.deleted_at) {
                        btns += `<button type="button" title="Hapus" class="btn btn-sm btn-danger btn-co-delete" data-id="${row.id}"><i class="mdi mdi-trash-can-outline"></i></button>`
                    } else {
                        btns += `<button type="button" title="Restore" class="btn btn-sm btn-success btn-co-restore me-1" data-id="${row.id}"><i class="mdi mdi-restore"></i></button>`
                        btns += `<button type="button" title="Hapus Permanen" class="btn btn-sm btn-outline-danger btn-co-force" data-id="${row.id}"><i class="mdi mdi-delete-forever-outline"></i></button>`
                    }
                    return btns
                }
            }
        ],
        dom:
            "<'row pt-2'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6'f>>" +
            "<'row'<'col-sm-12 table-responsive'tr>>" +
            "<'row pb-2'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
        language: {
            paginate: {
                previous: "<i class='mdi mdi-chevron-left'>",
                next: "<i class='mdi mdi-chevron-right'>"
            }
        },
        drawCallback: function () {
            $(historyTableRef.value).find('.dataTables_paginate > .pagination').addClass('pagination-rounded')
        }
    })

    $(historyTableRef.value).on('click.dt-co', '.btn-co-detail', function (this: HTMLElement) {
        const id = $(this).data('id')
        const rowData = historyDtInstance.rows().data().toArray().find((item: any) => item.id == id)
        if (rowData) openDetail(rowData)
    })

    $(historyTableRef.value).on('click.dt-co', '.btn-co-delete', function (this: HTMLElement) {
        handleDelete($(this).data('id'))
    })

    $(historyTableRef.value).on('click.dt-co', '.btn-co-restore', function (this: HTMLElement) {
        handleRestore($(this).data('id'))
    })

    $(historyTableRef.value).on('click.dt-co', '.btn-co-force', function (this: HTMLElement) {
        handleForceDelete($(this).data('id'))
    })
}

const reloadHistoryTable = () => {
    if (historyDtInstance) {
        historyDtInstance.ajax.reload(null, true)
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
        const payload: Record<string, any> = {
            ...form.value,
            model: typeof form.value.model === 'string' ? form.value.model.trim() : '',
            template: typeof form.value.template === 'string' ? form.value.template.trim() : '',
            async: isAsyncLocked.value ? true : form.value.async,
            include: {
                ...includeFlags.value,
                applyPrefill: false,
                cvStudioRewrite: false
            }
        }

        if (selectedMode.value === 'application_kit') {
            const fallbackLang = (form.value.language || 'en').trim() || 'en'
            payload.company = props.companyName || ''
            payload.role = props.positionTitle || ''
            payload.tailoredCv = buildModuleOverride(cvOverride.value, fallbackLang)
            payload.coverLetter = buildModuleOverride(clOverride.value, fallbackLang)
            payload.cvIngest = { language: moduleLangs.value.cvIngest.trim() || fallbackLang }
            payload.jobEvaluation = { language: moduleLangs.value.jobEvaluation.trim() || fallbackLang }
            payload.formAnswers = { language: moduleLangs.value.formAnswers.trim() || fallbackLang }
            payload.applyPrefill = { language: fallbackLang }
            payload.cvStudioRewrite = { language: fallbackLang }
            const qList = formQuestionsText.value
                .split(/\r?\n/)
                .map((s) => s.trim())
                .filter(Boolean)
            if (qList.length > 0) {
                payload.formQuestions = qList
            }
        }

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
                ? 'Permintaan masuk antrean proses. Pantau hasilnya pada tab Riwayat.'
                : 'Pemrosesan selesai.')

        submitNotice.value = { type: 'success', message: msg }
        emit('generated')
        activeTab.value = 'history'
        if (historyDtInstance) {
            reloadHistoryTable()
        } else {
            await initHistoryTable()
        }
    } catch (error: any) {
        submitNotice.value = { type: 'error', message: extractErrorMessage(error) }
    } finally {
        isSubmitting.value = false
    }
}

const openDetail = (item: CareerOpsRecord) => {
    selectedRecord.value = item
    detailRecordId.value = Number(item.id)
    detailModalOpen.value = true
}

const handleDelete = async (id: number) => {
    const confirm = await Swal.fire({
        title: 'Hapus record ini?',
        text: `Record #${id} akan dipindahkan ke trash.`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Hapus',
        cancelButtonText: 'Batal',
        confirmButtonColor: '#d33'
    })
    if (!confirm.isConfirmed) return
    try {
        const res = await careerOps.deleteRecord(id)
        if (!res || res.status === false) {
            await Swal.fire({
                icon: 'error',
                title: 'Gagal',
                text: res?.message || 'Gagal menghapus record.'
            })
            return
        }
        if (selectedRecord.value?.id === id) selectedRecord.value = null
        reloadHistoryTable()
        await Swal.fire({
            icon: 'success',
            title: 'Berhasil',
            text: res?.message || `Record #${id} berhasil dipindahkan ke trash.`,
            timer: 1800,
            showConfirmButton: false
        })
    } catch (error: any) {
        await Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: extractErrorMessage(error)
        })
    }
}

const handleRestore = async (id: number) => {
    try {
        const res = await careerOps.restoreRecord(id)
        if (!res || res.status === false) {
            await Swal.fire({
                icon: 'error',
                title: 'Gagal',
                text: res?.message || 'Gagal memulihkan record.'
            })
            return
        }
        reloadHistoryTable()
        await Swal.fire({
            icon: 'success',
            title: 'Berhasil',
            text: res?.message || `Record #${id} berhasil dipulihkan.`,
            timer: 1800,
            showConfirmButton: false
        })
    } catch (error: any) {
        await Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: extractErrorMessage(error)
        })
    }
}

const handleForceDelete = async (id: number) => {
    const confirm = await Swal.fire({
        title: 'Hapus permanen?',
        text: `Record #${id} tidak dapat dipulihkan setelah dihapus permanen.`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonText: 'Hapus Permanen',
        cancelButtonText: 'Batal',
        confirmButtonColor: '#d33'
    })
    if (!confirm.isConfirmed) return
    try {
        const res = await careerOps.forceDeleteRecord(id)
        if (!res || res.status === false) {
            await Swal.fire({
                icon: 'error',
                title: 'Gagal',
                text: res?.message || 'Gagal menghapus permanen record.'
            })
            return
        }
        if (selectedRecord.value?.id === id) selectedRecord.value = null
        reloadHistoryTable()
        await Swal.fire({
            icon: 'success',
            title: 'Berhasil',
            text: res?.message || `Record #${id} berhasil dihapus permanen.`,
            timer: 1800,
            showConfirmButton: false
        })
    } catch (error: any) {
        await Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: extractErrorMessage(error)
        })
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
    () => props.open,
    async (isOpen) => {
        if (isOpen) {
            lockBodyScroll()
            submitNotice.value = null
            selectedRecord.value = null
            activeTab.value = 'generate'
            form.value.model = ''
            form.value.template = ''
        } else {
            detailModalOpen.value = false
            destroyHistoryTable()
            await nextTick()
            unlockBodyScroll()
        }
    },
    { immediate: true }
)

watch(activeTab, async (tab) => {
    if (props.open && tab === 'history') {
        if (historyDtInstance) {
            reloadHistoryTable()
        } else {
            await initHistoryTable()
        }
    }
})

watch(historyModuleFilter, () => {
    reloadHistoryTable()
})

onBeforeUnmount(() => {
    unlockBodyScroll()
    destroyHistoryTable()
})
</script>

<template>
    <div>
        <div v-if="open" class="modal fade show d-block" tabindex="-1" role="dialog" style="background: rgba(0, 0, 0, 0.5); z-index: 1055;">
        <div class="modal-dialog modal-xl modal-dialog-scrollable" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <div>
                        <h5 class="modal-title mb-0">Career-Ops Workspace</h5>
                        <small class="text-muted">
                            Job Application #{{ jobApplicationId }}
                            <span v-if="companyName"> / {{ companyName }}</span>
                            <span v-if="positionTitle"> ({{ positionTitle }})</span>
                        </small>
                    </div>
                    <button type="button" class="btn-close" aria-label="Close" @click="emit('close')"></button>
                </div>

                <div class="modal-body">
                    <ul class="nav nav-tabs nav-bordered mb-3">
                        <li class="nav-item">
                            <button
                                type="button"
                                class="nav-link"
                                :class="{ active: activeTab === 'generate' }"
                                @click="activeTab = 'generate'"
                            >
                                Generate
                            </button>
                        </li>
                        <li class="nav-item">
                            <button
                                type="button"
                                class="nav-link"
                                :class="{ active: activeTab === 'history' }"
                                @click="activeTab = 'history'"
                            >
                                Riwayat
                            </button>
                        </li>
                    </ul>

                    <div v-show="activeTab === 'generate'">
                        <div class="row g-2 mb-3">
                            <div v-for="opt in modeOptions" :key="opt.value" class="col-md-4">
                                <button
                                    type="button"
                                    class="w-100 text-start btn"
                                    :class="selectedMode === opt.value ? 'btn-primary' : 'btn-outline-secondary'"
                                    @click="selectedMode = opt.value"
                                >
                                    <div class="fw-semibold">{{ opt.label }}</div>
                                    <small :class="selectedMode === opt.value ? 'text-white-50' : 'text-muted'">
                                        {{ opt.caption }}
                                    </small>
                                </button>
                            </div>
                        </div>

                        <div
                            v-if="submitNotice"
                            class="alert py-2"
                            :class="submitNotice.type === 'success' ? 'alert-success' : 'alert-danger'"
                        >
                            {{ submitNotice.message }}
                        </div>

                        <form @submit.prevent="handleGenerate">
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="form-label" for="co-language">Language</label>
                                    <select id="co-language" v-model="form.language" class="form-select">
                                        <option value="en">English (en)</option>
                                        <option value="id">Bahasa Indonesia (id)</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label" for="co-format">Format PDF</label>
                                    <select id="co-format" v-model="form.format" class="form-select">
                                        <option value="a4">A4</option>
                                        <option value="letter">Letter</option>
                                    </select>
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="form-label" for="co-model">Model (Opsional)</label>
                                    <input
                                        id="co-model"
                                        v-model="form.model"
                                        type="text"
                                        class="form-control"
                                        placeholder="Kosongkan untuk default server"
                                    />
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label" for="co-template">Template (Opsional)</label>
                                    <input
                                        id="co-template"
                                        v-model="form.template"
                                        type="text"
                                        class="form-control"
                                        placeholder="Kosongkan untuk default server"
                                    />
                                </div>
                            </div>

                            <div v-if="selectedMode === 'application_kit'" class="mb-3">
                                <label class="form-label" for="co-tone">Tone (Opsional)</label>
                                <input
                                    id="co-tone"
                                    v-model="form.tone"
                                    type="text"
                                    class="form-control"
                                    placeholder="Contoh: formal professional, technical direct"
                                />
                            </div>

                            <div v-if="selectedMode === 'tailored_cv'" class="mb-3">
                                <label class="form-label" for="co-max-pages">Max Pages (Opsional, 1-20)</label>
                                <input
                                    id="co-max-pages"
                                    v-model="form.maxPages"
                                    type="number"
                                    min="1"
                                    max="20"
                                    class="form-control"
                                    placeholder="Kosongkan untuk default"
                                />
                            </div>

                            <div v-if="selectedMode === 'application_kit'" class="mb-3">
                                <label class="form-label d-block">Modul yang disertakan</label>
                                <div class="row g-2 p-2 border rounded bg-light">
                                    <div v-for="item in includeOptionList" :key="item.key" class="col-md-4 col-6">
                                        <div class="form-check">
                                            <input
                                                :id="`inc-${item.key}`"
                                                v-model="includeFlags[item.key]"
                                                type="checkbox"
                                                class="form-check-input"
                                            />
                                            <label class="form-check-label" :for="`inc-${item.key}`">{{ item.label }}</label>
                                        </div>
                                    </div>
                                </div>

                                <div class="row g-2 mt-2">
                                    <div v-if="includeFlags.tailoredCv" class="col-md-6">
                                        <div class="p-2 border rounded bg-white">
                                            <div class="small fw-semibold mb-2">Override Tailored CV (Opsional)</div>
                                            <input
                                                v-model="cvOverride.template"
                                                type="text"
                                                class="form-control form-control-sm mb-2"
                                                placeholder="Template CV (kosongkan = default)"
                                            />
                                            <input
                                                v-model="cvOverride.tone"
                                                type="text"
                                                class="form-control form-control-sm mb-2"
                                                placeholder="Tone CV (mis. technical direct)"
                                            />
                                            <select v-model="cvOverride.format" class="form-select form-select-sm mb-2">
                                                <option value="">Format CV (default)</option>
                                                <option value="a4">A4</option>
                                                <option value="letter">Letter</option>
                                            </select>
                                            <select v-model="cvOverride.language" class="form-select form-select-sm">
                                                <option value="">Bahasa CV (ikuti global)</option>
                                                <option value="en">English (en)</option>
                                                <option value="id">Indonesia (id)</option>
                                            </select>
                                        </div>
                                    </div>
                                    <div v-if="includeFlags.coverLetter" class="col-md-6">
                                        <div class="p-2 border rounded bg-white">
                                            <div class="small fw-semibold mb-2">Override Cover Letter (Opsional)</div>
                                            <input
                                                v-model="clOverride.template"
                                                type="text"
                                                class="form-control form-control-sm mb-2"
                                                placeholder="Template Cover Letter (kosongkan = default)"
                                            />
                                            <input
                                                v-model="clOverride.tone"
                                                type="text"
                                                class="form-control form-control-sm mb-2"
                                                placeholder="Tone Cover Letter (mis. warm and concise)"
                                            />
                                            <select v-model="clOverride.format" class="form-select form-select-sm mb-2">
                                                <option value="">Format Cover Letter (default)</option>
                                                <option value="a4">A4</option>
                                                <option value="letter">Letter</option>
                                            </select>
                                            <select v-model="clOverride.language" class="form-select form-select-sm">
                                                <option value="">Bahasa Cover Letter (ikuti global)</option>
                                                <option value="en">English (en)</option>
                                                <option value="id">Indonesia (id)</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>

                                <div class="row g-2 mt-2">
                                    <div class="col-md-4">
                                        <label class="form-label small mb-1">Bahasa CV Ingest</label>
                                        <select v-model="moduleLangs.cvIngest" class="form-select form-select-sm">
                                            <option value="">Ikuti global</option>
                                            <option value="en">English (en)</option>
                                            <option value="id">Indonesia (id)</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label small mb-1">Bahasa Job Evaluation</label>
                                        <select v-model="moduleLangs.jobEvaluation" class="form-select form-select-sm">
                                            <option value="">Ikuti global</option>
                                            <option value="en">English (en)</option>
                                            <option value="id">Indonesia (id)</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label small mb-1">Bahasa Form Answers</label>
                                        <select v-model="moduleLangs.formAnswers" class="form-select form-select-sm">
                                            <option value="">Ikuti global</option>
                                            <option value="en">English (en)</option>
                                            <option value="id">Indonesia (id)</option>
                                        </select>
                                    </div>
                                </div>

                                <div v-if="includeFlags.formAnswers" class="mt-2">
                                    <label class="form-label small mb-1">Form Questions (1 pertanyaan per baris, opsional)</label>
                                    <textarea
                                        v-model="formQuestionsText"
                                        rows="2"
                                        class="form-control form-control-sm"
                                        placeholder="Years of Node.js experience?"
                                    ></textarea>
                                </div>
                            </div>

                            <div class="d-flex flex-wrap gap-4 mb-3">
                                <div class="form-check">
                                    <input id="co-gen-pdf" v-model="form.generate_pdf" type="checkbox" class="form-check-input" />
                                    <label class="form-check-label" for="co-gen-pdf">Generate PDF</label>
                                </div>
                                <div class="form-check">
                                    <input
                                        id="co-async"
                                        v-model="form.async"
                                        type="checkbox"
                                        class="form-check-input"
                                        :disabled="isAsyncLocked"
                                    />
                                    <label class="form-check-label" for="co-async">
                                        Async Queue
                                        <span v-if="isAsyncLocked" class="text-muted small">(wajib aktif untuk Application Kit)</span>
                                    </label>
                                </div>
                            </div>

                            <div class="d-flex justify-content-end gap-2 pt-2 border-top">
                                <button type="button" class="btn btn-light" @click="emit('close')">Batal</button>
                                <button type="submit" class="btn btn-primary" :disabled="isSubmitting">
                                    {{ isSubmitting ? 'Memproses...' : 'Jalankan Generate' }}
                                </button>
                            </div>
                        </form>
                    </div>

                    <div v-show="activeTab === 'history'">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <select v-model="historyModuleFilter" class="form-select form-select-sm" style="width: 180px;">
                                <option value="">Semua Modul</option>
                                <option value="application_kit">Application Kit</option>
                                <option value="tailored_cv">Tailored CV</option>
                                <option value="cover_letter">Cover Letter</option>
                            </select>
                            <button type="button" class="btn btn-sm btn-light" @click="reloadHistoryTable">
                                <i class="mdi mdi-refresh me-1"></i>Refresh
                            </button>
                        </div>

                        <table ref="historyTableRef" class="table table-centered dt-responsive nowrap w-100">
                            <thead class="table-light">
                                <tr>
                                    <th>#</th>
                                    <th>Modul</th>
                                    <th>Status</th>
                                    <th>Model</th>
                                    <th>Skor</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody></tbody>
                        </table>

                    </div>
                </div>
            </div>
        </div>
    </div>

        <CareerOpsDetailModal
        :open="detailModalOpen"
        :record-id="detailRecordId"
        :initial-record="selectedRecord"
        @close="detailModalOpen = false"
    />
    </div>
</template>