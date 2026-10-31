<script setup>
import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const tableRef = ref(null)
let dataTableInstance = null
let dtInterval = null

const config = useRuntimeConfig()

const isSaving = ref(false)
const formEdit = ref({
    id: '',
    name: '',
    email: '',
    phone: '',
    website: '',
    industry: '',
    address: '',
});

onMounted(() => {
    dtInterval = setInterval(() => {
        if (window.$ && window.$.fn && window.$.fn.DataTable) {
            clearInterval(dtInterval)

            nextTick(() => {
                dataTableInstance = $(tableRef.value).DataTable({
                    responsive: true,
                    pageLength: 10,
                    destroy: true,

                    // 1. Aktifkan indikator loading bawaan DataTables
                    processing: true,

                    // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
                    ajax: {
                        url: `${config.public.apiBase}/company`,
                        type: 'GET',
                        cache: true,
                        // headers: {
                        //     'Authorization': `Bearer ${localStorage.getItem('token')}` 
                        // },
                        dataSrc: function (json) {
                            // console.log('Data dari API:', json);

                            if (json && json.data) {
                                return json.data;
                            }
                            return [];
                        },
                        error: function (xhr, error, code) {
                            console.error('Gagal memuat DataTables AJAX:', error, code, xhr.responseText);
                        }
                    },

                    // 3. Petakan kolom sesuai key JSON API
                    columns: [
                        {
                            data: null, // Tidak terikat ke field 'id' database
                            className: 'text-center',
                            render: function (data, type, row, meta) {
                                return meta.row + meta.settings._iDisplayStart + 1;
                            }
                        },
                        {
                            data: 'logo',
                            className: 'text-center align-middle',
                            render: function (data, type, row) {
                                const imageUrl = data ? data : '/images/brands/slack.png'
                                return `<img src="${imageUrl}" alt="Avatar" class="rounded-circle" width="40" height="40" style="object-fit: cover;">`
                            }
                        },
                        { data: 'name' },
                        { data: 'email' },
                        { data: 'phone' },
                        {
                            data: 'website',
                            render: function (data, type, row) {
                                if (!data) return '-'
                                return `<a href="${data}" target="_blank" class="text-primary fw-semibold">${data}</a>`
                            }
                        },
                        { data: 'industry' },
                        { data: 'address' },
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
                        formEdit.value = { ...rowData }

                        // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                        const modalEl = document.getElementById('editCompanyModal')
                        const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                        modal.show()
                    }
                })

                $(tableRef.value).on('click', '.btn-delete', function () {
                    const id = $(this).data('id')
                    handleDelete(id)
                })
            })
        }
    }, 100)
})

onBeforeUnmount(() => {
    if (dtInterval) clearInterval(dtInterval)
    if (dataTableInstance) {
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')
        dataTableInstance.destroy(true)
    }
})

// Fungsi saat form edit disubmit
const handleUpdate = async () => {
    isSaving.value = true // Aktifkan loading

    try {
        // Ambil session dari cookie Nuxt atau localStorage (sesuaikan dengan penyimpananmu)
        // const sessionValue = useCookie('session').value || localStorage.getItem('session') || 'ed39c9870f4e4c20903c72840312798e'
        const sessionValue = '05a2227bfd1a49358d3159b8bf8e9982'

        // Susun payload sesuai format yang diminta
        const payload = {
            action: 'update',
            session: sessionValue,
            data: formEdit.value
        }

        // Lakukan request POST ke API
        const response = await $fetch(`${config.public.apiBase}/company`, {
            method: 'POST',
            body: payload
        })

        console.log(payload);
        console.log(response);

        // Cek jika response sukses dari backend
        if (response && response.status) {
            // 1. Tutup modal Bootstrap
            const modalEl = document.getElementById('editCompanyModal')
            const modal = window.bootstrap.Modal.getInstance(modalEl)
            modal.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (dataTableInstance) {
                dataTableInstance.ajax.reload(null, false) // false menjaga posisi pagination tetap di halaman saat ini
            }

            Swal.fire({
                icon: 'success',
                title: 'Berhasil!',
                text: 'Data company berhasil diperbarui.',
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire({
                icon: 'error',
                title: 'Gagal',
                text: response.message || 'Terjadi kesalahan saat memperbarui data.'
            })
        }

    } catch (error) {
        console.error('Error saat update data:', error)
        Swal.fire({
            icon: 'error',
            title: 'Oops...',
            text: 'Terjadi kesalahan koneksi ke server.'
        })
    } finally {
        isSaving.value = false
    }
}

// Fungsi untuk menghapus data
// Fungsi untuk menghapus data dengan loading SweetAlert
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
                // const sessionValue = useCookie('session').value || localStorage.getItem('session') || ''
                const sessionValue = '05a2227bfd1a49358d3159b8bf8e9982'

                const payload = {
                    action: 'delete',
                    session: sessionValue,
                    id: id
                }

                const response = await $fetch(`${config.public.apiBase}/company`, {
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
                // Tampilkan pesan error jika request gagal / koneksi putus
                Swal.showValidationMessage(`Request gagal: ${error.message}`)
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
                text: 'Data company berhasil dihapus.',
                timer: 2000,
                showConfirmButton: false
            })
        } else {
            Swal.fire('Gagal!', result.value.message || 'Gagal menghapus data.', 'error')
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
                            <button type="button" class="btn btn-sm btn-primary">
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

        <!-- Bootstrap Modal untuk Edit Company -->
        <div class="modal fade" id="editCompanyModal" tabindex="-1" aria-labelledby="editModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header">
                        <h5 class="modal-title" id="editModalLabel">Edit Company</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <form @submit.prevent="handleUpdate">
                        <div class="modal-body">
                            <div class="mb-3">
                                <label class="form-label">Company Name</label>
                                <input v-model="formEdit.name" type="text" class="form-control" required />
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Email</label>
                                <input v-model="formEdit.email" type="email" class="form-control" required />
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Phone</label>
                                <input v-model="formEdit.phone" type="text" class="form-control" />
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Industry</label>
                                <input v-model="formEdit.industry" type="text" class="form-control" />
                            </div>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                            <button type="submit" class="btn btn-primary" :disabled="isSaving">
                                <span v-if="isSaving" class="spinner-border spinner-border-sm me-1" role="status"
                                    aria-hidden="true"></span>
                                <span>{{ isSaving ? 'Saving...' : 'Save Changes' }}</span>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</template>