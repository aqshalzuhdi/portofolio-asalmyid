<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const tableRef = ref(null)
let dataTableInstance = null
let dtInterval = null

// const companyOptions = ref([]);
// const fetchCompanies = async () => {
//     try {
//         const response = await $fetch(`${config.public.apiBase}/company`)
//         console.log(response);

//         const rawData = response.data || response
//         companyOptions.value = rawData.map(item => ({
//             id: item.id,
//             text: item.name
//         }))
//     } catch (error) {
//         console.error('Gagal memuat kategori:', error)
//     }
// }

const config = useRuntimeConfig()

const userModalTitle = ref("Create User");
const userModalAction = ref("create");

const form = ref({
    id: '',
    session: '',
    name: '',
    username: '',
    password: '',
    email: '',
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

	const sessionValue = useCookie('session').value || localStorage.getItem('session')

    // 2. Buat instance baru
    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        // destroy: true,
        serverSide: true,
        processing: true,

        // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
        ajax: {
            url: `${config.public.apiBase}/user`,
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
                    session: sessionValue,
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

                return json.data || [];
            },
            error: function (xhr, error, code) {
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
                data: 'name',
				name: 'name',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: (data, type, row) => (!data) ? '-' : data,
            },
            {
                data: 'username',
				name: 'username',
                searchable: true,
                orderable: true,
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
                data: null,
                searchable: false,
                orderable: false,
                defaultContent: '-', 
                className: 'text-center',
                render: function (data, type, row, meta) {
                    return 'SESSION AKTIF';
                }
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
    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-edit',
        function () {
            const id = $(this).data('id')
            // Ambil data baris tersebut dari instance DataTables
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)

            if (rowData) {
                resetForm();

                // Masukkan data ke state form
                form.value = { ...rowData }

                userModalAction.value = "update";
                userModalTitle.value = "Edit User";

                // fetchCompanies();

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('userModal')
                const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                modal.show()
            }
    })

    $(tableRef.value).on(
    'click.dt-custom',
    '.btn-delete', 
        function () {
            const id = $(this).data('id')
            handleDelete(id)
        })
}

onMounted(() => {
    // dtInterval = setInterval(() => {
    // 	if (window.$ && window.$.fn && window.$.fn.DataTable) {
    // 		clearInterval(dtInterval)

    // 		nextTick(() => {
    // 			
    // 		})
    // 	}
    // }, 100)

    initTable();
})

onBeforeUnmount(() => {
    // if (dtInterval) clearInterval(dtInterval)
    if (dataTableInstance) {
        if (tableRef.value) {
            $(tableRef.value).off('.dt-custom')
        }

        dataTableInstance.destroy()
        dataTableInstance = null
    }
})

const resetForm = () => {
    // Reset form
    form.value.name = ''
    form.value.username = ''
    form.value.email = ''
    form.value.password = ''
}

const createBtn = () => {
    userModalAction.value = "create";
    userModalTitle.value = "Create User";

    resetForm();

    // Pastikan window.bootstrap ada sebelum menggunakannya
    if (typeof window !== 'undefined' && window.bootstrap) {
        const modalEl = document.getElementById('userModal')
        if (modalEl) {
            // fetchCompanies();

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

const handleFormSubmit = async () => {
    isLoading.value = true

    const sessionValue = useCookie('session').value || localStorage.getItem('session')

    try {
        const response = await $fetch(`${config.public.apiBase}/user`, {
            method: 'POST',
            body: {
                action: userModalAction.value,
                session: sessionValue,
                data: form.value
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetForm();

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('userModal')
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
        }else{
			Swal.fire({
				icon: 'error',
				title: 'Error',
				text: response.message || 'Failed to fetch or execute the request.'
			})
		}
    } catch (error) {
        Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: error.data?.message || error.message || 'Error while process data.'
        })
    } finally {
        isLoading.value = false
    }
}

const handleDelete = async (id) => {
    const result = await Swal.fire({
        title: 'Apakah kamu yakin?',
        text: "Data ini akan dihapus permanen!",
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
                const sessionValue = useCookie('session').value || localStorage.getItem('session') || ''

                const payload = {
                    action: 'delete',
                    session: sessionValue,
                    id: id
                }

                const response = await $fetch(`${config.public.apiBase}/user`, {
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
                text: 'Data berhasil dihapus.',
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
                            <button type="button" @click="createBtn" class="btn btn-sm btn-primary">
                                <i class="mdi mdi-plus"></i>
                            </button>
                        </div>
                        <h4 class="page-title">User</h4>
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
                                <th>Name</th>
                                <th>Username</th>
                                <th>Email</th>
                                <th>Session</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                    </table>
                </div>
            </div>
        </div>

        <Modal modalId="userModal" :modalTitle="userModalTitle" formId="frmUser"
            :isLoading="isLoading">
            <form id="frmUser" @submit.prevent="handleFormSubmit">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Name</label>
                        <input v-model="form.name" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Username</label>
                        <input v-model="form.username" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Email</label>
                        <input v-model="form.email" type="email" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Password</label>
                        <input v-model="form.password" type="password" class="form-control" />
                    </div>
                </div>
            </form>
        </Modal>
    </div>
</template>