<script setup>
import {
	ref,
	onMounted,
	onBeforeUnmount,
	nextTick
} from 'vue'

definePageMeta({
	middleware: ['auth']
})

const config = useRuntimeConfig()
const sessionValue = import.meta.client ? useCookie('session').value : ''

const { fullDateTimeFormat } = useDateFormat()
const { jobApplicationStatusToHtml } = useJobApplicationStatus()

// ======================================================
// STATE
// ======================================================

const dashboardTotal = ref({
	total_applications: 0,
	interview: 0,
	screening: 0,
	rejected: 0,
	total_companies: 0,
	total_cv_access: 0
})

const isLoadingIpLookup = ref(false)

const isLoadingTotal = ref(false)
const totalError = ref(null)

const latestActivityTableRef = ref(null)
const recentAccessTableRef = ref(null)

let latestActivityTableInstance = null
let recentAccessTableInstance = null

// ======================================================
// HELPERS
// ======================================================

const escapeHtml = (value) => {
	if (value === null || value === undefined || value === '') {
		return '-'
	}

	return String(value).replace(/[&<>"']/g, (char) => {
		const entities = {
			'&': '&amp;',
			'<': '&lt;',
			'>': '&gt;',
			'"': '&quot;',
			"'": '&#039;'
		}

		return entities[char]
	})
}

// Mengambil total dari beberapa kemungkinan nama key.
// Sesuaikan alias jika struktur JSON endpoint berbeda.
const getTotalValue = (key, type = 'total') => {
	const data = dashboardTotal.value || {}
	const status = data.application_status || {}

	if (type === 'total') {
		return Number(data[key] || 0)
	}

	if (type === 'total_interview') {
		return Number(status.interview_hr || 0) +
			Number(status.interview_user || 0)
	}

	if (type === 'total_screening') {
		return Number(status.under_review || 0) +
			Number(status.portfolio_review || 0) +
			Number(status.shortlisted || 0) +
			Number(status.assessment || 0)
	}

	if (type === 'total_rejected') {
		return Number(status.rejected || 0)
	}

	return 0
}

// ======================================================
// DASHBOARD TOTAL
// ======================================================

const getDashboardTotal = async () => {
	isLoadingTotal.value = true
	totalError.value = null

	try {
		const response = await $fetch(
			`${config.public.apiBase}/dashboard`,
			{
				method: 'GET',
				query: {
					session: sessionValue
				}
			}
		)

		if (response?.status === false) {
			throw new Error(response.message || 'Gagal mengambil dashboard overview')
		}

		// Mendukung response dengan atau tanpa wrapper data.
		dashboardTotal.value = response.data ?? response

	} catch (error) {
		if(config.public.appEnv != 'production') console.error('Gagal mengambil dashboard total:', error)

		totalError.value = error.message || 'Gagal memuat dashboard overview'
	} finally {
		isLoadingTotal.value = false
	}
}

// ======================================================
// LATEST ACTIVITIES DATATABLE
// ======================================================

const initLatestActivitiesTable = async () => {
	await nextTick()

	const $ = window.jQuery

	if (!$ || !latestActivityTableRef.value) return

	// Destroy instance lama
	if ($.fn.DataTable.isDataTable(latestActivityTableRef.value)) {
		$(latestActivityTableRef.value).off('.dt-custom')
		$(latestActivityTableRef.value).DataTable().destroy()
	}

	latestActivityTableInstance = $(latestActivityTableRef.value).DataTable({
		responsive: true,
		pageLength: 5,
		lengthMenu: [
			[5, 10, 25, 50], // Value yang dikirim ke API
			[5, 10, 25, 50], // Label yang tampil di dropdown
		],
		// destroy: true,
		serverSide: true,
		processing: true,
		ajax: {
			url: `${config.public.apiBase}/dashboard/latest-activity`,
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
				if(config.public.appEnv != 'production') console.error(
					'Failed load Latest Activities:',
					error,
					code,
					xhr.responseText
				)
			}
		},
		columns: [
			{
				data: null,
				searchable: false,
				orderable: false,
				className: 'text-center',
				width: '50px',
				render: function (data, type, row, meta) {
					return meta.row + meta.settings._iDisplayStart + 1
				}
			},
			{
				data: 'job_application.position',
				name: 'job_application.position',
				width: '180px',
				searchable: true,
				orderable: false,
				defaultContent: '-',
				render: function (data, type, row) {
					const jobIdentity = (!row.job_application.job_identity) ? '' : '<span class="ms-1 font-14">#' + escapeHtml(row.job_application.job_identity) + "</span>";
					const position = (row.job_application?.position) ? escapeHtml(row.job_application?.position) + jobIdentity : '';
					const companyName = row.job_application?.company?.name || '';
					const companyNameHtml = (companyName) ? `<div class="text-muted font-12 text-truncate">${escapeHtml(companyName)}</div>` : '';

					return (!position) ? '-' : `
						<div class="fw-semibold text-truncate">${position}</div>
						${companyNameHtml}
					`;
				}
			},
			{
				data: 'job_application.company.name',
				name: 'job_application.company.name',
				searchable: true,
				orderable: false,
				visible: false,
			},
			{
				data: 'activity_date',
				name: 'activity_date',
				width: '180px',
				searchable: true,
				orderable: false,
				defaultContent: '-',
				render: function (data) {
					return escapeHtml(fullDateTimeFormat(data))
				}
			},
			{
				data: 'status',
				name: 'status',
				width: '120px',
				className: 'text-center',
				searchable: false,
				orderable: false,
				defaultContent: '-',
				render: (data, type, row) => jobApplicationStatusToHtml(data)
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
			$('.dataTables_paginate > .pagination')
				.addClass('pagination-rounded')
		}
	})
}

// ======================================================
// RECENT CV ACCESS DATATABLE
// ======================================================

const initRecentAccessTable = async () => {
	await nextTick()

	const $ = window.jQuery

	if (!$ || !recentAccessTableRef.value) return

	// Destroy instance lama
	if ($.fn.DataTable.isDataTable(recentAccessTableRef.value)) {
		$(recentAccessTableRef.value).off('.dt-custom')
		$(recentAccessTableRef.value).DataTable().destroy()
	}

	recentAccessTableInstance = $(recentAccessTableRef.value).DataTable({
		responsive: true,
		pageLength: 5,
		lengthMenu: [
			[5, 10, 25, 50], // Value yang dikirim ke API
			[5, 10, 25, 50], // Label yang tampil di dropdown
		],
		// destroy: true,
		serverSide: true,
		processing: true,

		ajax: {
			url: `${config.public.apiBase}/dashboard/recent-cv-access`,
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
				// return handleDataTableResponse(json)
				// json.recordsTotal = json.meta?.total ?? 0;
				// json.recordsFiltered = json.meta?.total ?? 0;

				return json.data || [];
			},

			error: function (xhr, error, code) {
				if(config.public.appEnv != 'production') console.error(
					'Gagal memuat Recent CV Access:',
					error,
					code,
					xhr.responseText
				)
			}
		},

		columns: [
			{
				data: null,
				width: '50px',
				className: 'text-center',
				searchable: false,
				orderable: false,
				render: function (data, type, row, meta) {
					return meta.row + meta.settings._iDisplayStart + 1
				}
			},
			{
				data: 'job_application.job_identity',
				name: 'job_application.job_identity',
				searchable: true,
				orderable: false,
				defaultContent: '-',
				render: function (data) {
					return `
                        <h5 class="font-14 my-1">
                            Application #${escapeHtml(data)}
                        </h5>
                    `
				}
			},
			{
				data: 'time_ago',
				searchable: false,
				orderable: false,
				defaultContent: '-',
				render: (data, type, row) => data
			},
			{
				data: 'ip_address',
				searchable: false,
				orderable: false,
				defaultContent: '-',
				render: function (data) {
					return `<a href="javascript:;" class="btn-ip-lookup" data-ip="${data}">${escapeHtml(data)} <i class="uil-external-link-alt"></i></a>`
				}
			},
			{
				data: 'path',
				name: 'path',
				searchable: true,
				orderable: false,
				defaultContent: '-',
				render: function (data) {
					return `
                        <span class="text-muted" title="${escapeHtml(data)}">
                            ${escapeHtml(data)}
                        </span>
                    `
				}
			},
			{
				data: 'user_agent',
				width: '120px',
				searchable: false,
				orderable: false,
				defaultContent: '-',
				render: (data, type, row) => data
			}
		],
		dom:
			"<'row pt-3'<'col-sm-12 col-md-6'l><'col-sm-12 col-md-6'f>>" +
			"<'row'<'col-sm-12 table-responsive'tr>>" +
			"<'row pb-3'<'col-sm-12 col-md-5'i><'col-sm-12 col-md-7'p>>",
		language: {
			infoFiltered: "",
			paginate: {
				previous: "<i class='mdi mdi-chevron-left'>",
				next: "<i class='mdi mdi-chevron-right'>"
			}
		},
		drawCallback: function () {
			$('.dataTables_paginate > .pagination')
				.addClass('pagination-rounded')
		}
	})

	// Menangkap event klik pada tombol .btn-edit di dalam tabel
	$(recentAccessTableRef.value).on(
		'click.dt-custom',
		'.btn-ip-lookup',
		function () {
			const ip = $(this).data('ip');

			if (ip) {
				formIpLookup.ip_address = ip;
				handleIpLookup();

				// Tampilkan Bootstrap Modal menggunakan JS API Bootstrap 5
				const modalEl = document.getElementById('ipLookupModal')
				const modal = window.bootstrap.Modal.getOrCreateInstance(modalEl)
				modal.show()
			}
		})
}

// ======================================================
// IP LOOKUP
// ======================================================

const ipLookupErrMsg = ref('')

const formIpLookup = reactive({
    ip_address: ''
})

const ipLookupResult = ref(null)

const handleIpLookup = async () => {
    const ip = formIpLookup.ip_address.trim()

    if (!ip) {
        ipLookupErrMsg.value = 'Please enter an IP address.'
        return
    }

    isLoadingIpLookup.value = true
    ipLookupErrMsg.value = ''
    ipLookupResult.value = null

    try {
        const response = await $fetch('https://ip-info.com/json', {
            query: {
                ip
            },
            timeout: 10000
        })

        ipLookupResult.value = response

    } catch (error) {
        if(config.public.appEnv != 'production')  console.error('IP Lookup Error:', error)

        ipLookupErrMsg.value =
            error.data?.error?.message ||
            error.message ||
            'Failed to lookup IP address.'
    } finally {
        isLoadingIpLookup.value = false
    }
}

// Network Type berdasarkan user_type
const networkTypeLabel = computed(() => {
    const type = ipLookupResult.value?.user_type

    const labels = {
        hosting: 'Cloud / Hosting',
        residential: 'Residential Network',
        business: 'Business Network',
        education: 'Education Network',
        government: 'Government Network',
        isp: 'ISP Network',
        mobile: 'Mobile Network'
    }

    return labels[type] || type || '-'
})

// Local Time
const localTime = computed(() => {
    const timezone = ipLookupResult.value?.timezone

    if (!timezone) return '-'

    try {
        return new Intl.DateTimeFormat('en-US', {
            timeZone: timezone,
            hour: 'numeric',
            minute: '2-digit',
            hour12: true
        }).format(new Date())
    } catch {
        return '-'
    }
})

// ASN URL
const asnUrl = computed(() => {
    const asn = ipLookupResult.value?.asn

    return asn
        ? `https://ip-lookup.net/asn/${asn}`
        : null
})

// ======================================================
// LIFECYCLE
// ======================================================

onMounted(async () => {
	await getDashboardTotal()

	await initLatestActivitiesTable()
	await initRecentAccessTable()
})

onBeforeUnmount(() => {
	const $ = window.jQuery

	if (!$) return

	if (
		latestActivityTableRef.value &&
		$.fn.DataTable.isDataTable(latestActivityTableRef.value)
	) {
		$(latestActivityTableRef.value).off('.dt-custom')
		$(latestActivityTableRef.value).DataTable().destroy()
	}

	if (
		recentAccessTableRef.value &&
		$.fn.DataTable.isDataTable(recentAccessTableRef.value)
	) {
		$(recentAccessTableRef.value).off('.dt-custom')
		$(recentAccessTableRef.value).DataTable().destroy()
	}

	latestActivityTableInstance = null
	recentAccessTableInstance = null
})
</script>

<template>
	<div>
		<div class="container-fluid">

			<!-- ================================================== -->
			<!-- JOB APPLICATION OVERVIEW -->
			<!-- ================================================== -->

			<div class="row">
				<div class="col-12">
					<div class="page-title-box">
						<h4 class="page-title">Job Application Overview</h4>
					</div>
				</div>

				<div class="col-12">
					<div class="row">

						<!-- Total Applications -->
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Total Applications</p>
												<h3 class="mb-0">
													{{ isLoadingTotal ? '...' : getTotalValue('total_applications',
														'total') }}
												</h3>
											</div>

											<div class="avatar-sm">
												<span class="avatar-title bg-primary-subtle text-primary rounded">
													<i class="ri-briefcase-line fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>

						<!-- Interview -->
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Interview</p>
												<h3 class="mb-0">
													{{ isLoadingTotal ? '...' : getTotalValue('interview',
														'total_interview') }}
												</h3>
											</div>

											<div class="avatar-sm">
												<span class="avatar-title bg-success-subtle text-success rounded">
													<i class="mdi mdi-calendar-check fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>

						<!-- Screening -->
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Screening</p>
												<h3 class="mb-0">
													{{ isLoadingTotal ? '...' : getTotalValue('screening',
														'total_screening') }}
												</h3>
											</div>

											<div class="avatar-sm">
												<span class="avatar-title bg-warning-subtle text-warning rounded">
													<i class="mdi mdi-eye-outline fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>

						<!-- Rejected -->
						<div class="col-md-3 col-sm-6">
							<div class="card">
								<div class="card-body p-0">
									<div class="border rounded p-3">
										<div class="d-flex justify-content-between align-items-center">
											<div>
												<p class="text-muted mb-1">Rejected</p>
												<h3 class="mb-0">
													{{ isLoadingTotal ? '...' : getTotalValue('rejected',
														'total_rejected') }}
												</h3>
											</div>

											<div class="avatar-sm">
												<span class="avatar-title bg-danger-subtle text-danger rounded">
													<i class="ri-close-circle-line fs-4"></i>
												</span>
											</div>
										</div>
									</div>
								</div>
							</div>
						</div>

					</div>
				</div>

				<!-- Error Total -->
				<div v-if="totalError" class="col-12">
					<div class="alert alert-danger">
						{{ totalError }}
					</div>
				</div>

				<!-- ================================================== -->
				<!-- LATEST ACTIVITIES -->
				<!-- ================================================== -->

				<div class="col-12">
					<div class="card">
						<div class="card-header pb-1">
							<h4 class="header-title pb-0">Latest Activities</h4>
						</div>

						<div class="card-body pt-0">
							<table ref="latestActivityTableRef" class="table table-centered dt-responsive nowrap w-100">
								<thead class="table-light">
									<tr>
										<th>#</th>
										<th>Position / Company</th>
										<th style="display: none;">Company</th>
										<th>Activity date</th>
										<th>Status</th>
									</tr>
								</thead>
								<tbody></tbody>
							</table>
						</div>
					</div>
				</div>

				<!-- ================================================== -->
				<!-- HR ENGAGEMENT MONITORING -->
				<!-- ================================================== -->

				<div class="col-12">
					<div class="pb-2">
						<h4 class="header-title mb-1">HR Engagement Monitoring</h4>
						<p class="text-muted mb-0">
							Monitor activity on your CV
						</p>
					</div>

					<div class="card">
						<div class="card-body">

							<!-- Engagement Statistics -->

							<div class="row g-3">

								<!-- Total CV Views -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Total CV Views</p>

										<h3 class="mb-0">
											{{ isLoadingTotal ? '...' : getTotalValue('total_cv_views') }}
										</h3>

										<small class="text-muted">All-time visits</small>
									</div>
								</div>

								<!-- Unique Visitors -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Unique Visitors</p>

										<h3 class="mb-0">
											{{ isLoadingTotal ? '...' : getTotalValue('unique_visitors') }}
										</h3>

										<small class="text-muted">Based on unique IP addresses</small>
									</div>
								</div>

								<!-- Active CV Links -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Active CV Links</p>

										<h3 class="mb-0">
											{{ isLoadingTotal ? '...' : getTotalValue('active_cv_links') }}
										</h3>

										<small class="text-muted">Applications with CV links</small>
									</div>
								</div>

								<!-- Last CV Access -->
								<div class="col-md-3 col-sm-6">
									<div class="border rounded p-3">
										<p class="text-muted mb-1">Last CV Access</p>

										<h4 class="mb-1">
											{{
												isLoadingTotal
													? '...'
													: dashboardTotal.last_cv_access
														? fullDateTimeFormat(dashboardTotal.last_cv_access)
														: 'No access yet'
											}}
										</h4>

										<small class="text-muted">Most recent CV visit</small>
									</div>
								</div>

							</div>

							<!-- Recent CV Access -->
							<div class="mt-3">
								<div class="d-flex justify-content-between align-items-center pb-1">
									<h5 class="mb-0">Recent CV Access</h5>
								</div>

								<div class="table-responsive">
									<table ref="recentAccessTableRef"
										class="table table-centered table-hover dt-responsive nowrap w-100">
										<thead class="table-light">
											<tr>
												<th>#</th>
												<th>Application</th>
												<th>Access Date</th>
												<th>IP Address</th>
												<th>Page</th>
												<th>User Agent</th>
											</tr>
										</thead>

										<tbody></tbody>
									</table>
								</div>
							</div>

							<div class="alert alert-info mt-3 mb-0" role="alert">
								<i class="ri-information-line me-1"></i>
								CV access indicates that the link was opened. It does not confirm
								that the visitor was an HR representative or read the entire CV.
							</div>

						</div>
					</div>
				</div>

			</div>
		</div>

		<Modal modalId="ipLookupModal" modalTitle="IP Address Lookup" formId="frmIpLookup"
			modalSize="modal-lg"
			:saveButton="false"
			:isLoading="isLoadingIpLookup">
			<form id="frmIpLookup" @submit.prevent="handleIpLookup">
				<div class="modal-body">
					<h5 class="fs-14 mb-3">IP Information</h5>
					<div class="row">
						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">IP Address</label>
							<input :value="ipLookupResult?.ip || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Network Owner</label>
							<input :value="ipLookupResult?.as_name || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Hostname</label>
							<input :value="ipLookupResult?.hostname || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">ISP</label>
							<input :value="ipLookupResult?.isp || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Organization</label>
							<input :value="ipLookupResult?.org || '-'" type="text" class="form-control" readonly />
						</div>
					</div>

					<hr />

					<h5 class="fs-14 mb-3">Location Information</h5>

					<div class="row">
						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Country</label>
							<input :value="ipLookupResult?.country_name || '-'" type="text" class="form-control"
								readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Country Code</label>
							<input :value="ipLookupResult?.country || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Region</label>
							<input :value="ipLookupResult?.region || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">District</label>
							<input :value="ipLookupResult?.district || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">City</label>
							<input :value="ipLookupResult?.city || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">ZIP Code</label>
							<input :value="ipLookupResult?.postal || '-'" type="text" class="form-control" readonly />
						</div>
					</div>

					<hr />

					<h5 class="fs-14 mb-3">Network Information</h5>

					<div class="row">
						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">ASN</label>
							<input :value="`${asnUrl}`" type="text" class="form-control"
								readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Network Type</label>
							<input :value="networkTypeLabel" type="text" class="form-control"
								readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">User Type</label>
							<input :value="ipLookupResult?.user_type || '-'" type="text" class="form-control"
								readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Timezone</label>
							<input :value="ipLookupResult?.timezone || '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Latitude</label>
							<input :value="ipLookupResult?.latitude ?? '-'" type="text" class="form-control" readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Longitude</label>
							<input :value="ipLookupResult?.longitude ?? '-'" type="text" class="form-control"
								readonly />
						</div>

						<div class="col-md-6 mb-3">
							<label class="form-label text-muted">Anycast</label>
							<input :value="ipLookupResult?.is_anycast ? 'Yes' : 'No'" type="text" class="form-control"
								readonly />
						</div>
					</div>
				</div>
			</form>
		</Modal>
	</div>
</template>