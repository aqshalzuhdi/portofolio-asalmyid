<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'
import { useCareerOps } from '~/composables/useCareerOps'

const { touchSession, clearSessionAndRedirect } = useAuth()
const careerOps = useCareerOps()

const tableRef = ref(null)
let dataTableInstance = null

const filterModule = ref('')
const filterStatus = ref('')
const filterJobApplicationId = ref('')

const modalOpen = ref(false)
const activeJobAppId = ref(null)
const activeCompany = ref('')
const activePosition = ref('')

const selectedRecord = ref(null)

const formatGapsList = (gaps) => {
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

const formatModuleLabel = (mod) => {
    const val = String(mod || '').toLowerCase()
    if (val === 'application_kit') return 'Application Kit'
    if (val === 'cover_letter') return 'Cover Letter'
    return 'Tailored CV'
}

const renderStatusBadge = (status) => {
    const val = String(status || '').toLowerCase()
    if (val === 'completed') return '<span class="badge bg-success">Completed</span>'
    if (val === 'processing') return '<span class="badge bg-warning text-dark">Processing</span>'
    if (val === 'failed') return '<span class="badge bg-danger">Failed</span>'
    return `<span class="badge bg-secondary">${val || '-'}</span>`
}

const reloadTable = () => {
    if (dataTableInstance) {
        dataTableInstance.ajax.reload(null, true)
    }
}

const initTable = async () => {
    await nextTick()

    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('.dt-custom')
        $(tableRef.value).DataTable().destroy()
    }

    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        serverSide: true,
        processing: true,
        ajax: {
            url: '/api/job-application/tailored-cv',
            type: 'GET',
            cache: true,
            data: function (d) {
                const currentOrder = d.order?.[0]
                let sort = '-id'

                if (currentOrder) {
                    const orderedColumn = d.columns[currentOrder.column]
                    if (orderedColumn && orderedColumn.orderable !== false) {
                        const columnName = orderedColumn.name || orderedColumn.data
                        if (typeof columnName === 'string' && columnName !== '') {
                            sort = currentOrder.dir === 'asc' ? columnName : `-${columnName}`
                        }
                    }
                }

                const params = {
                    draw: d.draw,
                    page: Math.floor(d.start / d.length) + 1,
                    per_page: d.length,
                    search: d.search.value,
                    sort: sort
                }

                if (filterModule.value) {
                    params.module = filterModule.value
                }
                if (filterStatus.value) {
                    params['filter[status]'] = filterStatus.value
                }
                if (String(filterJobApplicationId.value || '').trim()) {
                    params.job_application_id = String(filterJobApplicationId.value).trim()
                }

                return params
            },
            dataSrc: function (json) {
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
            error: function (xhr, error, code) {
                if (xhr.status === 401) {
                    clearSessionAndRedirect()
                    return
                }
                console.error('Gagal memuat DataTables Career-Ops:', error, code)
            }
        },
        columns: [
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center',
                render: function (data, type, row, meta) {
                    return meta.row + meta.settings._iDisplayStart + 1
                }
            },
            {
                data: 'job_application_id',
                name: 'job_application_id',
                defaultContent: '-',
                render: (data) => (data ? `#${data}` : '-')
            },
            {
                data: 'company',
                name: 'company',
                defaultContent: '-',
                render: (data) => data || '-'
            },
            {
                data: 'module',
                name: 'module',
                defaultContent: '-',
                render: (data) => formatModuleLabel(data)
            },
            {
                data: 'status',
                name: 'status',
                className: 'text-center',
                render: (data) => renderStatusBadge(data)
            },
            {
                data: 'model',
                name: 'model',
                defaultContent: '-',
                render: (data) => data || 'Default'
            },
            {
                data: 'match_score',
                name: 'match_score',
                className: 'text-center',
                defaultContent: '-',
                render: (data) => (data !== null && data !== undefined && data !== '' ? data : '-')
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center align-middle',
                render: function (data, type, row) {
                    let btns = `
                        <button type="button" title="Detail" class="btn btn-sm btn-info btn-detail me-1" data-id="${row.id}">
                            <i class="mdi mdi-eye-outline"></i>
                        </button>
                        <button type="button" title="Generate Ulang" class="btn btn-sm btn-dark btn-regenerate me-1" data-id="${row.id}">
                            <i class="uil-file-edit-alt"></i>
                        </button>
                    `
                    if (row.cv_pdf_url) {
                        btns += `<a href="${row.cv_pdf_url}" target="_blank" rel="noopener noreferrer" title="Buka CV PDF" class="btn btn-sm btn-secondary me-1"><i class="mdi mdi-file-pdf-box"></i></a>`
                    }
                    if (!row.deleted_at) {
                        btns += `<button type="button" title="Hapus" class="btn btn-sm btn-danger btn-delete" data-id="${row.id}"><i class="mdi mdi-trash-can-outline"></i></button>`
                    } else {
                        btns += `
                            <button type="button" title="Restore" class="btn btn-sm btn-success btn-restore me-1" data-id="${row.id}"><i class="mdi mdi-restore"></i></button>
                            <button type="button" title="Hapus Permanen" class="btn btn-sm btn-outline-danger btn-force-delete" data-id="${row.id}"><i class="mdi mdi-delete-forever-outline"></i></button>
                        `
                    }
                    return btns
                }
            }
        ],
        dom:
            "<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6'f>>" +
            "<'row'<'col-sm-12 table-responsive'tr>>" +
            "<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
        language: {
            paginate: {
                previous: "<i class='mdi mdi-chevron-left'>",
                next: "<i class='mdi mdi-chevron-right'>"
            }
        },
        drawCallback: function () {
            $(tableRef.value).find('.dataTables_paginate > .pagination').addClass('pagination-rounded')
        }
    })

    $(tableRef.value).on('click.dt-custom', '.btn-detail', function () {
        const id = $(this).data('id')
        const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)
        if (rowData) {
            openDetailModal(rowData)
        }
    })

    $(tableRef.value).on('click.dt-custom', '.btn-regenerate', function () {
        const id = $(this).data('id')
        const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)
        if (rowData) {
            activeJobAppId.value = Number(rowData.job_application_id)
            activeCompany.value = rowData.company || ''
            activePosition.value = rowData.role || ''
            modalOpen.value = true
        }
    })

    $(tableRef.value).on('click.dt-custom', '.btn-delete', function () {
        handleDelete($(this).data('id'))
    })

    $(tableRef.value).on('click.dt-custom', '.btn-restore', function () {
        handleRestore($(this).data('id'))
    })

    $(tableRef.value).on('click.dt-custom', '.btn-force-delete', function () {
        handleForceDelete($(this).data('id'))
    })
}

const openDetailModal = async (rowData) => {
    selectedRecord.value = rowData
    const modalEl = document.getElementById('careerOpsDetailModal')
    if (modalEl && window.bootstrap) {
        window.bootstrap.Modal.getOrCreateInstance(modalEl).show()
    }
    try {
        const res = await careerOps.getRecord(rowData.id)
        if (res?.data && typeof res.data === 'object') {
            selectedRecord.value = res.data
        }
    } catch {
        selectedRecord.value = rowData
    }
}

const handleDelete = async (id) => {
    const result = await Swal.fire({
        title: 'Apakah kamu yakin?',
        text: 'Data Career-Ops ini akan dipindahkan ke trash.',
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#6c757d',
        confirmButtonText: 'Ya, Hapus!',
        cancelButtonText: 'Batal',
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            try {
                return await careerOps.deleteRecord(id)
            } catch (error) {
                if (isUnauthorizedError(error)) return null
                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed) {
        reloadTable()
        if (result.value?.status) {
            Swal.fire({
                icon: 'success',
                title: 'Terhapus!',
                text: 'Data berhasil dipindahkan ke trash.',
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire('Gagal!', result.value?.message || 'Gagal menghapus data.', 'error')
        }
    }
}

const handleRestore = async (id) => {
    try {
        const res = await careerOps.restoreRecord(id)
        if (res?.status) {
            reloadTable()
            Swal.fire({
                icon: 'success',
                title: 'Dipulihkan!',
                text: 'Data berhasil dipulihkan.',
                timer: 2000,
                showConfirmButton: false
            })
        }
    } catch (error) {
        if (isUnauthorizedError(error)) return
        Swal.fire('Gagal!', error.message || 'Gagal memulihkan data.', 'error')
    }
}

const handleForceDelete = async (id) => {
    const result = await Swal.fire({
        title: 'Hapus permanen?',
        text: 'Data ini tidak dapat dipulihkan setelah dihapus permanen.',
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#6c757d',
        confirmButtonText: 'Hapus Permanen',
        cancelButtonText: 'Batal',
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            try {
                return await careerOps.forceDeleteRecord(id)
            } catch (error) {
                if (isUnauthorizedError(error)) return null
                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed) {
        reloadTable()
        if (result.value?.status) {
            Swal.fire({
                icon: 'success',
                title: 'Terhapus Permanen!',
                text: 'Data berhasil dihapus permanen.',
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire('Gagal!', result.value?.message || 'Gagal menghapus permanen.', 'error')
        }
    }
}

onMounted(() => {
    initTable()
})

onBeforeUnmount(() => {
    if (dataTableInstance) {
        $(tableRef.value).off('.dt-custom')
        dataTableInstance.destroy(true)
    }
})
</script>

<template>
    <div>
        <div class="container-fluid">
            <div class="row">
                <div class="col-12">
                    <div class="page-title-box">
                        <div class="page-title-right d-flex gap-2 align-items-center">
                            <input
                                v-model="filterJobApplicationId"
                                type="number"
                                class="form-control form-control-sm"
                                style="width: 150px;"
                                placeholder="Job App ID"
                                @keyup.enter="reloadTable"
                            />
                            <select
                                v-model="filterModule"
                                class="form-select form-select-sm"
                                style="width: 160px;"
                                @change="reloadTable"
                            >
                                <option value="">Semua Modul</option>
                                <option value="application_kit">Application Kit</option>
                                <option value="tailored_cv">Tailored CV</option>
                                <option value="cover_letter">Cover Letter</option>
                            </select>
                            <select
                                v-model="filterStatus"
                                class="form-select form-select-sm"
                                style="width: 150px;"
                                @change="reloadTable"
                            >
                                <option value="">Semua Status</option>
                                <option value="completed">Completed</option>
                                <option value="processing">Processing</option>
                                <option value="failed">Failed</option>
                            </select>
                            <button type="button" class="btn btn-sm btn-primary" @click="reloadTable">
                                <i class="mdi mdi-refresh"></i>
                            </button>
                        </div>
                        <h4 class="page-title">Career-Ops</h4>
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-body py-0">
                    <table ref="tableRef" class="table table-centered dt-responsive nowrap w-100">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Job App ID</th>
                                <th>Company</th>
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

        <Modal modalId="careerOpsDetailModal" modalTitle="Detail Career-Ops" :hideFooter="true">
            <div v-if="selectedRecord" class="modal-body">
                <div v-if="selectedRecord.error_message" class="alert alert-danger py-2">
                    {{ selectedRecord.error_message }}
                </div>

                <div class="row mb-3">
                    <div class="col-md-4">
                        <div class="text-muted small">Job App ID</div>
                        <div class="fw-semibold">#{{ selectedRecord.job_application_id }}</div>
                    </div>
                    <div class="col-md-4">
                        <div class="text-muted small">Modul</div>
                        <div class="fw-semibold">{{ formatModuleLabel(selectedRecord.module) }}</div>
                    </div>
                    <div class="col-md-4">
                        <div class="text-muted small">Match Score</div>
                        <div class="fw-semibold">{{ selectedRecord.match_score ?? '-' }}</div>
                    </div>
                </div>

                <div v-if="selectedRecord.cv_pdf_url || selectedRecord.cover_letter_pdf_url" class="mb-3 d-flex gap-2">
                    <a
                        v-if="selectedRecord.cv_pdf_url"
                        :href="selectedRecord.cv_pdf_url"
                        target="_blank"
                        rel="noopener noreferrer"
                        class="btn btn-sm btn-primary"
                    >
                        <i class="mdi mdi-file-pdf-box me-1"></i>Buka CV PDF
                    </a>
                    <a
                        v-if="selectedRecord.cover_letter_pdf_url"
                        :href="selectedRecord.cover_letter_pdf_url"
                        target="_blank"
                        rel="noopener noreferrer"
                        class="btn btn-sm btn-secondary"
                    >
                        <i class="mdi mdi-file-pdf-box me-1"></i>Buka Cover Letter PDF
                    </a>
                </div>

                <div v-if="selectedRecord.fit_summary" class="mb-3">
                    <label class="form-label fw-semibold">Fit Summary</label>
                    <p class="mb-0 text-secondary">{{ selectedRecord.fit_summary }}</p>
                </div>

                <div v-if="formatGapsList(selectedRecord.gaps).length > 0" class="mb-3">
                    <label class="form-label fw-semibold">Gaps</label>
                    <ul class="mb-0 ps-3">
                        <li v-for="(gap, idx) in formatGapsList(selectedRecord.gaps)" :key="idx">{{ gap }}</li>
                    </ul>
                </div>

                <div v-if="selectedRecord.tailored_cv_markdown" class="mb-3">
                    <label class="form-label fw-semibold">Tailored CV (Markdown)</label>
                    <pre class="p-2 border rounded bg-light small" style="max-height: 240px; overflow: auto; white-space: pre-wrap;">{{ selectedRecord.tailored_cv_markdown }}</pre>
                </div>

                <div v-if="selectedRecord.cover_letter" class="mb-0">
                    <label class="form-label fw-semibold">Cover Letter</label>
                    <pre class="p-2 border rounded bg-light small" style="max-height: 240px; overflow: auto; white-space: pre-wrap;">{{ selectedRecord.cover_letter }}</pre>
                </div>
            </div>
        </Modal>

        <CareerOpsModal
            :open="modalOpen"
            :job-application-id="activeJobAppId"
            :company-name="activeCompany"
            :position-title="activePosition"
            @close="modalOpen = false"
            @generated="reloadTable"
        />
    </div>
</template>
