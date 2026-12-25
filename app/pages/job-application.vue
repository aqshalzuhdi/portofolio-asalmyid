<script setup>
definePageMeta({
    middleware: ['auth']
})

import { ref, onMounted, onBeforeUnmount, nextTick } from 'vue'
import Swal from 'sweetalert2'

const config = useRuntimeConfig()

const apiFetch = useApiFetch();
const { touchSession, clearSessionAndRedirect } = useAuth();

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

const { jobApplicationSectionTypeOptions, jobApplicationSectionTitleSuggestions, jobApplicationSectionItemTypeOptions } = useJobApplicationSectionTypeData();

const isLoading = ref(false);

const careerOpsModalOpen = ref(false);
const careerOpsJobAppId = ref(null);
const careerOpsCompanyName = ref('');
const careerOpsPositionTitle = ref('');

const historyModalOpen = ref(false);
const historyJobAppId = ref(null);

const gateFilter = ref('');
const gateFilterOptions = [
    { value: '', label: 'All' },
    { value: '16', label: 'Job Discovered' },
    { value: '1', label: 'Applied' },
    { value: '17', label: 'Skipped' },
    { value: '2', label: 'Under Review (HR)' },
];

const escapeHtml = (value) => String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');

const safeExternalUrl = (raw) => {
    const trimmed = String(raw ?? '').trim();
    if (!trimmed) return '';
    try {
        const parsed = new URL(trimmed);
        return (parsed.protocol === 'https:' || parsed.protocol === 'http:') ? parsed.href : '';
    } catch {
        return '';
    }
};

const getLatestActivityStatusId = (row) => {
    const raw = row?.job_application_activities?.[0]?.status;
    if (raw === undefined || raw === null || raw === '') return null;
    const parsed = Number(raw);
    return Number.isNaN(parsed) ? null : parsed;
};

const renderGateBadge = (row) => {
    const statusId = getLatestActivityStatusId(row);
    const parts = [];
    if (statusId === 16) {
        parts.push('<span class="badge" style="border-radius:4px;font-size:10px;font-weight:600;background:#FEF3C7;color:#92400E;border:1px solid #FCD34D;">JOB DISCOVERED</span>');
    } else if (statusId === 17) {
        parts.push('<span class="badge" style="border-radius:4px;font-size:10px;font-weight:600;background:#F4F4F5;color:#52525B;border:1px solid #E4E4E7;">SKIPPED</span>');
    } else if (statusId === 2) {
        parts.push('<span class="badge" style="border-radius:4px;font-size:10px;font-weight:600;background:#F5F3FF;color:#5B21B6;border:1px solid #DDD6FE;">UNDER REVIEW</span>');
    } else if (statusId === 1) {
        parts.push('<span class="badge" style="border-radius:4px;font-size:10px;font-weight:600;background:#F0FDFA;color:#0F766E;border:1px solid #99F6E4;">APPLIED</span>');
    } else if (statusId === 10) {
        parts.push('<span class="badge" style="border-radius:4px;font-size:10px;font-weight:600;background:#F4F4F5;color:#52525B;border:1px solid #E4E4E7;">WITHDRAWN</span>');
    } else if (statusId === 0) {
        parts.push('<span class="badge" style="border-radius:4px;font-size:10px;font-weight:600;background:#FFF1F2;color:#9F1239;border:1px solid #FECDD3;">REJECTED</span>');
    }
    const score = String(row?.gate_score ?? '').trim();
    if (score) {
        parts.push(`<span class="badge" style="border-radius:4px;font-size:10px;background:#FAFAFA;color:#18181B;border:1px solid #E4E4E7;">Score: ${escapeHtml(score)}</span>`);
    }
    const portal = String(row?.source_portal_key ?? '').trim();
    if (portal) {
        parts.push(`<span class="badge" style="border-radius:4px;font-size:10px;background:#FAFAFA;color:#52525B;border:1px solid #E4E4E7;">${escapeHtml(portal)}</span>`);
    }
    const safeUrl = safeExternalUrl(row?.source_apply_url);
    if (safeUrl) {
        parts.push(`<a href="${escapeHtml(safeUrl)}" target="_blank" rel="noopener noreferrer" class="badge text-decoration-none" style="border-radius:4px;font-size:10px;background:#FFFFFF;color:#0F766E;border:1px solid #99F6E4;">Apply Link</a>`);
    }
    if (!parts.length) return '';
    return `<div class="d-flex flex-wrap gap-1 mt-1">${parts.join('')}</div>`;
};

const setGateFilter = (value) => {
    if (gateFilter.value === value) return;
    gateFilter.value = value;
    if (dataTableInstance) {
        dataTableInstance.ajax.reload(null, true);
    }
};

const tableRef = ref(null)
let dataTableInstance = null

const jobApplicationSectionTableRef = ref(null)
let jobApplicationSectionDataTableInstance = null

const jobApplicationSectionItemTableRef = ref(null)
let jobApplicationSectionItemDataTableInstance = null

const companyOptions = ref([]);
const companyLoadingOption = ref(true);
const companyErrorOption = ref('')

const fetchCompanies = async () => {
    companyLoadingOption.value = true;
    companyErrorOption.value = '';

    try {
        const response = await apiFetch(`/company`)
        if (config.public.appEnv != 'production') console.log(response);

        const rawData = response.data || response
        companyOptions.value = rawData.map(item => ({
            id: item.id,
            text: item.name
        }))
    } catch (error) {
        if (isUnauthorizedError(error)) return;

        console.error('Gagal memuat kategori:', error)
        companyErrorOption.value = error.message || 'Terjadi kesalahan saat memuat data.'
    } finally {
        companyLoadingOption.value = false;
    }
}

const jobApplicationModalTitle = ref("Create Job Application");
const jobApplicationModalAction = ref("create");

const jobApplicationActivityModalTitle = ref("Create Job Application Activity");
const jobApplicationActivityModalAction = ref("create");

const jobApplicationSectionTableModalTitle = ref("Job Application Section");

const jobApplicationSectionFormModalTitle = ref("Create Job Application Section");
const jobApplicationSectionFormModalAction = ref("create");

const jobApplicationSectionItemTableModalTitle = ref("Job Application Section Item");

const jobApplicationSectionItemFormModalTitle = ref("Create Job Application Section Item")
const jobApplicationSectionItemFormModalAction = ref("create");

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

const formSection = ref({
    id: '',
    job_application_id: 0,
    section_type: 'TEXT',
    title: '',
    visibility: 1,
    display_order: 1,
});

const formSectionItem = ref({
    id: '',
    job_application_section_id: 0,
    item_type: 'PARAGRAPH',
    content: '',
    display_order: 1,
});

const sectionModalNavigation = ref(false);
const sectionItemModalNavigation = ref(false);

const initTable = async () => {
    await nextTick()

    // 1. Hancurkan instance lama dulu kalau ada, supaya gak numpuk/bug
    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('click', '.btn-section')
        $(tableRef.value).off('click', '.btn-career-ops')
        $(tableRef.value).off('click', '.btn-activity')
        $(tableRef.value).off('click', '.btn-history')
        $(tableRef.value).off('click', '.btn-mark-applied')
        $(tableRef.value).off('click', '.btn-mark-skipped')
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')

        // Jangan gunakan destroy(true)
        $(tableRef.value).off('.dt-custom');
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
            url: `/api/job-application`,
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

                const params = {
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
                if (gateFilter.value) {
                    params.filter = { activity_status: gateFilter.value };
                }
                return params;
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
                    const activityHtml = latestActivity
                        ? jobApplicationStatusToHtml(latestActivity.status)
                        : '-';
                    const gateHtml = renderGateBadge(row);

                    return gateHtml ? `<div>${activityHtml}${gateHtml}</div>` : activityHtml;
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
                    const latestActivityStatus = getLatestActivityStatusId(row);
                    const gateButtons = latestActivityStatus === 16
                        ? `
                        <button type="button" title="Mark as Applied" class="btn btn-sm btn-outline-success btn-mark-applied me-1"
                            data-id="${row.id}">
                            <i class="mdi mdi-check"></i>
                        </button>
                        <button type="button" title="Skip Job" class="btn btn-sm btn-outline-secondary btn-mark-skipped me-1"
                            data-id="${row.id}">
                            <i class="mdi mdi-close"></i>
                        </button>`
                        : '';
                    return `${gateButtons}
                        <button type="button" title="Career-Ops (Application Kit / Tailored CV / Cover Letter)" class="btn btn-sm btn-dark btn-career-ops me-1"
                            data-id="${row.id}">
                            <i class="uil-file-edit-alt"></i>
                        </button>
                        <button type="button" title="Job Application Description Section" class="btn btn-sm btn-secondary btn-section me-1"
                            data-id="${row.id}">
                            <i class="uil-layer-group"></i>
                        </button>
                        <button type="button" title="Job Application Status" class="btn btn-sm btn-success btn-activity me-1"
                            data-job-application-id="${row.id}"
                            data-job-application-activity-status-latest="${row.job_application_activities?.[0]?.status ?? 1}">
                            <i class="uil-history"></i>
                        </button>
                        <button type="button" title="Job Application Detail & Activity History" class="btn btn-sm btn-info btn-history me-1"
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
            $(tableRef.value).find('.dataTables_paginate > .pagination').addClass('pagination-rounded')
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
        '.btn-history',
        function () {
            const jobApplicationId = $(this).data('job-application-id');
            if (jobApplicationId) {
                historyJobAppId.value = Number(jobApplicationId);
                historyModalOpen.value = true;
            }
        }
    );

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-career-ops',
        function () {
            const id = $(this).data('id');
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id);
            if (rowData) {
                careerOpsJobAppId.value = Number(rowData.id);
                careerOpsCompanyName.value = rowData.company?.name || '';
                careerOpsPositionTitle.value = rowData.position || '';
                careerOpsModalOpen.value = true;
            }
        }
    );

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-activity',
        function () {
            const jobApplicationId = $(this).data('job-application-id')
            const jobApplicationActivityStatusLatest = $(this).data('job-application-activity-status-latest');

            // Ambil data baris tersebut dari instance DataTables
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationId)

            if (rowData) {
                resetFormActivity();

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
        '.btn-section',
        function () {
            const jobApplicationId = $(this).data('id')

            // Ambil data baris tersebut dari instance DataTables
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationId)

            if (rowData) {
                resetFormSection();

                formSection.value.job_application_id = jobApplicationId;
                if (config.public.appEnv != 'production') console.log(formSection.value)

                jobApplicationSectionTableModalTitle.value = "Job Application Section";

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('jobApplicationSectionTableModal')
                const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                modal.show()

                jobApplicationSectionInitTable();

                sectionModalNavigation.value = true;
                sectionItemModalNavigation.value = false;
            }
        })

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-mark-applied',
        function () {
            const id = $(this).data('id')
            handleGateTransition(id, 'APPLIED')
        })

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-mark-skipped',
        function () {
            const id = $(this).data('id')
            handleGateTransition(id, 'SKIPPED')
        })

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-delete',
        function () {
            const id = $(this).data('id')
            handleDelete(id)
        })
}

const jobApplicationSectionInitTable = async () => {
    if ($.fn.DataTable.isDataTable(jobApplicationSectionTableRef.value)) {
        $(jobApplicationSectionTableRef.value).off('click', '.btn-section-item')
        $(jobApplicationSectionTableRef.value).off('click', '.btn-edit')
        $(jobApplicationSectionTableRef.value).off('click', '.btn-delete')

        $(jobApplicationSectionTableRef.value).off('.dt-custom');
        $(jobApplicationSectionTableRef.value).DataTable().destroy();
        $(jobApplicationSectionTableRef.value).find('tbody').empty();
    }

    const jobApplicationId = formSection.value?.job_application_id ?? 0;

    // 2. Buat instance baru
    jobApplicationSectionDataTableInstance = $(jobApplicationSectionTableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        // destroy: true,
        serverSide: true,
        processing: true,

        // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
        ajax: {
            url: `/api/job-application/section`,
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
                    filter: {
                        job_application_id: jobApplicationId,
                    },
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

                if (config.public.appEnv != 'production') {
                    console.error('Gagal memuat DataTables AJAX:', error, code, xhr.responseText);
                }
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
                data: 'section_type',
                name: 'section_type',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: function (data, type, row) {
                    return data;
                }
            },
            {
                data: 'display_order',
                name: 'display_order',
                searchable: false,
                orderable: true,
                className: 'text-center',
                defaultContent: '0'
            },
            {
                data: 'title',
                name: 'title',
                searchable: true,
                orderable: false,
                defaultContent: '-'
            },
            {
                data: 'visibility',
                name: 'visibility',
                searchable: false,
                orderable: true,
                defaultContent: '-',
                render: function (data, type, row) {
                    let text = 'NOT_DEFINITION';
                    let color = 'bg-danger';

                    if (data == 1) {
                        text = 'SHOW';
                        color = 'bg-success';
                    } else {
                        text = 'HIDE';
                        color = 'bg-secondary';
                    }

                    return `<span class="badge ${color} rounded-pill text-center">${text}</span>`;
                },
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center align-middle',
                render: function (data, type, row) {
                    return `
                        <button type="button" title="Job Application Description Section Item"
                            class="btn btn-sm btn-info btn-section-item me-1"
                            data-job-application-id="${row.job_application_id}"
                            data-job-application-section-id="${row.id}">
                            <i class="uil-list-ul"></i>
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
            "<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6 d-flex justify-content-md-end align-items-center gap-2'f<'btn-action'>>>" +
            "<'row'<'col-sm-12 table-responsive'tr>>" +
            "<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
        language: {
            paginate: {
                previous: "<i class='mdi mdi-chevron-left'>",
                next: "<i class='mdi mdi-chevron-right'>"
            }
        },
        drawCallback: function () {
            $(jobApplicationSectionTableRef.value).find('.dataTables_paginate > .pagination')
                .addClass('pagination-rounded')
        }
    })

    $(jobApplicationSectionDataTableInstance.table().container())
        .find('.btn-action')
        .html(`
            <button type="button" class="btn btn-primary btn-sm">
                <i class="uil uil-plus"></i>
            </button>
        `)
        .find('button')
        .on('click', function () {
            const lastDisplayOrder = jobApplicationSectionDataTableInstance
                .rows()
                .data()
                .toArray()
                .reduce((max, item) =>
                    !max || Number(item.display_order) > Number(max.display_order)
                        ? item
                        : max,
                    null
                )?.display_order ?? 0;

            formSection.value.display_order = Number(lastDisplayOrder) + 1;
            jobApplicationSectionCreateBtn();
        });

    $(jobApplicationSectionTableRef.value).on(
        'click.dt-custom',
        '.btn-edit',
        function () {
            const id = $(this).data('id')
            // Ambil data baris tersebut dari instance DataTables
            const rowData = jobApplicationSectionDataTableInstance.rows().data().toArray().find(item => item.id == id)

            if (rowData) {
                resetFormSection();

                formSection.value = { ...rowData }
                formSection.value.job_application_id = jobApplicationId;

                if (config.public.appEnv != 'production') console.log(formSection.value)

                jobApplicationSectionFormModalAction.value = "update";
                jobApplicationSectionFormModalTitle.value = "Edit Job Application Section";

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('jobApplicationSectionFormModal')
                const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                modal.show()

                const jobApplicationSectionTableModalEl = document.getElementById('jobApplicationSectionTableModal');
                const jobApplicationSectionTableModal = window.bootstrap.Modal.getOrCreateInstance(
                    jobApplicationSectionTableModalEl
                );

                modalEl.addEventListener('shown.bs.modal', function () {
                    sectionModalNavigation.value = true;
                    sectionItemModalNavigation.value = false;

                    jobApplicationSectionTableModal.hide();
                });

                modalEl.addEventListener('hidden.bs.modal', function () {
                    if (sectionModalNavigation.value != true) return;

                    jobApplicationSectionTableModalTitle.value = "Job Application Section";
                    jobApplicationSectionTableModal.show();

                    jobApplicationSectionInitTable();

                    sectionModalNavigation.value = false;
                    sectionItemModalNavigation.value = true;
                });
            }
        })

    $(jobApplicationSectionTableRef.value).on(
        'click.dt-custom',
        '.btn-section-item',
        function () {
            const jobApplicationSectionId = $(this).data('job-application-section-id')

            // Ambil data baris tersebut dari instance DataTables
            const rowData = jobApplicationSectionDataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationSectionId)

            if (rowData) {
                resetFormSection();
                resetFormSectionItem();

                formSectionItem.value.job_application_section_id = jobApplicationSectionId;
                if (config.public.appEnv != 'production') console.log(formSectionItem.value)

                formSection.value.job_application_id = jobApplicationId;

                formSection.value.section_type = rowData.section_type;
                formSection.value.title = rowData.title;

                jobApplicationSectionItemTableModalTitle.value = "Job Application Section Item";

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('jobApplicationSectionItemTableModal')
                const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                modal.show();

                jobApplicationSectionItemInitTable();

                const jobApplicationSectionTableModalEl = document.getElementById('jobApplicationSectionTableModal');
                const jobApplicationSectionTableModal = window.bootstrap.Modal.getOrCreateInstance(
                    jobApplicationSectionTableModalEl
                );

                modalEl.addEventListener('shown.bs.modal', function () {
                    sectionModalNavigation.value = true;
                    sectionItemModalNavigation.value = false;

                    if (jobApplicationSectionItemDataTableInstance) {
                        jobApplicationSectionItemDataTableInstance.columns.adjust();
                        jobApplicationSectionItemDataTableInstance.responsive.recalc();
                    }

                    jobApplicationSectionTableModal.hide();
                });

                modalEl.addEventListener('hidden.bs.modal', function () {
                    if (sectionModalNavigation.value != true) return;

                    jobApplicationSectionTableModalTitle.value = "Job Application Section";
                    jobApplicationSectionTableModal.show();

                    jobApplicationSectionInitTable();

                    sectionModalNavigation.value = false;
                    sectionItemModalNavigation.value = true;
                });
            }
        })

    $(jobApplicationSectionTableRef.value).on(
        'click.dt-custom',
        '.btn-delete',
        function () {
            const id = $(this).data('id')
            jobApplicationSectionHandleDelete(id)
        })
}

const jobApplicationSectionItemInitTable = async () => {
    if ($.fn.DataTable.isDataTable(jobApplicationSectionItemTableRef.value)) {
        $(jobApplicationSectionItemTableRef.value).off('click', '.btn-edit')
        $(jobApplicationSectionItemTableRef.value).off('click', '.btn-delete')

        $(jobApplicationSectionItemTableRef.value).off('.dt-custom');
        $(jobApplicationSectionItemTableRef.value).DataTable().destroy();
        $(jobApplicationSectionItemTableRef.value).find('tbody').empty();
    }

    const jobApplicationSectionId = formSectionItem.value?.job_application_section_id ?? 0;

    // 2. Buat instance baru
    jobApplicationSectionItemDataTableInstance = $(jobApplicationSectionItemTableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        // destroy: true,
        serverSide: true,
        processing: true,

        // 2. Tarik data langsung lewat AJAX DataTables (otomatis muncul loading saat fetch)
        ajax: {
            url: `/api/job-application/section/item`,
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
                    filter: {
                        job_application_section_id: jobApplicationSectionId,
                    },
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

                if (config.public.appEnv != 'production') {
                    console.error('Gagal memuat DataTables AJAX:', error, code, xhr.responseText);
                }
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
                data: 'display_order',
                name: 'display_order',
                searchable: false,
                orderable: true,
                className: 'text-center',
                defaultContent: '0'
            },
            {
                data: 'item_type',
                name: 'item_type',
                searchable: true,
                orderable: true,
                defaultContent: '-',
                render: function (data, type, row) {
                    return data;
                }
            },
            {
                data: 'content',
                name: 'content',
                searchable: true,
                orderable: false,
                defaultContent: '-'
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center align-middle',
                render: function (data, type, row) {
                    return `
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
            "<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6 d-flex justify-content-md-end align-items-center gap-2'f<'btn-action'>>>" +
            "<'row'<'col-sm-12 table-responsive'tr>>" +
            "<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
        language: {
            paginate: {
                previous: "<i class='mdi mdi-chevron-left'>",
                next: "<i class='mdi mdi-chevron-right'>"
            }
        },
        drawCallback: function () {
            $(jobApplicationSectionItemTableRef.value).find('.dataTables_paginate > .pagination')
                .addClass('pagination-rounded')
        }
    })

    $(jobApplicationSectionItemDataTableInstance.table().container())
        .find('.btn-action')
        .html(`
            <button type="button" class="btn btn-primary btn-sm">
                <i class="uil uil-plus"></i>
            </button>
        `)
        .find('button')
        .on('click', function () {
            const lastDisplayOrder = jobApplicationSectionItemDataTableInstance
                .rows()
                .data()
                .toArray()
                .reduce((max, item) =>
                    !max || Number(item.display_order) > Number(max.display_order)
                        ? item
                        : max,
                    null
                )?.display_order ?? 0;

            formSectionItem.value.display_order = Number(lastDisplayOrder) + 1;
            jobApplicationSectionItemCreateBtn();
        });

    // Menangkap event klik pada tombol .btn-edit di dalam tabel
    $(jobApplicationSectionItemTableRef.value).on(
        'click.dt-custom',
        '.btn-edit',
        function () {
            const id = $(this).data('id')
            // Ambil data baris tersebut dari instance DataTables
            const rowData = jobApplicationSectionItemDataTableInstance.rows().data().toArray().find(item => item.id == id)

            if (rowData) {
                resetFormSectionItem();

                formSectionItem.value = { ...rowData }

                formSectionItem.value.job_application_section_id = jobApplicationSectionId;
                if (config.public.appEnv != 'production') console.log(formSectionItem.value)

                jobApplicationSectionItemFormModalAction.value = "update";
                jobApplicationSectionItemFormModalTitle.value = "Edit Job Application Section Item";

                // Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
                const modalEl = document.getElementById('jobApplicationSectionItemFormModal')
                const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
                modal.show()

                const jobApplicationSectionItemTableModalEl = document.getElementById('jobApplicationSectionItemTableModal');
                const jobApplicationSectionItemTableModal = window.bootstrap.Modal.getOrCreateInstance(
                    jobApplicationSectionItemTableModalEl
                );

                modalEl.addEventListener('shown.bs.modal', function () {
                    sectionModalNavigation.value = false;
                    sectionItemModalNavigation.value = true;

                    jobApplicationSectionItemTableModal.hide();
                });

                modalEl.addEventListener('hidden.bs.modal', function () {
                    if (sectionItemModalNavigation.value != true) return;

                    jobApplicationSectionItemTableModalTitle.value = "Job Application Section Item";
                    jobApplicationSectionItemTableModal.show();

                    jobApplicationSectionItemInitTable();

                    sectionModalNavigation.value = true;
                    sectionItemModalNavigation.value = false;
                });
            }
        })

    $(jobApplicationSectionItemTableRef.value).on(
        'click.dt-custom',
        '.btn-delete',
        function () {
            const id = $(this).data('id')
            jobApplicationSectionItemHandleDelete(id);
        })
}

onMounted(() => {
    initTable();
})

onBeforeUnmount(() => {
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

    salarySetValue(0);
}

const resetFormActivity = () => {
    formActivity.value.id = '';
    formActivity.value.job_application_id = 0;
    formActivity.value.activity_type = 'JOB_UPDATED';
    formActivity.value.notes = '';
    formActivity.value.activity_date = new Date();
    formActivity.value.status = 1;
}

const resetFormSection = () => {
    formSection.value.id = '';
    // formSection.value.job_application_id = 0;
    formSection.value.section_type = 'TEXT';
    formSection.value.title = '';
    formSection.value.visibility = 1;
    // formSection.value.display_order = 1;
}

const resetFormSectionItem = () => {
    formSectionItem.value.id = '';
    // formSectionItem.value.job_application_section_id = 0;
    formSectionItem.value.item_type = 'PARAGRAPH';
    formSectionItem.value.content = '';
    // formSectionItem.value.display_order = 1;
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

const jobApplicationSectionCreateBtn = () => {
    jobApplicationSectionFormModalAction.value = "create";
    jobApplicationSectionFormModalTitle.value = "Create Job Application Section";

    const jobApplicationId = formSection.value.job_application_id;

    resetFormSection();
    formSection.value.job_application_id = jobApplicationId;

    // Pastikan window.bootstrap ada sebelum menggunakannya
    if (typeof window !== 'undefined' && window.bootstrap) {
        const modalEl = document.getElementById('jobApplicationSectionFormModal')
        if (modalEl) {
            const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
            modal.show()

            const jobApplicationSectionTableModalEl = document.getElementById('jobApplicationSectionTableModal');
            const jobApplicationSectionTableModal = window.bootstrap.Modal.getOrCreateInstance(
                jobApplicationSectionTableModalEl
            );

            modalEl.addEventListener('shown.bs.modal', function () {
                sectionModalNavigation.value = true;
                sectionItemModalNavigation.value = false;

                jobApplicationSectionTableModal.hide();
            });

            modalEl.addEventListener('hidden.bs.modal', function () {
                if (sectionModalNavigation.value != true) return;

                jobApplicationSectionTableModalTitle.value = "Job Application Section";
                jobApplicationSectionTableModal.show();

                jobApplicationSectionInitTable();

                sectionModalNavigation.value = false;
                sectionItemModalNavigation.value = false;
            });
        } else {
            console.error('Elemen modal tidak ditemukan di DOM.')
        }
    } else {
        console.error('Bootstrap JS belum ter-load.')
    }
}

const jobApplicationSectionItemCreateBtn = () => {
    jobApplicationSectionItemFormModalAction.value = "create";
    jobApplicationSectionItemFormModalTitle.value = "Create Job Application Section Item";

    const jobApplicationSectionId = formSectionItem.value?.job_application_section_id ?? 0;
    if (config.public.appEnv != 'production') console.log('jobApplicationSectionId', jobApplicationSectionId);

    resetFormSectionItem();

    formSectionItem.value.job_application_section_id = jobApplicationSectionId;
    if (config.public.appEnv != 'production') console.log('jobApplicationSectionId', jobApplicationSectionId);

    // Pastikan window.bootstrap ada sebelum menggunakannya
    if (typeof window !== 'undefined' && window.bootstrap) {
        const modalEl = document.getElementById('jobApplicationSectionItemFormModal')
        if (modalEl) {
            const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
            modal.show()

            const jobApplicationSectionItemTableModalEl = document.getElementById('jobApplicationSectionItemTableModal');
            const jobApplicationSectionItemTableModal = window.bootstrap.Modal.getOrCreateInstance(
                jobApplicationSectionItemTableModalEl
            );

            modalEl.addEventListener('shown.bs.modal', function () {
                sectionModalNavigation.value = false;
                sectionItemModalNavigation.value = true;

                jobApplicationSectionItemTableModal.hide();
            });

            modalEl.addEventListener('hidden.bs.modal', function () {
                if (sectionItemModalNavigation.value != true) return;

                jobApplicationSectionItemTableModalTitle.value = "Job Application Section Item";
                jobApplicationSectionItemTableModal.show();

                jobApplicationSectionItemInitTable();

                sectionModalNavigation.value = true;
                sectionItemModalNavigation.value = false;
            });
        } else {
            console.error('Elemen modal tidak ditemukan di DOM.')
        }
    } else {
        console.error('Bootstrap JS belum ter-load.')
    }
}

const handleFormSubmit = async () => {
    isLoading.value = true

    const action = jobApplicationModalAction.value;

    try {
        const companyIdSelected = form.value.company_id;
        const companyOptionSelected = companyOptions.value.find(item => item.id == companyIdSelected);
        const companyTextSelected = companyOptionSelected ? companyOptionSelected.text : '';

        const response = await apiFetch(`/job-application`, {
            method: 'POST',
            body: {
                action: action,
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
            if (config.public.appEnv != 'production') console.log('Berhasil disimpan:', response)

            resetFormActivity();

            if (response.data?.id && action == 'create') {
                formActivity.value.job_application_id = response.data.id;
                formActivity.value.notes = 'First activity';
                formActivity.value.activity_date = new Date();
                formActivity.value.activity_type = 'JOB_CREATED';
                formActivity.value.status = 1;

                // activityHandleFormSubmit(false);
            }

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('jobApplicationModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (dataTableInstance) {
                dataTableInstance.ajax.reload(function () {
                    dataTableInstance.columns.adjust();
                    dataTableInstance.responsive.recalc();
                }, false) // false menjaga posisi pagination tetap di halaman saat ini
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
            title: 'Gagal',
            text: error.data?.message || error.message || 'Error while process data.'
        })
    } finally {
        isLoading.value = false
    }
}

const jobApplicationSectionHandleFormSubmit = async () => {
    isLoading.value = true

    const action = jobApplicationSectionFormModalAction.value;

    try {
        const response = await apiFetch(`/job-application/section`, {
            method: 'POST',
            body: {
                action: action,
                data: formSection.value,
            }
        })

        if (response && response.status) {
            if (config.public.appEnv != 'production') console.log('Berhasil disimpan:', response)

            const jobApplicationId = formSection.value.job_application_id;
            resetFormSection();

            formSection.value.job_application_id = jobApplicationId;

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('jobApplicationSectionFormModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (jobApplicationSectionDataTableInstance) {
                jobApplicationSectionDataTableInstance.ajax.reload(function () {
                    jobApplicationSectionDataTableInstance.columns.adjust();
                    jobApplicationSectionDataTableInstance.responsive.recalc();
                }, false) // false menjaga posisi pagination tetap di halaman saat ini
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
            title: 'Gagal',
            text: error.data?.message || error.message || 'Error while process data.'
        })
    } finally {
        isLoading.value = false
    }
}

const jobApplicationSectionItemHandleFormSubmit = async () => {
    isLoading.value = true

    const action = jobApplicationSectionItemFormModalAction.value;

    const jobApplicationSectionId = formSectionItem.value.job_application_section_id;
    if (config.public.appEnv != 'production') console.log('jobApplicationSectionId', jobApplicationSectionId);

    try {
        const response = await apiFetch(`/job-application/section/item`, {
            method: 'POST',
            body: {
                action: action,
                data: formSectionItem.value,
            }
        })

        if (response && response.status) {
            if (config.public.appEnv != 'production') console.log('Berhasil disimpan:', response)

            resetFormSectionItem();
            formSectionItem.value.job_application_section_id = jobApplicationSectionId;

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('jobApplicationSectionItemFormModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (jobApplicationSectionItemDataTableInstance) {
                jobApplicationSectionItemDataTableInstance.ajax.reload(function () {
                    jobApplicationSectionItemDataTableInstance.columns.adjust();
                    jobApplicationSectionItemDataTableInstance.responsive.recalc();
                }, false) // false menjaga posisi pagination tetap di halaman saat ini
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
            title: 'Gagal',
            text: error.data?.message || error.message || 'Error while process data.'
        })
    } finally {
        isLoading.value = false
    }
}

const activityHandleFormSubmit = async (showMsgBox = true) => {
    isLoading.value = true

    try {
        const response = await apiFetch(`/job-application/activity`, {
            method: 'POST',
            body: {
                action: jobApplicationActivityModalAction.value,
                data: formActivity.value
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetFormActivity();

            // Optional: Tutup modal secara otomatis via JS Bootstrap setelah sukses
            const modalEl = document.getElementById('jobApplicationActivityModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance && showMsgBox) modalInstance.hide()

            // 2. Reload data pada DataTable secara otomatis agar data terbaru muncul
            if (dataTableInstance && showMsgBox) {
                dataTableInstance.ajax.reload(function () {
                    dataTableInstance.columns.adjust();
                    dataTableInstance.responsive.recalc();
                }, false) // false menjaga posisi pagination tetap di halaman saat ini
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
        if (isUnauthorizedError(error)) return;

        Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: error.data?.message || error.message || 'Error while process data.'
        })
    } finally {
        isLoading.value = false
    }
}

const handleGateTransition = async (id, nextStatus) => {
    const isApplied = nextStatus === 'APPLIED' || String(nextStatus) === '1';
    const statusPayload = isApplied ? 1 : 17;
    const confirmResult = await Swal.fire({
        title: isApplied ? 'Mark as Applied?' : 'Skip this job?',
        text: isApplied
            ? 'Activity status akan dicatat sebagai Applied (1), tanggal applied_at diisi, dan CV origin PDF akan dibuat jika belum ada.'
            : 'Activity status akan dicatat sebagai Skipped Pre-Apply (17) dan tidak akan masuk daftar review aktif.',
        icon: 'question',
        showCancelButton: true,
        confirmButtonText: isApplied ? 'Mark as Applied' : 'Skip',
        cancelButtonText: 'Cancel',
        confirmButtonColor: isApplied ? '#0F766E' : '#52525B',
        showLoaderOnConfirm: true,
        allowOutsideClick: () => !Swal.isLoading(),
        preConfirm: async () => {
            try {
                const endpoint = isApplied ? `/job-application/${id}/mark-applied` : `/job-application/${id}/skip`;
                const response = await apiFetch(endpoint, {
                    method: 'POST',
                    body: { status: statusPayload },
                });
                if (response?.status === false) {
                    throw new Error(response?.message || 'Gagal memperbarui status activity.');
                }
                return response;
            } catch (error) {
                if (isUnauthorizedError(error)) return false;
                console.error('Gagal memperbarui activity status:', error);
                Swal.showValidationMessage(
                    error?.data?.message || error?.message || 'Terjadi kesalahan saat memperbarui status activity.'
                );
                return false;
            }
        },
    });

    if (!confirmResult.isConfirmed || !confirmResult.value) return;

    Swal.fire({
        icon: 'success',
        title: isApplied ? 'Marked as Applied' : 'Marked as Skipped',
        timer: 1500,
        showConfirmButton: false,
    });
    if (dataTableInstance) {
        dataTableInstance.ajax.reload(null, false);
    }
};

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
                const payload = {
                    action: 'delete',
                    id: id
                }

                const response = await apiFetch(`/job-application`, {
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
            dataTableInstance.ajax.reload(function () {
                dataTableInstance.columns.adjust();
                dataTableInstance.responsive.recalc();
            }, false)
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

const jobApplicationSectionHandleDelete = async (id) => {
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
                const payload = {
                    action: 'delete',
                    id: id
                }

                const response = await apiFetch(`/job-application/section`, {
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

                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        // Mencegah modal tertutup otomatis jika klik di luar
        allowOutsideClick: () => !Swal.isLoading()
    })

    // Jika proses preConfirm berhasil tanpa error
    if (result.isConfirmed) {
        // Reload DataTable agar baris yang dihapus hilang dari tabel
        if (jobApplicationSectionDataTableInstance) {
            jobApplicationSectionDataTableInstance.ajax.reload(function () {
                jobApplicationSectionDataTableInstance.columns.adjust();
                jobApplicationSectionDataTableInstance.responsive.recalc();
            }, false)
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

const jobApplicationSectionItemHandleDelete = async (id) => {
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
                const payload = {
                    action: 'delete',
                    id: id
                }

                const response = await apiFetch(`/job-application/section/item`, {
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

                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        // Mencegah modal tertutup otomatis jika klik di luar
        allowOutsideClick: () => !Swal.isLoading()
    })

    // Jika proses preConfirm berhasil tanpa error
    if (result.isConfirmed) {
        // Reload DataTable agar baris yang dihapus hilang dari tabel
        if (jobApplicationSectionItemDataTableInstance) {
            jobApplicationSectionItemDataTableInstance.ajax.reload(function () {
                jobApplicationSectionItemDataTableInstance.columns.adjust();
                jobApplicationSectionItemDataTableInstance.responsive.recalc();
            }, false)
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
                <div class="card-body pb-0 pt-3">
                    <div class="d-flex flex-wrap align-items-center gap-2 mb-2">
                        <span class="text-muted small fw-semibold me-1">Status:</span>
                        <button
                            v-for="opt in gateFilterOptions"
                            :key="opt.value || 'all'"
                            type="button"
                            class="btn btn-sm"
                            :style="gateFilter === opt.value
                                ? 'background:#18181B;color:#FFFFFF;border:1px solid #18181B;border-radius:6px;'
                                : 'background:#FFFFFF;color:#3F3F46;border:1px solid #E4E4E7;border-radius:6px;'"
                            @click="setGateFilter(opt.value)">
                            {{ opt.label }}
                        </button>
                    </div>
                </div>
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
                        <Select2 v-model="form.company_id" :loading="companyLoadingOption" :options="companyOptions"
                            :error="companyErrorOption" placeholder="Select company"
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

        <Modal modalId="jobApplicationSectionTableModal" :modalTitle="jobApplicationSectionTableModalTitle"
            modalSize="modal-xl" formId="tableJobApplicationSection" :isLoading="isLoading" :saveButton="false">
            <div class="modal-body">
                <table ref="jobApplicationSectionTableRef" class="table table-centered dt-responsive nowrap w-100">
                    <thead class="table-light">
                        <tr>
                            <th>#</th>
                            <th>Section Type</th>
                            <th>Display Order</th>
                            <th>Title</th>
                            <th>Visibility</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody></tbody>
                </table>
            </div>
        </Modal>

        <Modal modalId="jobApplicationSectionFormModal" :modalTitle="jobApplicationSectionFormModalTitle"
            formId="frmJobApplicationSection" :isLoading="isLoading">
            <form id="frmJobApplicationSection" @submit.prevent="jobApplicationSectionHandleFormSubmit">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Section Type</label>
                        <Select2 v-model="formSection.section_type" :options="jobApplicationSectionTypeOptions"
                            placeholder="Select section type" dropdownParent="#jobApplicationSectionFormModal" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Title</label>
                        <input v-model="formSection.title" type="text" class="form-control" list="jobApplicationSectionTitleSuggestions" required />
                        <datalist id="jobApplicationSectionTitleSuggestions">
                            <option v-for="suggestion in jobApplicationSectionTitleSuggestions" :key="suggestion" :value="suggestion" />
                        </datalist>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Display Order</label>
                        <input v-model="formSection.display_order" type="number" class="form-control" />
                    </div>
                    <div class="mb-3">
                        <div class="form-check form-switch mb-3">
                            <input v-model="formSection.visibility" class="form-check-input" type="checkbox"
                                id="visibilitySwitch" :true-value="1" :false-value="0">
                            <label class="form-check-label" for="visibilitySwitch">Visibility</label>
                        </div>
                    </div>
                </div>
            </form>
        </Modal>

        <Modal modalId="jobApplicationSectionItemTableModal" :modalTitle="jobApplicationSectionItemTableModalTitle"
            modalSize="modal-xl" formId="tableJobApplicationSectionItem" :isLoading="isLoading" :saveButton="false">
            <div class="modal-body">
                <div class="row">
                    <div class="col-md-6">
                        <label class="form-label">Section</label>
                        <input v-model="formSection.title" type="text" class="form-control" readonly disabled />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Section Type</label>
                        <input v-model="formSection.section_type" type="text" class="form-control" readonly disabled />
                    </div>
                </div>
                <table ref="jobApplicationSectionItemTableRef" class="table table-centered dt-responsive nowrap w-100">
                    <thead class="table-light">
                        <tr>
                            <th>#</th>
                            <th>Display Order</th>
                            <th>Item Type</th>
                            <th>Content</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody></tbody>
                </table>
            </div>
        </Modal>

        <Modal modalId="jobApplicationSectionItemFormModal" :modalTitle="jobApplicationSectionItemFormModalTitle"
            formId="frmJobApplicationSectionItem" :isLoading="isLoading">
            <form id="frmJobApplicationSectionItem" @submit.prevent="jobApplicationSectionItemHandleFormSubmit">
                <div class="modal-body">
                    <div class="row mb-3">
                        <div class="col-md-6">
                            <label class="form-label">Section</label>
                            <input v-model="formSection.title" type="text" class="form-control" readonly disabled />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Section Type</label>
                            <input v-model="formSection.section_type" type="text" class="form-control" readonly
                                disabled />
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Item Type</label>
                        <Select2 v-model="formSectionItem.item_type" :options="jobApplicationSectionItemTypeOptions"
                            placeholder="Select item type" dropdownParent="#jobApplicationSectionItemFormModal" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Content</label>
                        <textarea v-model="formSectionItem.content" type="text" rows="3" cols="3" class="form-control"
                            placeholder="Content" required></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Display Order</label>
                        <input v-model="formSectionItem.display_order" type="number" class="form-control" />
                    </div>
                </div>
            </form>
        </Modal>

        <CareerOpsModal
            :open="careerOpsModalOpen"
            :job-application-id="careerOpsJobAppId"
            :company-name="careerOpsCompanyName"
            :position-title="careerOpsPositionTitle"
            @close="careerOpsModalOpen = false"
        />

        <JobApplicationHistoryModal
            :open="historyModalOpen"
            :job-application-id="historyJobAppId"
            @close="historyModalOpen = false"
        />
    </div>
</template>