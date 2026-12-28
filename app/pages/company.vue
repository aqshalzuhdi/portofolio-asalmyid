<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const apiFetch = useApiFetch();
const { touchSession, clearSessionAndRedirect } = useAuth();

const tableRef = ref(null)
let dataTableInstance = null
let dtInterval = null

const companyModalTitle = ref("Create Company");
const companyModalAction = ref("create");
// const isSaving = ref(false)

const form = ref({
    id: '',
    logo: '',
    name: '',
    email: '',
    phone: '',
    website: '',
    industry: '',
    address: '',
});

const initTable = async () => {
    await nextTick()

    // 1. Hancurkan instance lama dulu kalau ada, supaya gak numpuk/bug
    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')

        // Jangan gunakan destroy(true)
        $(tableRef.value).off('.dt-custom');
        $(tableRef.value).DataTable().destroy()
    }

    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        // destroy: true,
        serverSide: true,
        processing: true,

        // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
        ajax: {
            url: `/api/company`,
            type: 'GET',
            cache: true,
            // headers: {
            //     'Authorization': `Bearer ${localStorage.getItem('token')}` 
            // },
            data: function (d) {
                const currentOrder = d.order?.[0];

                let sort = '-id';

                if (currentOrder) {
                    const orderedColumn = d.columns[currentOrder.column];

                    if (orderedColumn && orderedColumn.orderable !== false) {
                        const columnName = orderedColumn.name || orderedColumn.data;

                        if (typeof columnName === 'string' && columnName !== '') {
                            sort = currentOrder.dir === 'asc'
                                ? columnName
                                : `-${columnName}`;
                        }
                    }
                }

                return {
                    draw: d.draw,
                    page: Math.floor(d.start / d.length) + 1,
                    per_page: d.length,
                    search: d.search.value,
                    sort: sort,
                    columns: d.columns.map(column => ({
                        data: column.data,
                        name: column.name,
                        searchable: column.searchable,
                        orderable: column.orderable,
                        search: {
                            value: column.search.value
                        }
                    }))
                };
            },
            dataSrc: function (json) {
                // json.recordsTotal = json.meta?.total ?? 0;
                // json.recordsFiltered = json.meta?.total ?? 0;

                touchSession();
                return json.data || [];
            },
            error: function (xhr, error, code) {
                if (xhr.status === 401) {
                    clearSessionAndRedirect();
                    return;
                }

                console.error('Gagal memuat DataTables AJAX:', error, code, xhr.responseText);
            }
        },

        // 3. Petakan kolom sesuai key JSON API
        columns: [
            {
                data: null, // Tidak terikat ke field 'id' database
                searchable: false,
                orderable: false,
                className: 'text-center',
                render: function (data, type, row, meta) {
                    return meta.row + meta.settings._iDisplayStart + 1;
                }
            },
            {
                data: 'logo',
                className: 'text-center align-middle',
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: function (data, type, row) {
                    const imageUrl = data ? data : '/images/brands/slack.png'
                    return `<img src="${imageUrl}" alt="Avatar" class="rounded-circle" width="40" height="40" style="object-fit: cover;">`
                }
            },
            {
                data: 'name',
                name: 'name',
                searchable: true,
                orderable: false,
                defaultContent: '-',
                render: (data, type, row) => (!data) ? '-' : data,
            },
            {
                data: 'email',
                name: 'email',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: (data, type, row) => (!data) ? '-' : data,
            },
            {
                data: 'phone',
                name: 'phone',
                searchable: true,
                orderable: false,
                defaultContent: '-',
                render: (data, type, row) => (!data || data == '0' || data == 0) ? '-' : data,
            },
            {
                data: 'website',
                name: 'website',
                searchable: true,
                orderable: false,
                defaultContent: '-',
                render: function (data, type, row) {
                    if (!data) return '-'
                    return `<a href="${data}" target="_blank" class="text-primary fw-semibold">${data}</a>`
                }
            },
            {
                data: 'industry',
                name: 'industry',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: (data, type, row) => (!data) ? '-' : data,
            },
            {
                data: 'address',
                name: 'address',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: (data, type, row) => (!data) ? '-' : data,
            },
            {
                data: null,
                className: 'text-center align-middle',
                render: function (data, type, row) {
                    let btn = `<button type="button" class="btn btn-sm btn-primary btn-edit me-1" data-id="${row.id}">
                                                <i class="mdi mdi-square-edit-outline"></i>
                                            </button>
                                            <button type="button" class="btn btn-sm btn-danger btn-delete" data-id="${row.id}">
                                                <i class="mdi mdi-trash-can-outline"></i>
                                            </button>`

                    return btn;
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
            $('.dataTables_paginate > .pagination').addClass('pagination-rounded')
        }
    })

    // Menangkap event klik pada tombol .btn-edit di dalam tabel
    $(tableRef.value).on('click', '.btn-edit', function () {
        const id = $(this).data('id')
        // Ambil data baris tersebut dari instance DataTables
        const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)

        if (rowData) {
            // Masukkan data ke state form
            form.value = { ...rowData }

            companyModalAction.value = "update";
            companyModalTitle.value = "Edit Company";

            // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
            const modalEl = document.getElementById('companyModal')
            const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
            modal.show()
        }
    })

    $(tableRef.value).on('click', '.btn-delete', function () {
        const id = $(this).data('id')
        handleDelete(id)
    })
}

onMounted(() => {
    // dtInterval = setInterval(() => {
    //     if (window.$ && window.$.fn && window.$.fn.DataTable) {
    //         clearInterval(dtInterval)

    //         nextTick(() => {
    //             dataTableInstance = $(tableRef.value).DataTable({
    //                 responsive: true,
    //                 pageLength: 10,
    //                 destroy: true,

    //                 // 1. Aktifkan indikator loading bawaan DataTables
    //                 processing: true,

    //                 // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
    //                 ajax: {
    //                     url: `${config.public.apiBase}/company`,
    //                     type: 'GET',
    //                     cache: true,
    //                     // headers: {
    //                     //     'Authorization': `Bearer ${localStorage.getItem('token')}` 
    //                     // },
    //                     dataSrc: function (json) {
    //                         // console.log('Data dari API:', json);

    //                         if (json && json.data) {
    //                             return json.data;
    //                         }
    //                         return [];
    //                     },
    //                     error: function (xhr, error, code) {
    //                         console.error('Gagal memuat DataTables AJAX:', error, code, xhr.responseText);
    //                     }
    //                 },

    //                 // 3. Petakan kolom sesuai key JSON API
    //                 columns: [
    //                     {
    //                         data: null, // Tidak terikat ke field 'id' database
    //                         className: 'text-center',
    //                         render: function (data, type, row, meta) {
    //                             return meta.row + meta.settings._iDisplayStart + 1;
    //                         }
    //                     },
    //                     {
    //                         data: 'logo',
    //                         className: 'text-center align-middle',
    //                         render: function (data, type, row) {
    //                             const imageUrl = data ? data : '/images/brands/slack.png'
    //                             return `<img src="${imageUrl}" alt="Avatar" class="rounded-circle" width="40" height="40" style="object-fit: cover;">`
    //                         }
    //                     },
    //                     { data: 'name' },
    //                     { data: 'email' },
    //                     { data: 'phone' },
    //                     {
    //                         data: 'website',
    //                         render: function (data, type, row) {
    //                             if (!data) return '-'
    //                             return `<a href="${data}" target="_blank" class="text-primary fw-semibold">${data}</a>`
    //                         }
    //                     },
    //                     { data: 'industry' },
    //                     { data: 'address' },
    //                     {
    //                         data: null,
    //                         className: 'text-center align-middle',
    //                         render: function (data, type, row) {
    //                             let btn = `<button type="button" class="btn btn-sm btn-primary btn-edit me-1" data-id="${row.id}">
    //                                             <i class="mdi mdi-square-edit-outline"></i>
    //                                         </button>
    //                                         <button type="button" class="btn btn-sm btn-danger btn-delete" data-id="${row.id}">
    //                                             <i class="mdi mdi-trash-can-outline"></i>
    //                                         </button>`

    //                             return btn;
    //                         }
    //                     }
    //                 ],
    //                 dom:
    //                     "<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6'f>>" +
    //                     "<'row'<'col-sm-12 table-responsive'tr>>" +
    //                     "<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
    //                 language: {
    //                     paginate: {
    //                         previous: "<i class='mdi mdi-chevron-left'>",
    //                         next: "<i class='mdi mdi-chevron-right'>"
    //                     }
    //                 },
    //                 drawCallback: function () {
    //                     $('.dataTables_paginate > .pagination').addClass('pagination-rounded')
    //                 }
    //             })

    //             // Menangkap event klik pada tombol .btn-edit di dalam tabel
    //             $(tableRef.value).on('click', '.btn-edit', function () {
    //                 const id = $(this).data('id')
    //                 // Ambil data baris tersebut dari instance DataTables
    //                 const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)

    //                 if (rowData) {
    //                     // Masukkan data ke state form
    //                     form.value = { ...rowData }

    //                     companyModalAction.value = "update";
    //                     companyModalTitle.value = "Edit Company";

    //                     // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
    //                     const modalEl = document.getElementById('companyModal')
    //                     const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
    //                     modal.show()
    //                 }
    //             })

    //             $(tableRef.value).on('click', '.btn-delete', function () {
    //                 const id = $(this).data('id')
    //                 handleDelete(id)
    //             })
    //         })
    //     }
    // }, 100)

    initTable();
})

onBeforeUnmount(() => {
    // if (dtInterval) clearInterval(dtInterval)
    if (dataTableInstance) {
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')
        dataTableInstance.destroy(true)
    }
})

const resetForm = () => {
    form.value.logo = ''
    form.value.name = ''
    form.value.email = ''
    form.value.phone = ''
    form.value.website = ''
    form.value.industry = ''
    form.value.address = ''
}

const createBtn = () => {
    companyModalAction.value = "create";
    companyModalTitle.value = "Create Company";

    // Pastikan window.bootstrap ada sebelum menggunakannya
    if (typeof window !== 'undefined' && window.bootstrap) {
        const modalEl = document.getElementById('companyModal')
        if (modalEl) {
            const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
            modal.show()
        } else {
            console.error('Elemen modal tidak ditemukan di DOM.')
        }
    } else {
        console.error('Bootstrap JS belum ter-load.')
    }
}

const isLoading = ref(false);

// Fungsi yang dieksekusi saat form disubmit
const handleFormSubmit = async () => {
    isLoading.value = true

    try {
        const endpoint = companyModalAction.value === 'update' && form.value.id
            ? `/company/${encodeURIComponent(String(form.value.id))}`
            : `/company`
        const response = await apiFetch(endpoint, {
            method: 'POST',
            body: {
                action: companyModalAction.value,
                data: form.value
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetForm();

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('companyModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (dataTableInstance) {
                dataTableInstance.ajax.reload(null, false) // false menjaga posisi pagination tetap di halaman saat ini
            }

            Swal.fire({
                icon: 'success',
                title: 'Berhasil!',
                text: 'Data saved successfully.',
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire({
                icon: 'error',
                title: 'Error',
                text: response.message || 'Failed to fetch or execute the request.'
            })
        }
    } catch (error) {
        if (isUnauthorizedError(error)) return;

        Swal.fire({
            icon: 'error',
            title: 'Request Failed',
            text: error.message || 'Could not process your request. Please try again.'
        })
    } finally {
        isLoading.value = false
    }
}

const handleDelete = async (id) => {
    const result = await Swal.fire({
        title: 'Apakah kamu yakin?',
        text: "Data company ini akan dihapus permanen!",
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#6c757d',
        confirmButtonText: 'Ya, Hapus!',
        cancelButtonText: 'Batal',
        // 1. Aktifkan loader saat tombol konfirmasi ditekan
        showLoaderOnConfirm: true,
        // 2. Jalankan fungsi async di dalam preConfirm
        preConfirm: async () => {
            try {
                const payload = {
                    action: 'delete',
                    id: id
                }

                const response = await apiFetch(`/company/${encodeURIComponent(String(id))}`, {
                    method: 'POST',
                    body: payload
                })

                if (!response || !response.status) {
                    // Lempar pesan error jika status API false/gagal
                    // throw new Error(response?.message || 'Gagal menghapus data.')
                    // throw Swal.fire('Gagal!', response.message || 'Gagal menghapus data.', 'error')
                }

                return response
            } catch (error) {
                if (isUnauthorizedError(error)) return null;

                Swal.showValidationMessage(error?.data?.message || error?.message || 'Could not complete the request. Please try again.')
            }
        },
        // Mencegah modal tertutup otomatis jika klik di luar
        allowOutsideClick: () => !Swal.isLoading()
    })

    // Jika proses preConfirm berhasil tanpa error
    if (result.isConfirmed) {
        // Reload DataTable agar baris yang dihapus hilang dari tabel
        if (dataTableInstance) {
            dataTableInstance.ajax.reload(null, false)
        }

        if (result.value.status) {
            Swal.fire({
                icon: 'success',
                title: 'Terhapus!',
                text: result.value?.message || 'Company deleted successfully.',
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire('Failed', result.value?.message || 'Could not delete the company. Please try again.', 'error')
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
                            <button type="button" @click="createBtn" class="btn btn-sm btn-primary">
                                <i class="mdi mdi-plus"></i>
                            </button>
                        </div>
                        <h4 class="page-title">Company</h4>
                    </div>
                </div>
            </div>
            <!-- end page title -->
            <div class="card">
                <!-- Hapus v-show/v-if, biarkan tabel tampil permanen -->
                <div class="card-body py-0">
                    <table ref="tableRef" class="table table-centered dt-responsive nowrap w-100">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Logo</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                                <th>Website</th>
                                <th>Industry</th>
                                <th>Address</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                    </table>
                </div>
            </div>
        </div>

        <Modal modalId="companyModal" :modalTitle="companyModalTitle" formId="frmCompany" :isLoading="isLoading">
            <form id="frmCompany" @submit.prevent="handleFormSubmit">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Logo</label>
                        <input v-model="form.logo" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Name</label>
                        <input v-model="form.name" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Email</label>
                        <input v-model="form.email" type="email" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Phone</label>
                        <input v-model="form.phone" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Website</label>
                        <input v-model="form.website" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Industry</label>
                        <input v-model="form.industry" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Address</label>
                        <input v-model="form.address" type="text" class="form-control" required />
                    </div>
                </div>
            </form>
        </Modal>
    </div>
</template>