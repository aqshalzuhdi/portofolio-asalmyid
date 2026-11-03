<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const { fullDateTimeFormat } = useDateFormat()
const { employmentTypeOptions } = useEmploymentTypeData()
const {
    currencyFormat,
    currencyRawValue: salaryValue,
    currencyDisplayValue: salaryDisplay,
    currencyHandleInput: salaryHandleInput,
    currencySetValue: salarySetValue,
} = useCurrencyFormat()
const { jobApplicationStatusOptions, jobApplicationStatusToHtml } = useJobApplicationStatus()

const tableRef = ref(null)
let dataTableInstance = null
let dtInterval = null

const companyOptions = ref([]);
const companyLoadingOption = ref(true);
const companyErrorOption = ref('')

const fetchCompanies = async () => {
    companyLoadingOption.value = true;
    companyErrorOption.value = '';

    try {
        const response = await $fetch(`${config.public.apiBase}/company`)
        if(config.public.appEnv != 'production') console.log(response);

        const rawData = response.data || response
        companyOptions.value = rawData.map(item => ({
            id: item.id,
            text: item.name
        }))
    } catch (error) {
        console.error('Gagal memuat kategori:', error)
        companyErrorOption.value = error.message || 'Terjadi kesalahan saat memuat data.'
    } finally {
        companyLoadingOption.value = false;
    }
}

const config = useRuntimeConfig()

const jobApplicationModalTitle = ref("Create Job Application");
const jobApplicationModalAction = ref("create");

const jobApplicationActivityModalTitle = ref("Create Job Application Activity");
const jobApplicationActivityModalAction = ref("create");

const form = ref({
    id: '',
    job_identity: '',
    company_id: '',
    position: '',
    job_type: '',
    location: '',
    source: '',
    apply_in: '',
    applied_at: null,
    salary: '',
    notes: '',
});

const formActivity = ref({
    id: '',
    job_application_id: 0,
    activity_type: 'JOB_UPDATED',
    activity_date: new Date(),
    notes: '',
    status: 1,
})

const initTable = async () => {
    await nextTick()

    // 1. Hancurkan instance lama dulu kalau ada, supaya gak numpuk/bug
    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('click', '.btn-activity')
        $(tableRef.value).off('click', '.btn-history')
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')

        // Jangan gunakan destroy(true)
        $(tableRef.value).off('.dt-custom');
        $(tableRef.value).DataTable().destroy()
    }

    const sessionValue = useCookie('session').value || ''

    // 2. Buat instance baru
    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        // destroy: true,
        serverSide: true,
        processing: true,

        // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
        ajax: {
            url: `${config.public.apiBase}/job-application`,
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
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center',
                render: function (data, type, row, meta) {
                    return meta.row + meta.settings._iDisplayStart + 1;
                }
            },
            {
                data: 'job_identity',
                name: 'job_identity',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: function (data, type, row) {
                    const cvURL = row.cv_url ?? '';

                    return cvURL
                        ? `<a href="${cvURL}" target="_blank" rel="noopener noreferrer">${data} <i class="uil-file-check-alt"></i></a>`
                        : data;
                }
            },
            {
                data: 'company.name',
                name: 'company.name',
                searchable: true,
                orderable: false,
                defaultContent: '-'
            },
            {
                data: 'position',
                name: 'position',
                searchable: true,
                orderable: true,
                defaultContent: '-'
            },
            {
                data: 'job_type',
                name: 'job_type',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: (data, type, row) => (!data) ? '-' : data,
            },
            {
                data: 'salary',
                name: 'salary',
                searchable: true,
                orderable: true,
                render: (data) => currencyFormat(data)
            },
            {
                data: 'location',
                name: 'location',
                searchable: true,
                orderable: true
            },
            {
                data: 'applied_at',
                name: 'applied_at',
                searchable: true,
                orderable: true,
                render: (data) => fullDateTimeFormat(data)
            },
            {
                data: 'job_application_activities',
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: (data, type, row) => {
                    const latestActivity = row.job_application_activities?.[0];

                    return latestActivity
                        ? jobApplicationStatusToHtml(latestActivity.status)
                        : '-';
                }
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                render: function (data, type, row) {
                    const latestActivity = row.job_application_activities?.[0];

                    return latestActivity
                        ? fullDateTimeFormat(latestActivity.updated_at)
                        : '-';
                }
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center align-middle',
                render: function (data, type, row) {
                    return `
                        <button type="button" class="btn btn-sm btn-success btn-activity me-1"
                            data-job-application-id="${row.id}"
                            data-job-application-activity-status-latest="${row.job_application_activities?.[0]?.status ?? 1}">
                            <i class="uil-history"></i>
                        </button>
                        <button type="button" class="btn btn-sm btn-info btn-history me-1"
                            data-job-application-id="${row.id}">
                            <i class="uil-graph-bar"></i>
                        </button>
                        <button type="button" class="btn btn-sm btn-primary btn-edit me-1"
                            data-id="${row.id}">
                            <i class="mdi mdi-square-edit-outline"></i>
                        </button>
                        <button type="button" class="btn btn-sm btn-danger btn-delete"
                            data-id="${row.id}">
                            <i class="mdi mdi-trash-can-outline"></i>
                        </button>
                    `;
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
                if (config.public.appEnv != 'production') console.log(form.value)

                jobApplicationModalAction.value = "update";
                jobApplicationModalTitle.value = "Edit Job Application";
                // form.value.applied_at = form.value.applied_at;
                salarySetValue(rowData.salary)

                fetchCompanies();

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('jobApplicationModal')
                const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                modal.show()
            }
        })

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-activity',
        function () {
            const jobApplicationId = $(this).data('job-application-id')
            const jobApplicationActivityStatusLatest = $(this).data('job-application-activity-status-latest');

            // Ambil data baris tersebut dari instance DataTables
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationId)

            if (rowData) {
                resetForm();

                formActivity.value.job_application_id = jobApplicationId;
                formActivity.value.status = jobApplicationActivityStatusLatest ?? 1;
                if (config.public.appEnv != 'production') console.log(formActivity.value)

                jobApplicationActivityModalAction.value = "create";
                jobApplicationActivityModalTitle.value = "Create Job Application Activity";

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('jobApplicationActivityModal')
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
    form.value.id = '';
    form.value.job_identity = '';
    form.value.company_id = '';
    form.value.position = '';
    form.value.job_type = '';
    form.value.location = '';
    form.value.source = '';
    form.value.apply_in = '';
    form.value.applied_at = null;
    form.value.salary = '';
    form.value.notes = '';

    formActivity.value.id = '';
    formActivity.value.job_application_id = 0;
    formActivity.value.activity_type = 'JOB_UPDATED';
    formActivity.value.notes = '';
    formActivity.value.activity_date = new Date();
    formActivity.value.status = 1;

    salarySetValue(0);
}

const generateIdentity = () => {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    const random = new Uint8Array(4)

    crypto.getRandomValues(random)

    return Array.from(random, value =>
        chars[value % chars.length]
    ).join('')
}

const createBtn = () => {
    jobApplicationModalAction.value = "create";
    jobApplicationModalTitle.value = "Create Job Application";

    resetForm();

    form.value.job_identity = generateIdentity()

    // Pastikan window.bootstrap ada sebelum menggunakannya
    if (typeof window !== 'undefined' && window.bootstrap) {
        const modalEl = document.getElementById('jobApplicationModal')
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

    const sessionValue = useCookie('session').value || ''
    const action = jobApplicationModalAction.value;

    const companyIdSelected = form.value.company_id;
    const companyOptionSelected = companyOptions.value.find(item => item.id == companyIdSelected);
    const companyTextSelected = companyOptionSelected ? companyOptionSelected.text : '';

    try {
        const response = await $fetch(`${config.public.apiBase}/job-application`, {
            method: 'POST',
            body: {
                action: action,
                session: sessionValue,
                data: {
                    ...form.value,
                    company_name: companyTextSelected,
                    salary: salaryValue.value
                        ? Number(salaryValue.value)
                        : null
                }
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetForm();

            if (response.data?.id && action == 'create') {
                formActivity.value.job_application_id = response.data.id;
                formActivity.value.notes = 'First activity';
                formActivity.value.activity_date = new Date();
                formActivity.value.activity_type = 'JOB_CREATED';
                formActivity.value.status = 1;

                activityHandleFormSubmit(false);
            }

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('jobApplicationModal')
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
        Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: error.data?.message || error.message || 'Error while process data.'
        })
    } finally {
        isLoading.value = false
    }
}

const activityHandleFormSubmit = async (showMsgBox = true) => {
    isLoading.value = true

    const sessionValue = useCookie('session').value || ''

    try {
        const response = await $fetch(`${config.public.apiBase}/job-application/activity`, {
            method: 'POST',
            body: {
                action: jobApplicationActivityModalAction.value,
                session: sessionValue,
                data: formActivity.value
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetForm();

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('jobApplicationActivityModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance && showMsgBox) modalInstance.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (dataTableInstance && showMsgBox) {
                dataTableInstance.ajax.reload(null, false) // false menjaga posisi pagination tetap di halaman saat ini
            }

            if (showMsgBox) Swal.fire({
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
                const sessionValue = useCookie('session').value || ''

                const payload = {
                    action: 'delete',
                    session: sessionValue,
                    id: id
                }

                const response = await $fetch(`${config.public.apiBase}/job-application`, {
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
                        <h4 class="page-title">Job Application</h4>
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
                                <th>Job Identity</th>
                                <th>Company Name</th>
                                <th>Position</th>
                                <th>Job Type</th>
                                <th>Salary</th>
                                <th>Location</th>
                                <th>Applied At</th>
                                <th>Status</th>
                                <th>Latest Activity</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                    </table>
                </div>
            </div>
        </div>

        <Modal modalId="jobApplicationModal" :modalTitle="jobApplicationModalTitle" formId="frmJobApplication"
            :isLoading="isLoading">
            <form id="frmJobApplication" @submit.prevent="handleFormSubmit">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Company</label>
                        <Select2 v-model="form.company_id"
                            :loading="companyLoadingOption"
                            :options="companyOptions"
                            :error="companyErrorOption"
                            placeholder="Select company"
                            dropdownParent="#jobApplicationModal" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Position</label>
                        <input v-model="form.position" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Job Type</label>
                        <Select2 v-model="form.job_type" :options="employmentTypeOptions" placeholder="Select job type"
                            dropdownParent="#jobApplicationModal" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Salary</label>
                        <input :value="salaryDisplay" @input="salaryHandleInput" type="text" inputmode="numeric"
                            class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Location</label>
                        <input v-model="form.location" type="text" class="form-control" required />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Source</label>
                        <input v-model="form.source" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Apply In</label>
                        <input v-model="form.apply_in" type="text" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Applied At</label>
                        <DateTimePicker v-model="form.applied_at" placeholder="Select application date" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Notes</label>
                        <input v-model="form.notes" type="text" class="form-control" />
                    </div>
                </div>
            </form>
        </Modal>

        <Modal modalId="jobApplicationActivityModal" :modalTitle="jobApplicationActivityModalTitle"
            formId="frmJobApplicationActivity" :isLoading="isLoading">
            <form id="frmJobApplicationActivity" @submit.prevent="activityHandleFormSubmit">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Activity Date</label>
                        <DateTimePicker v-model="formActivity.activity_date" placeholder="Select activity date" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Status</label>
                        <Select2 v-model="formActivity.status" :options="jobApplicationStatusOptions"
                            placeholder="Select status" dropdownParent="#frmJobApplicationActivity" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Note</label>
                        <input v-model="formActivity.notes" type="text" class="form-control" />
                    </div>
                </div>
            </form>
        </Modal>
    </div>
</template>