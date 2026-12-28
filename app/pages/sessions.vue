<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const { revokeSession, revokeOtherSessions } = useSessions()
const { touchSession, clearSessionAndRedirect } = useAuth()

const tableRef = ref(null)
let dataTableInstance = null

const isLoading = ref(false)
const isRevokingAll = ref(false)
const otherSessionsCount = ref(0)

const escapeHtml = (value) => String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')

const toTimestamp = (value) => {
    if (!value) return 0
    const ms = new Date(value).getTime()
    return Number.isNaN(ms) ? 0 : ms
}

const formatDateTime = (value) => {
    if (!value) return '-'
    const parsed = new Date(value)
    if (Number.isNaN(parsed.getTime())) return String(value)
    return parsed.toLocaleString('id-ID')
}

const sortSessions = (items) => {
    return [...items].sort((a, b) => {
        if (a.is_current && !b.is_current) return -1
        if (!a.is_current && b.is_current) return 1
        const aTime = toTimestamp(a.last_used_at) || toTimestamp(a.created_at)
        const bTime = toTimestamp(b.last_used_at) || toTimestamp(b.created_at)
        return bTime - aTime
    })
}

const initTable = async () => {
    await nextTick()

    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('click', '.btn-revoke')
        $(tableRef.value).off('.dt-custom')
        $(tableRef.value).DataTable().destroy()
    }

    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        serverSide: false,
        processing: true,
        ordering: false,
        ajax: {
            url: '/api/sessions',
            type: 'GET',
            cache: false,
            dataSrc: function (json) {
                touchSession()
                const raw = Array.isArray(json?.data) ? json.data : []
                const sorted = sortSessions(raw)
                otherSessionsCount.value = sorted.filter(s => !s.is_current).length
                return sorted
            },
            error: function (xhr, error, code) {
                if (xhr.status === 401) {
                    clearSessionAndRedirect()
                    return
                }
                console.error('Gagal memuat daftar session aktif:', error, code, xhr.responseText)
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
                data: 'device_name',
                name: 'device_name',
                searchable: true,
                orderable: false,
                defaultContent: '-',
                render: function (data) {
                    return `<span class="fw-medium">${escapeHtml(data || 'Unknown device')}</span>`
                }
            },
            {
                data: 'is_current',
                name: 'is_current',
                searchable: false,
                orderable: false,
                className: 'text-center align-middle',
                render: function (data) {
                    if (data) {
                        return '<span class="badge bg-success-subtle text-success">Device saat ini</span>'
                    }
                    return '<span class="badge bg-secondary-subtle text-secondary">Aktif</span>'
                }
            },
            {
                data: 'last_used_at',
                name: 'last_used_at',
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: (data) => escapeHtml(formatDateTime(data))
            },
            {
                data: 'created_at',
                name: 'created_at',
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: (data) => escapeHtml(formatDateTime(data))
            },
            {
                data: 'access_expires_at',
                name: 'access_expires_at',
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: (data) => escapeHtml(formatDateTime(data))
            },
            {
                data: 'expires_at',
                name: 'expires_at',
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: (data) => escapeHtml(formatDateTime(data))
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center align-middle',
                render: function (data, type, row) {
                    if (row.is_current) {
                        return '<span class="text-muted small">Sedang dipakai</span>'
                    }
                    const safeId = escapeHtml(row.id)
                    const safeName = escapeHtml(row.device_name || 'device ini')
                    return `<button type="button" class="btn btn-sm btn-danger btn-revoke" data-id="${safeId}" data-device="${safeName}" title="Putuskan session">
                                <i class="mdi mdi-logout-variant"></i>
                            </button>`
                }
            }
        ],
        createdRow: function (row, data) {
            if (data && data.is_current) {
                $(row).addClass('table-success bg-opacity-10')
            }
        },
        dom:
            "<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6'f>>" +
            "<'row'<'col-sm-12 table-responsive'tr>>" +
            "<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
        language: {
            paginate: {
                previous: "<i class='mdi mdi-chevron-left'>",
                next: "<i class='mdi mdi-chevron-right'>"
            },
            emptyTable: 'Belum ada session aktif ditemukan.'
        },
        drawCallback: function () {
            $('.dataTables_paginate > .pagination').addClass('pagination-rounded')
        }
    })

    $(tableRef.value).on('click', '.btn-revoke', function () {
        const id = $(this).data('id')
        const device = $(this).data('device') || 'device ini'
        handleRevoke(id, device)
    })
}

onMounted(() => {
    initTable()
})

onBeforeUnmount(() => {
    if (dataTableInstance) {
        $(tableRef.value).off('click', '.btn-revoke')
        dataTableInstance.destroy(true)
    }
})

const reloadTable = () => {
    if (!dataTableInstance) return
    isLoading.value = true
    dataTableInstance.ajax.reload(() => {
        isLoading.value = false
    }, false)
}

const handleRevoke = async (id, deviceLabel) => {
    const result = await Swal.fire({
        title: 'Apakah kamu yakin?',
        text: `Session untuk "${deviceLabel}" akan diputuskan!`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#6c757d',
        confirmButtonText: 'Ya, Putuskan!',
        cancelButtonText: 'Batal',
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            try {
                const response = await revokeSession(id)
                return response
            } catch (error) {
                if (isUnauthorizedError(error)) return null
                Swal.showValidationMessage(error?.data?.message || error?.message || 'Gagal memutuskan session device.')
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed && result.value) {
        if (dataTableInstance) {
            dataTableInstance.ajax.reload(null, false)
        }

        if (result.value.status) {
            Swal.fire({
                icon: 'success',
                title: 'Berhasil!',
                text: `Session untuk "${deviceLabel}" berhasil diputuskan.`,
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire('Failed', result.value?.message || 'Gagal memutuskan session device.', 'error')
        }
    }
}

const handleRevokeOthers = async () => {
    if (isRevokingAll.value || otherSessionsCount.value === 0) return

    const result = await Swal.fire({
        title: 'Apakah kamu yakin?',
        text: `${otherSessionsCount.value} session device lain akan diputuskan. Device saat ini tetap login!`,
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#6c757d',
        confirmButtonText: 'Ya, Putuskan Semua!',
        cancelButtonText: 'Batal',
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            isRevokingAll.value = true
            try {
                const response = await revokeOtherSessions()
                return response
            } catch (error) {
                if (isUnauthorizedError(error)) return null
                Swal.showValidationMessage(error?.data?.message || error?.message || 'Gagal memutuskan session device lain.')
            } finally {
                isRevokingAll.value = false
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed && result.value) {
        if (dataTableInstance) {
            dataTableInstance.ajax.reload(null, false)
        }

        if (result.value.status) {
            Swal.fire({
                icon: 'success',
                title: 'Berhasil!',
                text: `${result.value?.revoked ?? 0} session device lain berhasil diputuskan.`,
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire('Failed', result.value?.message || 'Gagal memutuskan session device lain.', 'error')
        }
    }
}
</script>

<template>
    <div>
        <!-- Start Content-->
        <div class="container-fluid">
            <!-- start page title -->
            <div class="row">
                <div class="col-12">
                    <div class="page-title-box">
                        <div class="page-title-right">
                            <button
                                type="button"
                                @click="reloadTable"
                                class="btn btn-sm btn-light me-1"
                                :disabled="isLoading"
                                title="Refresh"
                            >
                                <i class="mdi mdi-refresh"></i>
                            </button>
                            <button
                                type="button"
                                @click="handleRevokeOthers"
                                class="btn btn-sm btn-danger"
                                :disabled="isRevokingAll || isLoading || otherSessionsCount === 0"
                            >
                                <i class="mdi mdi-logout-variant me-1"></i> Putuskan Device Lain ({{ otherSessionsCount }})
                            </button>
                        </div>
                        <h4 class="page-title">Manage Session</h4>
                    </div>
                </div>
            </div>
            <!-- end page title -->
            <div class="card">
                <div class="card-body py-0">
                    <table ref="tableRef" class="table table-centered dt-responsive nowrap w-100">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Device</th>
                                <th>Status</th>
                                <th>Terakhir Aktif</th>
                                <th>Mulai Login</th>
                                <th>Access Expires</th>
                                <th>Refresh Expires</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</template>
