<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const { monthYearFormat } = useDateFormat()

const tableRef = ref(null)
let dataTableInstance = null
let dtInterval = null

const companyOptions = ref([]);
const fetchCompanies = async () => {
    try {
        const response = await $fetch(`${config.public.apiBase}/company`)
        console.log(response);

        const rawData = response.data || response
        companyOptions.value = rawData.map(item => ({
            id: item.id,
            text: item.name
        }))
    } catch (error) {
        console.error('Gagal memuat kategori:', error)
    }
}

const employmentTypeOptions = ref([
    {id: 'Full-time', text: 'Full-time (Penuh Waktu)'},
    {id: 'Part-time', text: 'Part-time (Paruh waktu)'},
    {id: 'Contract', text: 'Contract (Kontrak)'},
    {id: 'Freelance', text: 'Freelance (Pekerja Lepas)'},
    {id: 'Internship', text: 'Internship (Magang)'},
    {id: 'Apprenticeship', text: 'Apprenticeship (Program pemagangan)'},
    {id: 'Temporary', text: 'Temporary (Pekerjaan sementara)'},
    {id: 'Casual', text: 'Casual (Pekerjaan berdasarkan kebutuhan)'},
    {id: 'Self-employed', text: 'Self-employed (Bekerja mandiri)'},
    {id: 'Seasonal', text: 'Seasonal (Pekerjaan musiman)'},
    {id: 'Volunteer', text: 'Volunteer (Sukarelawan)'},
]);

const config = useRuntimeConfig()

const workExperienceModalTitle = ref("Create Work Experience");
const workExperienceModalAction = ref("create");

const form = ref({
    id: '',
    company_id: '',
    position: '',
    employment_type: '',
    location: '',
    start_date: '',
    end_date: '',
    is_current: 0,
    description: ''
});

const initTable = async () => {
    await nextTick()

    // 1. Hancurkan instance lama dulu kalau ada, supaya gak numpuk/bug
    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')

        // Jangan gunakan destroy(true)
        $(tableRef.value).DataTable().destroy()
    }

    // 2. Buat instance baru
    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        // destroy: true,
        serverSide: true,
        processing: true,

        // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
        ajax: {
            url: `${config.public.apiBase}/work-experience`,
            type: 'GET',
            cache: true,
            // headers: {
            //     'Authorization': `Bearer ${localStorage.getItem('token')}` 
            // },
            data: function (d) {
                return {
                    // draw: d.draw,
                    page: Math.floor(d.start / d.length) + 1,
                    per_page: d.length
                };
            },
            dataSrc: function (json) {
                json.recordsTotal = json.meta?.total ?? 0;
                json.recordsFiltered = json.meta?.total ?? 0;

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
                className: 'text-center',
                render: function (data, type, row, meta) {
                    return meta.row + meta.settings._iDisplayStart + 1;
                }
            },
            { data: 'company.name' },
            { data: 'position' },
            { data: 'employment_type' },
            { data: 'location' },
            { 
                data: 'start_date',
                render: (data, type, row) => monthYearFormat(data)
            },
            { 
                data: 'end_date',
                render: (data, type, row) => monthYearFormat(data)
            },
            { 
                data: 'is_current',
                className: 'text-center align-middle',
				render: function (data, type, row) {
                    const color = (data == '0') ? 'danger' : 'green';
                    const icon = (data == '0') ? 'times' : 'check';
                    return `<i class="uil-${icon} text-${color}"></i>`
                }
            },
            { 
                data: 'description',
                render: (data, type, row) => data || '-'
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

                workExperienceModalAction.value = "update";
                workExperienceModalTitle.value = "Edit Work Experience";
                form.value.start_date = monthYearFormat(form.value.start_date);
                form.value.end_date = monthYearFormat(form.value.end_date);

                fetchCompanies();

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('workExperienceModal')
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
    form.value.company_id = ''
    form.value.position = ''
    form.value.employment_type = ''
    form.value.location = ''
    form.value.start_date = ''
    form.value.end_date = ''
    form.value.is_current = 0
    form.value.description = ''
}

const createBtn = () => {
    workExperienceModalAction.value = "create";
    workExperienceModalTitle.value = "Create Work Experience";

    resetForm();

    // Pastikan window.bootstrap ada sebelum menggunakannya
    if (typeof window !== 'undefined' && window.bootstrap) {
        const modalEl = document.getElementById('workExperienceModal')
        if (modalEl) {
            fetchCompanies();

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
        const response = await $fetch(`${config.public.apiBase}/work-experience`, {
            method: 'POST',
            body: {
                action: workExperienceModalAction.value,
                session: sessionValue,
                data: form.value
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetForm();

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('workExperienceModal')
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

                const response = await $fetch(`${config.public.apiBase}/work-experience`, {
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
                        <h4 class="page-title">Work Experience</h4>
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
                                <th>Company</th>
                                <th>Position</th>
                                <th>Employment Type</th>
                                <th>Location</th>
                                <th>Start Date</th>
                                <th>End Date</th>
                                <th>Current Work</th>
                                <th>Description</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                    </table>
                </div>
            </div>
        </div>

        <Modal modalId="workExperienceModal" :modalTitle="workExperienceModalTitle" formId="frmWorkExperience"
            :isLoading="isLoading">
            <form id="frmWorkExperience" @submit.prevent="handleFormSubmit">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Company</label>
                        <Select2 v-model="form.company_id" :options="companyOptions" placeholder="Select company"
                            dropdownParent="#workExperienceModal" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Position</label>
                        <input v-model="form.position" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Employment Type</label>
                        <Select2 v-model="form.employment_type" :options="employmentTypeOptions" placeholder="Select employment type"
                            dropdownParent="#workExperienceModal" />
                    </div>
                    <!-- <div class="mb-3">
                        <label class="form-label">Employment Type</label>
                        <input v-model="form.employment_type" type="text" class="form-control" required />
                    </div> -->
                    <div class="mb-3">
                        <label class="form-label">Location</label>
                        <input v-model="form.location" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Start Date</label>
                        <input v-model="form.start_date" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">End Date</label>
                        <input v-model="form.end_date" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Description</label>
                        <input v-model="form.description" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <div class="form-check form-switch mb-3">
                            <input v-model="form.is_current" class="form-check-input" type="checkbox"
                                id="isCurrentSwitch" :true-value="1" :false-value="0">
                            <label class="form-check-label" for="isCurrentSwitch">Current Work</label>
                        </div>
                    </div>
                </div>
            </form>
        </Modal>
    </div>
</template>