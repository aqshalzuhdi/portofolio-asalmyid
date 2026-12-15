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

const { jobApplicationSectionTypeOptions, jobApplicationSectionItemTypeOptions } = useJobApplicationSectionTypeData();

const isLoading = ref(false);
const isGeneratingTailoredCv = ref(false);
const isLoadingTailoredCvDetail = ref(false);
const copiedFieldKey = ref('');

const tableRef = ref(null)
let dataTableInstance = null

const jobApplicationSectionTableRef = ref(null)
let jobApplicationSectionDataTableInstance = null

const jobApplicationSectionItemTableRef = ref(null)
let jobApplicationSectionItemDataTableInstance = null

const tailoredCvTableRef = ref(null)
let tailoredCvDataTableInstance = null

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

const tailoredCvTableModalTitle = ref("Tailored CV");
const tailoredCvDetailModalTitle = ref("Tailored CV Detail");

const selectedTailoredCvJob = ref({
    id: 0,
    job_identity: '',
    company_name: '',
    position: '',
    cv_url: '',
    cv_ai_url: '',
    cv_ai_filename: '',
});

const selectedTailoredCvDetail = ref(null);

const formTailoredCv = ref({
    model: '',
});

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
    section_type: '',
    title: '',
    visibility: 1,
    display_order: 1,
});

const formSectionItem = ref({
    id: '',
    job_application_section_id: 0,
    item_type: '',
    content: '',
    display_order: 1,
});

const sectionModalNavigation = ref(false);
const sectionItemModalNavigation = ref(false);

const escapeHtml = (value) => {
    return String(value ?? '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}

const parseJsonSafe = (value, fallback) => {
    if (value === null || value === undefined || value === '') return fallback;
    if (typeof value !== 'string') return value;
    try {
        return JSON.parse(value);
    } catch (error) {
        return fallback;
    }
}

const normalizeTailoredCvRecord = (row) => {
    if (!row || typeof row !== 'object') return null;

    const parsedGaps = parseJsonSafe(row.gaps, []);
    const parsedAnswers = parseJsonSafe(row.answers, []);
    const parsedOutreach = parseJsonSafe(row.outreach, null);
    const parsedPdfErrors = parseJsonSafe(row.pdf_errors, []);

    return {
        ...row,
        cv_drive_url: row.cv_drive_url || row.cv_pdf_url || '',
        cv_drive_file_name: row.cv_pdf_file_name || row.cv_drive_file_name || '',
        cover_letter_drive_url: row.cover_letter_drive_url || row.cover_letter_pdf_url || '',
        cover_letter_drive_file_name: row.cover_letter_pdf_file_name || row.cover_letter_drive_file_name || '',
        error_message: row.error_message || row.error || '',
        gaps: Array.isArray(parsedGaps) ? parsedGaps : [],
        answers: Array.isArray(parsedAnswers) ? parsedAnswers : [],
        outreach: parsedOutreach && typeof parsedOutreach === 'object' ? parsedOutreach : null,
        pdf_errors: Array.isArray(parsedPdfErrors) ? parsedPdfErrors : [],
    };
}

const formatTailoredCvStatusBadge = (status) => {
    const normalized = String(status || '').trim().toLowerCase();
    if (normalized === 'completed') {
        return '<span class="badge bg-success">COMPLETED</span>';
    }
    if (normalized === 'failed') {
        return '<span class="badge bg-danger">FAILED</span>';
    }
    return '<span class="badge bg-warning text-dark">PROCESSING</span>';
}

const toggleModalFocusTrap = (modalId, enabled) => {
    if (typeof window === 'undefined' || !window.bootstrap) return;
    const modalEl = document.getElementById(modalId);
    if (!modalEl) return;
    const modalInstance = window.bootstrap.Modal.getInstance(modalEl);
    if (!modalInstance || !modalInstance._focustrap) return;

    if (enabled) {
        if (modalEl.classList.contains('show')) {
            modalInstance._focustrap.activate();
        }
    } else {
        modalInstance._focustrap.deactivate();
    }
}

const copyToClipboard = async (text, key) => {
    const value = String(text ?? '');
    if (!value) return;

    try {
        await navigator.clipboard.writeText(value);
        copiedFieldKey.value = key;
        setTimeout(() => {
            if (copiedFieldKey.value === key) {
                copiedFieldKey.value = '';
            }
        }, 1800);
    } catch (error) {
        Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: 'Tidak dapat menyalin teks ke clipboard.'
        });
    }
}

const initTable = async () => {
    await nextTick()

    if ($.fn.DataTable.isDataTable(tableRef.value)) {
        $(tableRef.value).off('click', '.btn-section')
        $(tableRef.value).off('click', '.btn-tailored-cv')
        $(tableRef.value).off('click', '.btn-activity')
        $(tableRef.value).off('click', '.btn-history')
        $(tableRef.value).off('click', '.btn-edit')
        $(tableRef.value).off('click', '.btn-delete')

        $(tableRef.value).off('.dt-custom');
        $(tableRef.value).DataTable().destroy()
    }

    dataTableInstance = $(tableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        serverSide: true,
        processing: true,
        ajax: {
            url: `/api/job-application`,
            type: 'GET',
            cache: true,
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
                    const cvAiURL = row.cv_ai_url || row.cv_drive_url || '';
                    const cvAiTitle = escapeHtml(row.cv_ai_filename || 'Tailored CV PDF');

                    const mainLink = cvURL
                        ? `<a href="${cvURL}" target="_blank" rel="noopener noreferrer">${data} <i class="uil-file-check-alt"></i></a>`
                        : data;

                    const aiBadge = cvAiURL
                        ? ` <a href="${cvAiURL}" target="_blank" rel="noopener noreferrer" title="${cvAiTitle}" class="badge bg-dark text-white ms-1"><i class="uil-robot"></i> AI CV</a>`
                        : '';

                    return `${mainLink}${aiBadge}`;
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
                className: 'align-middle',
                render: function (data, type, row) {
                    return `
                        <button type="button" title="Job Application Description Section" class="btn btn-sm btn-secondary btn-section me-1"
                            data-id="${row.id}">
                            <i class="uil-layer-group"></i>
                        </button>
                        <button type="button" title="Tailored CV" class="btn btn-sm btn-dark btn-tailored-cv me-1"
                            data-id="${row.id}">
                            <i class="uil-file-edit-alt"></i>
                        </button>
                        <button type="button" title="Job Application Status" class="btn btn-sm btn-success btn-activity me-1"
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
            $(tableRef.value).find('.dataTables_paginate > .pagination').addClass('pagination-rounded')
        }
    })

    $(tableRef.value).on(
        'click.dt-custom',
        '.btn-edit',
        function () {
            const id = $(this).data('id')
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == id)

            if (rowData) {
                resetForm();

                form.value = { ...rowData }
                if (config.public.appEnv != 'production') console.log(form.value)

                jobApplicationModalAction.value = "update";
                jobApplicationModalTitle.value = "Edit Job Application";
                salarySetValue(rowData.salary)

                fetchCompanies();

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

            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationId)

            if (rowData) {
                resetFormActivity();

                formActivity.value.job_application_id = jobApplicationId;
                formActivity.value.status = jobApplicationActivityStatusLatest ?? 1;
                if (config.public.appEnv != 'production') console.log(formActivity.value)

                jobApplicationActivityModalAction.value = "create";
                jobApplicationActivityModalTitle.value = "Create Job Application Activity";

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

            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationId)

            if (rowData) {
                resetFormSection();

                formSection.value.job_application_id = jobApplicationId;
                if (config.public.appEnv != 'production') console.log(formSection.value)

                jobApplicationSectionTableModalTitle.value = "Job Application Section";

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
        '.btn-tailored-cv',
        function () {
            const jobApplicationId = $(this).data('id')
            const rowData = dataTableInstance.rows().data().toArray().find(item => item.id == jobApplicationId)

            if (rowData) {
                openTailoredCvModal(rowData);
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

const openTailoredCvModal = (rowData) => {
    selectedTailoredCvJob.value = {
        id: rowData.id,
        job_identity: rowData.job_identity || '-',
        company_name: rowData.company?.name || '-',
        position: rowData.position || '-',
        cv_url: rowData.cv_url || '',
        cv_ai_url: rowData.cv_ai_url || rowData.cv_drive_url || '',
        cv_ai_filename: rowData.cv_ai_filename || '',
    };
    formTailoredCv.value.model = '';
    tailoredCvTableModalTitle.value = `Tailored CV (${selectedTailoredCvJob.value.job_identity})`;

    const modalEl = document.getElementById('tailoredCvTableModal');
    const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl);

    modalEl.addEventListener('shown.bs.modal', function () {
        if (tailoredCvDataTableInstance) {
            tailoredCvDataTableInstance.columns.adjust();
            tailoredCvDataTableInstance.responsive.recalc();
        }
    }, { once: true });

    modal.show();

    tailoredCvInitTable();
}

const tailoredCvInitTable = async () => {
    await nextTick();

    if (!tailoredCvTableRef.value) return;

    if ($.fn.DataTable.isDataTable(tailoredCvTableRef.value)) {
        $(tailoredCvTableRef.value).off('click', '.btn-tailored-cv-detail');
        $(tailoredCvTableRef.value).off('click', '.btn-delete');
        $(tailoredCvTableRef.value).off('.dt-custom');
        $(tailoredCvTableRef.value).DataTable().destroy();
        $(tailoredCvTableRef.value).find('tbody').empty();
        tailoredCvDataTableInstance = null;
    }

    const jobApplicationId = selectedTailoredCvJob.value?.id ?? 0;

    tailoredCvDataTableInstance = $(tailoredCvTableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        serverSide: true,
        processing: true,
        ajax: {
            url: `/api/job-application/tailored-cv`,
            type: 'GET',
            cache: true,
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
                touchSession();

                if (!json || json.status === 'error' || json.status === false) {
                    const errMessage = json?.message || 'Gagal memuat data Tailored CV.';
                    if (config.public.appEnv != 'production') {
                        console.error('Tailored CV API Error:', json);
                    }
                    Swal.fire({
                        icon: 'error',
                        title: 'Gagal Memuat Data',
                        text: errMessage
                    });
                    if (json) {
                        json.recordsTotal = 0;
                        json.recordsFiltered = 0;
                    }
                    return [];
                }

                const rawRows = Array.isArray(json.data) ? json.data : [];
                const rows = rawRows.map(normalizeTailoredCvRecord);

                if (typeof json.recordsTotal !== 'number') {
                    json.recordsTotal = rows.length;
                }
                if (typeof json.recordsFiltered !== 'number') {
                    json.recordsFiltered = rows.length;
                }

                const completedRow = rows.find(item => item.status === 'completed' && item.cv_drive_url);
                if (completedRow) {
                    selectedTailoredCvJob.value.cv_ai_url = completedRow.cv_drive_url;
                    selectedTailoredCvJob.value.cv_ai_filename = completedRow.cv_drive_file_name || '';
                } else {
                    selectedTailoredCvJob.value.cv_ai_url = '';
                    selectedTailoredCvJob.value.cv_ai_filename = '';
                }

                return rows;
            },
            error: function (xhr, error, code) {
                if (xhr.status === 401) {
                    clearSessionAndRedirect();
                    return;
                }

                if (config.public.appEnv != 'production') {
                    console.error('Gagal memuat DataTables Tailored CV:', error, code, xhr.responseText);
                }
            }
        },
        columns: [
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'text-center',
                defaultContent: '-',
                render: function (data, type, row, meta) {
                    return meta.row + meta.settings._iDisplayStart + 1;
                }
            },
            {
                data: 'created_at',
                name: 'created_at',
                searchable: false,
                orderable: true,
                defaultContent: '-',
                render: (data) => data ? fullDateTimeFormat(data) : '-'
            },
            {
                data: 'status',
                name: 'status',
                searchable: true,
                orderable: true,
                className: 'text-center',
                defaultContent: '-',
                render: (data) => formatTailoredCvStatusBadge(data)
            },
            {
                data: 'match_score',
                name: 'match_score',
                searchable: false,
                orderable: true,
                className: 'text-center',
                defaultContent: '-',
                render: (data) => (data !== null && data !== undefined && data !== '') ? `${data} / 5` : '-'
            },
            {
                data: 'model',
                name: 'model',
                searchable: true,
                orderable: true,
                defaultContent: 'Default Model',
                render: (data) => data ? escapeHtml(data) : 'Default Model'
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                defaultContent: '-',
                render: function (data, type, row) {
                    const links = [];
                    const cvUrl = row.cv_drive_url || row.cv_pdf_url || '';
                    const coverLetterUrl = row.cover_letter_drive_url || row.cover_letter_pdf_url || '';

                    if (cvUrl) {
                        const cvTitle = escapeHtml(row.cv_drive_file_name || row.cv_pdf_file_name || 'CV PDF');
                        links.push(`<a href="${cvUrl}" target="_blank" rel="noopener noreferrer" title="${cvTitle}" class="btn btn-xs btn-outline-dark me-1"><i class="uil-file-alt"></i> CV</a>`);
                    }
                    if (coverLetterUrl) {
                        const clTitle = escapeHtml(row.cover_letter_drive_file_name || row.cover_letter_pdf_file_name || 'Cover Letter PDF');
                        links.push(`<a href="${coverLetterUrl}" target="_blank" rel="noopener noreferrer" title="${clTitle}" class="btn btn-xs btn-outline-secondary"><i class="uil-envelope-alt"></i> Cover Letter</a>`);
                    }
                    return links.length > 0 ? links.join('') : '-';
                }
            },
            {
                data: null,
                searchable: false,
                orderable: false,
                className: 'align-middle',
                defaultContent: '-',
                render: function (data, type, row) {
                    return `
                        <button type="button" title="Detail Tailored CV" class="btn btn-sm btn-info btn-tailored-cv-detail me-1"
                            data-id="${row.id}">
                            <i class="uil-eye"></i>
                        </button>
                        <button type="button" title="Hapus Tailored CV" class="btn btn-sm btn-danger btn-delete"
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
            $(tailoredCvTableRef.value).find('.dataTables_paginate > .pagination')
                .addClass('pagination-rounded');
        }
    });

    $(tailoredCvTableRef.value).on(
        'click.dt-custom',
        '.btn-tailored-cv-detail',
        function () {
            const id = $(this).attr('data-id');
            const rowData = tailoredCvDataTableInstance.rows().data().toArray().find(item => String(item.id) === String(id));

            if (rowData) {
                openTailoredCvDetailModal(rowData);
            }
        }
    );

    $(tailoredCvTableRef.value).on(
        'click.dt-custom',
        '.btn-delete',
        function () {
            const id = $(this).attr('data-id');
            if (id) {
                tailoredCvHandleDelete(id);
            }
        }
    );
}

const reloadTailoredCvTable = () => {
    if (tailoredCvDataTableInstance) {
        tailoredCvDataTableInstance.ajax.reload(function () {
            tailoredCvDataTableInstance.columns.adjust();
            tailoredCvDataTableInstance.responsive.recalc();
        }, false);
    }
    if (dataTableInstance) {
        dataTableInstance.ajax.reload(null, false);
    }
}

const handleGenerateTailoredCv = async () => {
    const jobApplicationId = selectedTailoredCvJob.value?.id;
    if (!jobApplicationId) return;

    isGeneratingTailoredCv.value = true;

    try {
        const modelValue = formTailoredCv.value.model ? formTailoredCv.value.model.trim() : '';
        const payloadData = {
            job_application_id: jobApplicationId,
            async: true,
        };

        if (modelValue) {
            payloadData.model = modelValue;
        }

        const response = await apiFetch(`/job-application/tailored-cv`, {
            method: 'POST',
            body: {
                action: 'create',
                data: payloadData,
            }
        });

        if (response && response.status && response.status !== 'error') {
            formTailoredCv.value.model = '';
            reloadTailoredCvTable();

            Swal.fire({
                icon: 'success',
                title: 'Terkirim ke Antrean',
                text: response.message || 'Permintaan Tailored CV berhasil dikirim ke antrean.',
                timer: 2200,
                showConfirmButton: false
            });
        } else {
            Swal.fire({
                icon: 'error',
                title: 'Gagal',
                text: response?.message || 'Gagal mengirim permintaan Tailored CV.'
            });
        }
    } catch (error) {
        if (isUnauthorizedError(error)) return;

        Swal.fire({
            icon: 'error',
            title: 'Gagal',
            text: error.data?.message || error.message || 'Terjadi kesalahan saat memproses Tailored CV.'
        });
    } finally {
        isGeneratingTailoredCv.value = false;
    }
}

const openTailoredCvDetailModal = async (rowData) => {
    const initialRecord = normalizeTailoredCvRecord(rowData);
    selectedTailoredCvDetail.value = initialRecord;
    copiedFieldKey.value = '';
    tailoredCvDetailModalTitle.value = `Detail Tailored CV (${initialRecord.request_id || '#' + initialRecord.id})`;

    const detailModalEl = document.getElementById('tailoredCvDetailModal');
    const tableModalEl = document.getElementById('tailoredCvTableModal');
    const detailModal = window.bootstrap.Modal.getOrCreateInstance(detailModalEl);
    const tableModal = window.bootstrap.Modal.getOrCreateInstance(tableModalEl);

    detailModalEl.addEventListener('shown.bs.modal', function () {
        tableModal.hide();
    }, { once: true });

    detailModalEl.addEventListener('hidden.bs.modal', function () {
        tableModal.show();
        if (tailoredCvDataTableInstance) {
            tailoredCvDataTableInstance.columns.adjust();
            tailoredCvDataTableInstance.responsive.recalc();
        }
    }, { once: true });

    detailModal.show();

    if (!initialRecord?.id) return;

    isLoadingTailoredCvDetail.value = true;
    try {
        const response = await apiFetch(`/job-application/tailored-cv/${initialRecord.id}`);
        const detailData = response?.data && !Array.isArray(response.data) ? response.data : response;
        const normalizedDetail = normalizeTailoredCvRecord(detailData);
        if (normalizedDetail && normalizedDetail.id) {
            selectedTailoredCvDetail.value = {
                ...initialRecord,
                ...normalizedDetail,
            };
        }
    } catch (error) {
        if (isUnauthorizedError(error)) return;
        if (config.public.appEnv != 'production') {
            console.error('Gagal memuat detail Tailored CV:', error);
        }
    } finally {
        isLoadingTailoredCvDetail.value = false;
    }
}

const tailoredCvHandleDelete = async (id) => {
    if (!id) return;

    const result = await Swal.fire({
        title: 'Apakah kamu yakin?',
        text: "Data Tailored CV ini akan dihapus!",
        icon: 'warning',
        showCancelButton: true,
        confirmButtonColor: '#d33',
        cancelButtonColor: '#6c757d',
        confirmButtonText: 'Ya, Hapus!',
        cancelButtonText: 'Batal',
        showLoaderOnConfirm: true,
        didOpen: () => {
            toggleModalFocusTrap('tailoredCvTableModal', false);
        },
        didClose: () => {
            toggleModalFocusTrap('tailoredCvTableModal', true);
        },
        preConfirm: async () => {
            try {
                const response = await apiFetch(`/job-application/tailored-cv/${id}`, {
                    method: 'POST',
                    body: {
                        action: 'delete'
                    }
                });

                if (response && (response.status === false || response.status === 'error')) {
                    Swal.showValidationMessage(response.message || 'Gagal menghapus data Tailored CV.');
                    return null;
                }

                return response;
            } catch (error) {
                if (isUnauthorizedError(error)) return null;

                const errMsg = error.data?.message || error.message || 'Terjadi kesalahan saat menghapus data.';
                Swal.showValidationMessage(`Request gagal: ${errMsg}`);
                return null;
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    });

    if (result.isConfirmed && result.value) {
        reloadTailoredCvTable();

        Swal.fire({
            icon: 'success',
            title: 'Terhapus!',
            text: 'Data Tailored CV berhasil dihapus.',
            timer: 2000,
            showConfirmButton: false
        });
    }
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

    jobApplicationSectionDataTableInstance = $(jobApplicationSectionTableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        serverSide: true,
        processing: true,
        ajax: {
            url: `/api/job-application/section`,
            type: 'GET',
            cache: true,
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
                className: 'align-middle',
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
            const rowData = jobApplicationSectionDataTableInstance.rows().data().toArray().find(item => item.id == id)

            if (rowData) {
                resetFormSection();

                formSection.value = { ...rowData }
                formSection.value.job_application_id = jobApplicationId;

                if (config.public.appEnv != 'production') console.log(formSection.value)

                jobApplicationSectionFormModalAction.value = "update";
                jobApplicationSectionFormModalTitle.value = "Edit Job Application Section";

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

    jobApplicationSectionItemDataTableInstance = $(jobApplicationSectionItemTableRef.value).DataTable({
        responsive: true,
        pageLength: 10,
        serverSide: true,
        processing: true,
        ajax: {
            url: `/api/job-application/section/item`,
            type: 'GET',
            cache: true,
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
                className: 'align-middle',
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

    $(jobApplicationSectionItemTableRef.value).on(
        'click.dt-custom',
        '.btn-edit',
        function () {
            const id = $(this).data('id')
            const rowData = jobApplicationSectionItemDataTableInstance.rows().data().toArray().find(item => item.id == id)

            if (rowData) {
                resetFormSectionItem();

                formSectionItem.value = { ...rowData }

                formSectionItem.value.job_application_section_id = jobApplicationSectionId;
                if (config.public.appEnv != 'production') console.log(formSectionItem.value)

                jobApplicationSectionItemFormModalAction.value = "update";
                jobApplicationSectionItemFormModalTitle.value = "Edit Job Application Section Item";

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
    if (tailoredCvDataTableInstance) {
        if (tailoredCvTableRef.value) {
            $(tailoredCvTableRef.value).off('.dt-custom')
        }
        tailoredCvDataTableInstance.destroy()
        tailoredCvDataTableInstance = null
    }

    if (jobApplicationSectionItemDataTableInstance) {
        if (jobApplicationSectionItemTableRef.value) {
            $(jobApplicationSectionItemTableRef.value).off('.dt-custom')
        }
        jobApplicationSectionItemDataTableInstance.destroy()
        jobApplicationSectionItemDataTableInstance = null
    }

    if (jobApplicationSectionDataTableInstance) {
        if (jobApplicationSectionTableRef.value) {
            $(jobApplicationSectionTableRef.value).off('.dt-custom')
        }
        jobApplicationSectionDataTableInstance.destroy()
        jobApplicationSectionDataTableInstance = null
    }

    if (dataTableInstance) {
        if (tableRef.value) {
            $(tableRef.value).off('.dt-custom')
        }

        dataTableInstance.destroy()
        dataTableInstance = null
    }
})

const resetForm = () => {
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
    formSection.value.section_type = 'TEXT';
    formSection.value.title = '';
    formSection.value.visibility = 1;
}

const resetFormSectionItem = () => {
    formSectionItem.value.id = '';
    formSectionItem.value.item_type = 'PARAGRAPH';
    formSectionItem.value.content = '';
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

        const id = (action == 'update') ? `/${form.value.id}` : '';
        const response = await apiFetch(`/job-application${id}`, {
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
            }

            const modalEl = document.getElementById('jobApplicationModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            if (dataTableInstance) {
                dataTableInstance.ajax.reload(function () {
                    dataTableInstance.columns.adjust();
                    dataTableInstance.responsive.recalc();
                }, false)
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
        const id = (action == 'update') ? `/${formSection.value.id}` : '';
        const response = await apiFetch(`/job-application/section${id}`, {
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

            const modalEl = document.getElementById('jobApplicationSectionFormModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            if (jobApplicationSectionDataTableInstance) {
                jobApplicationSectionDataTableInstance.ajax.reload(function () {
                    jobApplicationSectionDataTableInstance.columns.adjust();
                    jobApplicationSectionDataTableInstance.responsive.recalc();
                }, false)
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

    try {
        const jobApplicationSectionId = formSectionItem.value.job_application_section_id;

        const id = (action == 'update') ? `/${formSectionItem.value.id}` : '';
        const response = await apiFetch(`/job-application/section/item${id}`, {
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

            const modalEl = document.getElementById('jobApplicationSectionItemFormModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance) modalInstance.hide()

            if (jobApplicationSectionItemDataTableInstance) {
                jobApplicationSectionItemDataTableInstance.ajax.reload(function () {
                    jobApplicationSectionItemDataTableInstance.columns.adjust();
                    jobApplicationSectionItemDataTableInstance.responsive.recalc();
                }, false)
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

    const action = jobApplicationActivityModalAction.value;

    try {
        const id = (action == 'update') ? `/${formActivity.value.id}` : '';
        const response = await apiFetch(`/job-application/activity${id}`, {
            method: 'POST',
            body: {
                action: action,
                data: formActivity.value
            }
        })

        if (response && response.status) {
            console.log('Berhasil disimpan:', response)

            resetFormActivity();

            const modalEl = document.getElementById('jobApplicationActivityModal')
            const modalInstance = window.bootstrap.Modal.getInstance(modalEl)
            if (modalInstance && showMsgBox) modalInstance.hide()

            if (dataTableInstance && showMsgBox) {
                dataTableInstance.ajax.reload(function () {
                    dataTableInstance.columns.adjust();
                    dataTableInstance.responsive.recalc();
                }, false)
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
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            try {
                const payload = {
                    action: 'delete'
                }

                const response = await apiFetch(`/job-application/${id}`, {
                    method: 'POST',
                    body: payload
                })

                return response
            } catch (error) {
                if (isUnauthorizedError(error)) return null;

                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed) {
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
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            try {
                const payload = {
                    action: 'delete'
                }

                const response = await apiFetch(`/job-application/section/${id}`, {
                    method: 'POST',
                    body: payload
                })

                return response
            } catch (error) {
                if (isUnauthorizedError(error)) return null;

                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed) {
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
        showLoaderOnConfirm: true,
        preConfirm: async () => {
            try {
                const payload = {
                    action: 'delete'
                }

                const response = await apiFetch(`/job-application/section/item/${id}`, {
                    method: 'POST',
                    body: payload
                })

                return response
            } catch (error) {
                if (isUnauthorizedError(error)) return null;

                Swal.showValidationMessage(`Request gagal: ${error.message}`)
            }
        },
        allowOutsideClick: () => !Swal.isLoading()
    })

    if (result.isConfirmed) {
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
        <div class="container-fluid">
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
                        <input v-model="formSection.title" type="text" class="form-control" required />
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

        <Modal modalId="tailoredCvTableModal" :modalTitle="tailoredCvTableModalTitle" modalSize="modal-xl"
            formId="tableTailoredCv" :isLoading="isGeneratingTailoredCv" :saveButton="false">
            <div class="modal-body">
                <div class="border rounded-1 p-3 mb-3 bg-light">
                    <div class="row g-2 align-items-end">
                        <div class="col-md-4">
                            <div class="small text-muted">Company &amp; Position</div>
                            <div class="fw-semibold">
                                {{ selectedTailoredCvJob.company_name }} - {{ selectedTailoredCvJob.position }}
                            </div>
                            <div class="mt-1">
                                <a v-if="selectedTailoredCvJob.cv_url" :href="selectedTailoredCvJob.cv_url"
                                    target="_blank" rel="noopener noreferrer" class="small text-dark me-2">
                                    <i class="uil-file-check-alt"></i> Reference CV
                                </a>
                                <a v-if="selectedTailoredCvJob.cv_ai_url" :href="selectedTailoredCvJob.cv_ai_url"
                                    target="_blank" rel="noopener noreferrer" class="small text-dark">
                                    <i class="uil-robot"></i> {{ selectedTailoredCvJob.cv_ai_filename || 'Latest AI CV' }}
                                </a>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small mb-1">Custom Model (Opsional)</label>
                            <input v-model="formTailoredCv.model" type="text" class="form-control form-control-sm"
                                placeholder="Kosongkan untuk model default" :disabled="isGeneratingTailoredCv" />
                        </div>
                        <div class="col-md-4 d-flex justify-content-md-end gap-2">
                            <button type="button" class="btn btn-sm btn-outline-secondary"
                                @click="reloadTailoredCvTable" :disabled="isGeneratingTailoredCv">
                                <i class="uil-refresh"></i> Refresh
                            </button>
                            <button type="button" class="btn btn-sm btn-dark" @click="handleGenerateTailoredCv"
                                :disabled="isGeneratingTailoredCv">
                                <span v-if="isGeneratingTailoredCv" class="spinner-border spinner-border-sm me-1"
                                    role="status" aria-hidden="true"></span>
                                <i v-else class="uil-file-edit-alt me-1"></i>
                                Generate Tailored CV
                            </button>
                        </div>
                    </div>
                </div>

                <table ref="tailoredCvTableRef" class="table table-centered dt-responsive nowrap w-100">
                    <thead class="table-light">
                        <tr>
                            <th>#</th>
                            <th>Created At</th>
                            <th>Status</th>
                            <th>Match Score</th>
                            <th>Model</th>
                            <th>Documents</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody></tbody>
                </table>
            </div>
        </Modal>

        <Modal modalId="tailoredCvDetailModal" :modalTitle="tailoredCvDetailModalTitle" modalSize="modal-xl"
            formId="detailTailoredCv" :isLoading="isLoadingTailoredCvDetail" :saveButton="false">
            <div class="modal-body" v-if="selectedTailoredCvDetail">
                <div class="border rounded-1 p-3 mb-3 bg-light">
                    <div class="row g-3">
                        <div class="col-md-3">
                            <div class="small text-muted">Status</div>
                            <div v-html="formatTailoredCvStatusBadge(selectedTailoredCvDetail.status)"></div>
                        </div>
                        <div class="col-md-3">
                            <div class="small text-muted">Match Score</div>
                            <div class="fw-semibold">
                                {{ selectedTailoredCvDetail.match_score !== null && selectedTailoredCvDetail.match_score !== undefined
                                    ? `${selectedTailoredCvDetail.match_score} / 5`
                                    : '-' }}
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="small text-muted">Model</div>
                            <div class="fw-semibold">{{ selectedTailoredCvDetail.model || '-' }}</div>
                        </div>
                        <div class="col-md-3">
                            <div class="small text-muted">Generated At</div>
                            <div class="fw-semibold">
                                {{ selectedTailoredCvDetail.generated_at
                                    ? fullDateTimeFormat(selectedTailoredCvDetail.generated_at)
                                    : (selectedTailoredCvDetail.created_at
                                        ? fullDateTimeFormat(selectedTailoredCvDetail.created_at)
                                        : '-') }}
                            </div>
                        </div>
                    </div>

                    <div class="mt-3 pt-2 border-top d-flex flex-wrap gap-2"
                        v-if="selectedTailoredCvDetail.cv_drive_url || selectedTailoredCvDetail.cover_letter_drive_url">
                        <a v-if="selectedTailoredCvDetail.cv_drive_url" :href="selectedTailoredCvDetail.cv_drive_url"
                            target="_blank" rel="noopener noreferrer" class="btn btn-sm btn-dark">
                            <i class="uil-file-alt me-1"></i>
                            {{ selectedTailoredCvDetail.cv_drive_file_name || 'Buka CV PDF' }}
                        </a>
                        <a v-if="selectedTailoredCvDetail.cover_letter_drive_url"
                            :href="selectedTailoredCvDetail.cover_letter_drive_url" target="_blank"
                            rel="noopener noreferrer" class="btn btn-sm btn-outline-dark">
                            <i class="uil-envelope-alt me-1"></i>
                            {{ selectedTailoredCvDetail.cover_letter_drive_file_name || 'Buka Cover Letter PDF' }}
                        </a>
                    </div>
                </div>

                <div v-if="selectedTailoredCvDetail.error_message" class="alert alert-danger py-2 px-3 mb-3">
                    <strong>Error:</strong> {{ selectedTailoredCvDetail.error_message }}
                </div>

                <div v-if="Array.isArray(selectedTailoredCvDetail.pdf_errors) && selectedTailoredCvDetail.pdf_errors.length > 0"
                    class="alert alert-warning py-2 px-3 mb-3">
                    <strong>PDF Warning:</strong>
                    <ul class="mb-0 ps-3">
                        <li v-for="(errItem, idx) in selectedTailoredCvDetail.pdf_errors" :key="idx">{{ errItem }}</li>
                    </ul>
                </div>

                <div v-if="selectedTailoredCvDetail.fit_summary" class="border rounded-1 p-3 mb-3">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h6 class="mb-0 fw-semibold">Fit Summary</h6>
                        <button type="button" class="btn btn-xs btn-outline-secondary"
                            @click="copyToClipboard(selectedTailoredCvDetail.fit_summary, 'fit_summary')">
                            {{ copiedFieldKey === 'fit_summary' ? 'Copied' : 'Copy' }}
                        </button>
                    </div>
                    <p class="mb-0" style="white-space: pre-wrap;">{{ selectedTailoredCvDetail.fit_summary }}</p>
                </div>

                <div v-if="Array.isArray(selectedTailoredCvDetail.gaps) && selectedTailoredCvDetail.gaps.length > 0"
                    class="border rounded-1 p-3 mb-3">
                    <h6 class="fw-semibold mb-2">Skill / Requirement Gaps</h6>
                    <ul class="mb-0 ps-3">
                        <li v-for="(gap, idx) in selectedTailoredCvDetail.gaps" :key="idx" class="mb-1">{{ gap }}</li>
                    </ul>
                </div>

                <div v-if="Array.isArray(selectedTailoredCvDetail.answers) && selectedTailoredCvDetail.answers.length > 0"
                    class="border rounded-1 p-3 mb-3">
                    <h6 class="fw-semibold mb-2">Form Questions &amp; Answers</h6>
                    <div v-for="(ans, idx) in selectedTailoredCvDetail.answers" :key="idx"
                        class="border rounded-1 p-2 mb-2 bg-light">
                        <div class="d-flex justify-content-between align-items-start gap-2 mb-1">
                            <div class="fw-semibold">
                                {{ ans.question }}
                                <span v-if="ans.needsConfirmation" class="badge bg-warning text-dark ms-1">
                                    Needs Confirmation
                                </span>
                            </div>
                            <button type="button" class="btn btn-xs btn-outline-secondary"
                                @click="copyToClipboard(ans.answer, `answer_${idx}`)">
                                {{ copiedFieldKey === `answer_${idx}` ? 'Copied' : 'Copy' }}
                            </button>
                        </div>
                        <div style="white-space: pre-wrap;">{{ ans.answer }}</div>
                    </div>
                </div>

                <div v-if="selectedTailoredCvDetail.outreach && (selectedTailoredCvDetail.outreach.hiringManagerColdEmailSubject || selectedTailoredCvDetail.outreach.linkedinRecruiterNote)"
                    class="border rounded-1 p-3 mb-3">
                    <h6 class="fw-semibold mb-2">Outreach</h6>
                    <div v-if="selectedTailoredCvDetail.outreach.hiringManagerColdEmailSubject" class="mb-2">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <span class="small text-muted">Cold Email Subject</span>
                            <button type="button" class="btn btn-xs btn-outline-secondary"
                                @click="copyToClipboard(selectedTailoredCvDetail.outreach.hiringManagerColdEmailSubject, 'email_subject')">
                                {{ copiedFieldKey === 'email_subject' ? 'Copied' : 'Copy' }}
                            </button>
                        </div>
                        <div class="border rounded-1 p-2 bg-light">
                            {{ selectedTailoredCvDetail.outreach.hiringManagerColdEmailSubject }}
                        </div>
                    </div>
                    <div v-if="selectedTailoredCvDetail.outreach.linkedinRecruiterNote">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <span class="small text-muted">LinkedIn Recruiter Note</span>
                            <button type="button" class="btn btn-xs btn-outline-secondary"
                                @click="copyToClipboard(selectedTailoredCvDetail.outreach.linkedinRecruiterNote, 'linkedin_note')">
                                {{ copiedFieldKey === 'linkedin_note' ? 'Copied' : 'Copy' }}
                            </button>
                        </div>
                        <div class="border rounded-1 p-2 bg-light" style="white-space: pre-wrap;">
                            {{ selectedTailoredCvDetail.outreach.linkedinRecruiterNote }}
                        </div>
                    </div>
                </div>

                <div v-if="selectedTailoredCvDetail.cover_letter" class="border rounded-1 p-3 mb-3">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h6 class="mb-0 fw-semibold">Cover Letter</h6>
                        <button type="button" class="btn btn-xs btn-outline-secondary"
                            @click="copyToClipboard(selectedTailoredCvDetail.cover_letter, 'cover_letter')">
                            {{ copiedFieldKey === 'cover_letter' ? 'Copied' : 'Copy' }}
                        </button>
                    </div>
                    <div class="border rounded-1 p-2 bg-light" style="white-space: pre-wrap;">
                        {{ selectedTailoredCvDetail.cover_letter }}
                    </div>
                </div>

                <div v-if="selectedTailoredCvDetail.tailored_cv_markdown" class="border rounded-1 p-3">
                    <div class="d-flex justify-content-between align-items-center mb-2">
                        <h6 class="mb-0 fw-semibold">Tailored CV Markdown</h6>
                        <button type="button" class="btn btn-xs btn-outline-secondary"
                            @click="copyToClipboard(selectedTailoredCvDetail.tailored_cv_markdown, 'cv_markdown')">
                            {{ copiedFieldKey === 'cv_markdown' ? 'Copied' : 'Copy' }}
                        </button>
                    </div>
                    <pre class="border rounded-1 p-2 bg-light mb-0"
                        style="white-space: pre-wrap; max-height: 360px; overflow-y: auto;">{{ selectedTailoredCvDetail.tailored_cv_markdown }}</pre>
                </div>
            </div>
        </Modal>
    </div>
</template>